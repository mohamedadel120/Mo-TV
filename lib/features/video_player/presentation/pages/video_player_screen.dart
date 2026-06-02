import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:mo_tv/core/network/api_constants.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';

class VideoPlayerScreen extends StatefulWidget {
  final MovieModel movie;
  final int season;
  final int episode;

  const VideoPlayerScreen({
    super.key,
    required this.movie,
    this.season = 1,
    this.episode = 1,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  WebViewController? _controller;
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  bool _isLoading = true;
  StreamingServer _currentServer = StreamingServer.vidLink;

  bool _isOffline = false;
  bool _isDownloaded = false;
  int? _resolvedEpisodeId;

  // Offline mock playback state
  bool _isPlaying = true;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;
  Timer? _playbackTimer;

  @override
  void initState() {
    super.initState();
    
    // Add to continue watching history
    sl<LocalStorageService>().addToWatchHistory(widget.movie);
    
    // Force landscape mode and full screen
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _checkOfflineAndDownloadStatus();
  }

  Future<void> _checkOfflineAndDownloadStatus() async {
    // 1. Check if downloaded
    if (widget.movie.mediaType == 'tv') {
      final list = sl<LocalStorageService>().getDownloadedEpisodes();
      try {
        final match = list.firstWhere((item) =>
            item.tvShow.id == widget.movie.id &&
            item.seasonNumber == widget.season &&
            item.episode.episodeNumber == widget.episode);
        _isDownloaded = true;
        _resolvedEpisodeId = match.episode.id;
      } catch (_) {
        _isDownloaded = false;
      }
    } else {
      _isDownloaded = sl<LocalStorageService>().isDownloaded(widget.movie.id);
    }

    // 2. Check connection
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 2));
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        _isOffline = false;
      } else {
        _isOffline = true;
      }
    } catch (_) {
      _isOffline = true;
    }

    if (_isOffline && !_isDownloaded) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    if (_isDownloaded && _isOffline) {
      final type = widget.movie.mediaType == 'tv' ? 'episode' : 'movie';
      final id = widget.movie.mediaType == 'tv' ? _resolvedEpisodeId : widget.movie.id;
      
      if (id != null) {
        final localPath = await sl<LocalStorageService>().getLocalVideoPath(type, id);
        final file = File(localPath);
        
        debugPrint("Offline File Check: path=${file.path}, exists=${await file.exists()}");
        if (await file.exists()) {
          final size = await file.length();
          debugPrint("Offline File Size: $size bytes");
          try {
            _videoPlayerController = VideoPlayerController.file(file);
            await _videoPlayerController!.initialize();
            debugPrint("Offline VideoPlayerController initialized successfully!");
            
            // Seek to saved progress
            final savedProgress = widget.movie.mediaType == 'tv'
                ? sl<LocalStorageService>().getEpisodeProgress(widget.movie.id, widget.season, widget.episode)
                : sl<LocalStorageService>().getMovieProgress(widget.movie.id);
            if (savedProgress > 0.01 && savedProgress < 0.99) {
              final seconds = (_videoPlayerController!.value.duration.inSeconds * savedProgress).toInt();
              await _videoPlayerController!.seekTo(Duration(seconds: seconds));
            }

            // Listen and save progress periodically
            _videoPlayerController!.addListener(() {
              final val = _videoPlayerController!.value;
              if (val.duration.inSeconds > 0) {
                final progress = val.position.inSeconds / val.duration.inSeconds;
                if (val.position.inSeconds % 5 == 0) {
                  _saveProgressDirect(progress);
                }
              }
            });
            
            _chewieController = ChewieController(
              videoPlayerController: _videoPlayerController!,
              autoPlay: true,
              looping: false,
              aspectRatio: _videoPlayerController!.value.aspectRatio,
              allowFullScreen: true,
              placeholder: Container(
                color: Colors.black,
                child: const Center(
                  child: CircularProgressIndicator(color: Color(0xFFE50914)),
                ),
              ),
              errorBuilder: (context, errorMessage) {
                return Center(
                  child: Text(
                    errorMessage,
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              },
            );
            debugPrint("ChewieController initialized successfully!");
          } catch (e, stackTrace) {
            debugPrint("Error initializing chewie: $e\n$stackTrace");
          }
        } else {
          debugPrint("Offline File does not exist at: ${file.path}");
        }
      }

      if (_chewieController == null) {
        _totalDuration = widget.movie.mediaType == 'tv'
            ? const Duration(minutes: 45)
            : const Duration(hours: 2, minutes: 15);
        
        final savedProgress = widget.movie.mediaType == 'tv'
            ? sl<LocalStorageService>().getEpisodeProgress(widget.movie.id, widget.season, widget.episode)
            : sl<LocalStorageService>().getMovieProgress(widget.movie.id);
        if (savedProgress > 0.01 && savedProgress < 0.99) {
          _currentPosition = Duration(seconds: (_totalDuration.inSeconds * savedProgress).toInt());
        }
        
        _startPlaybackTimer();
      }
      
      setState(() {
        _isLoading = false;
      });
    } else {
      _initWebView();
      
      // Initialize duration and timer for online streaming progress tracking
      _totalDuration = widget.movie.mediaType == 'tv'
          ? const Duration(minutes: 45)
          : const Duration(hours: 2, minutes: 15);
      
      final savedProgress = widget.movie.mediaType == 'tv'
          ? sl<LocalStorageService>().getEpisodeProgress(widget.movie.id, widget.season, widget.episode)
          : sl<LocalStorageService>().getMovieProgress(widget.movie.id);
      if (savedProgress > 0.01 && savedProgress < 0.99) {
        _currentPosition = Duration(seconds: (_totalDuration.inSeconds * savedProgress).toInt());
      }
      
      _startPlaybackTimer();
    }
  }

  void _initWebView() {
    final videoUrl = ApiConstants.videoUrl(
      widget.movie.id,
      widget.movie.mediaType,
      season: widget.season,
      episode: widget.episode,
      server: _currentServer,
    );

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
          },
          onNavigationRequest: (NavigationRequest request) {
            final url = request.url.toLowerCase();
            if (url.contains('vidlink.pro') || 
                url.contains('vidsrc') || 
                url.contains('embed.su') ||
                url.contains('cloudnest') || 
                url.contains('player') ||
                url.contains('about:blank')) {
              return NavigationDecision.navigate;
            }
            debugPrint("Blocked ad redirect to: $url");
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(videoUrl));
  }

  void _loadVideo(StreamingServer server) {
    if (_controller == null) return;
    setState(() {
      _currentServer = server;
      _isLoading = true;
    });
    final videoUrl = ApiConstants.videoUrl(
      widget.movie.id,
      widget.movie.mediaType,
      season: widget.season,
      episode: widget.episode,
      server: server,
    );
    _controller!.loadRequest(Uri.parse(videoUrl));
  }

  void _startPlaybackTimer() {
    _playbackTimer?.cancel();
    _playbackTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isPlaying) {
        setState(() {
          if (_currentPosition < _totalDuration) {
            _currentPosition += const Duration(seconds: 1);
            if (_currentPosition.inSeconds % 5 == 0) {
              _saveCurrentProgress();
            }
          } else {
            _isPlaying = false;
            _playbackTimer?.cancel();
            _saveCurrentProgress();
          }
        });
      }
    });
  }

  void _saveProgressDirect(double progress) {
    final clamped = progress.clamp(0.0, 1.0);
    if (widget.movie.mediaType == 'tv') {
      sl<LocalStorageService>().saveEpisodeProgress(
        widget.movie.id,
        widget.season,
        widget.episode,
        clamped,
      );
      sl<LocalStorageService>().saveLastTvWatchedEpisode(
        widget.movie.id,
        widget.season,
        widget.episode,
      );
    } else {
      sl<LocalStorageService>().saveMovieProgress(
        widget.movie.id,
        clamped,
      );
    }
  }

  void _saveCurrentProgress() {
    double progress = 0.0;
    if (_chewieController != null && _videoPlayerController != null) {
      final duration = _videoPlayerController!.value.duration.inSeconds;
      if (duration > 0) {
        progress = _videoPlayerController!.value.position.inSeconds / duration;
      }
    } else {
      if (_totalDuration.inSeconds > 0) {
        progress = _currentPosition.inSeconds / _totalDuration.inSeconds;
      }
    }
    _saveProgressDirect(progress);
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
    return '$minutes:${twoDigits(seconds)}';
  }

  void _showServerSelection(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.grey[950],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Row(
            children: [
              Icon(Icons.dns, color: Color(0xFFE50914)),
              SizedBox(width: 10),
              Text(
                'Select Streaming Server',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: StreamingServer.values.map((server) {
                  final isSelected = server == _currentServer;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFE50914).withAlpha(40) : Colors.transparent,
                      border: Border.all(
                        color: isSelected ? const Color(0xFFE50914) : Colors.white10,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListTile(
                      title: Text(
                        server.name,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey[300],
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      subtitle: Text(
                        server.description,
                        style: TextStyle(
                          color: isSelected ? Colors.white70 : Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                      trailing: isSelected 
                          ? const Icon(Icons.check_circle, color: Color(0xFFE50914)) 
                          : null,
                      onTap: () {
                        Navigator.pop(context);
                        _loadVideo(server);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _saveCurrentProgress();
    _playbackTimer?.cancel();
    _chewieController?.dispose();
    _videoPlayerController?.dispose();
    // Restore portrait orientation and standard system UI mode
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Widget _buildOfflinePlayer() {
    if (_isOffline && !_isDownloaded) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off, size: 80, color: Colors.white24),
              const SizedBox(height: 20),
              const Text(
                'You are offline',
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Please download this title first or connect to the internet.',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE50914),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    if (_chewieController != null) {
      return Stack(
        children: [
          Chewie(controller: _chewieController!),
          Positioned(
            top: 24,
            right: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.green, width: 1),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.offline_pin, color: Colors.green, size: 14),
                  SizedBox(width: 4),
                  Text(
                    'OFFLINE MODE',
                    style: TextStyle(
                      color: Colors.green,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.25,
              child: widget.movie.backdropPath.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: ApiConstants.imageUrl(widget.movie.backdropPath),
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) => const SizedBox.shrink(),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: Colors.black54,
              child: IconButton(
                iconSize: 48,
                icon: Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                ),
                onPressed: () {
                  setState(() {
                    _isPlaying = !_isPlaying;
                    if (_isPlaying) {
                      _startPlaybackTimer();
                    } else {
                      _playbackTimer?.cancel();
                    }
                  });
                },
              ),
            ),
          ),
          Positioned(
            top: 24,
            left: 24,
            right: 24,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.movie.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (widget.movie.mediaType == 'tv')
                        Text(
                          'Season ${widget.season}, Episode ${widget.episode}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withAlpha(51),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.green, width: 1),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.download_done, color: Colors.green, size: 14),
                      SizedBox(width: 4),
                      Text(
                        'OFFLINE MODE',
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 30,
            left: 30,
            right: 30,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      _formatDuration(_currentPosition),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: const Color(0xFFE50914),
                          inactiveTrackColor: Colors.white24,
                          thumbColor: const Color(0xFFE50914),
                          trackHeight: 4,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                        ),
                        child: Slider(
                          value: _currentPosition.inSeconds.toDouble(),
                          min: 0.0,
                          max: _totalDuration.inSeconds.toDouble(),
                          onChanged: (val) {
                            setState(() {
                              _currentPosition = Duration(seconds: val.toInt());
                            });
                          },
                        ),
                      ),
                    ),
                    Text(
                      _formatDuration(_totalDuration),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.replay_10, color: Colors.white, size: 28),
                      onPressed: () {
                        setState(() {
                          _currentPosition = Duration(
                            seconds: (_currentPosition.inSeconds - 10).clamp(0, _totalDuration.inSeconds),
                          );
                        });
                      },
                    ),
                    const SizedBox(width: 30),
                    IconButton(
                      icon: Icon(
                        _isPlaying ? Icons.pause : Icons.play_arrow,
                        color: Colors.white,
                        size: 36,
                      ),
                      onPressed: () {
                        setState(() {
                          _isPlaying = !_isPlaying;
                          if (_isPlaying) {
                            _startPlaybackTimer();
                          } else {
                            _playbackTimer?.cancel();
                          }
                        });
                      },
                    ),
                    const SizedBox(width: 30),
                    IconButton(
                      icon: const Icon(Icons.forward_10, color: Colors.white, size: 28),
                      onPressed: () {
                        setState(() {
                          _currentPosition = Duration(
                            seconds: (_currentPosition.inSeconds + 10).clamp(0, _totalDuration.inSeconds),
                          );
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFE50914)),
        ),
      );
    }
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _controller == null
          ? null
          : AppBar(
              backgroundColor: Colors.black.withAlpha(100),
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.white),
              title: Text(
                widget.movie.title,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.dns, color: Colors.white),
                  onPressed: () => _showServerSelection(context),
                  tooltip: 'Switch Server',
                ),
              ],
            ),
      body: Stack(
        children: [
          if (_controller != null)
            WebViewWidget(controller: _controller!)
          else
            _buildOfflinePlayer(),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: Color(0xFFE50914)),
            ),
        ],
      ),
    );
  }
}
