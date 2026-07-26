import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:mo_tv/core/network/api_constants.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';
import 'package:mo_tv/core/services/app_locale_controller.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/l10n/app_localizations.dart';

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
  bool _isLoading = true;
  StreamingServer _currentServer = StreamingServer.vidLink;

  bool _isOffline = false;

  // Background fallback progress estimate, used only when the JS bridge
  // below can't reach the page's real <video> element (e.g. it's nested in
  // a cross-origin iframe). Never shown in the UI directly.
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;
  Timer? _playbackTimer;

  // Passive progress reporting from the WebView's own <video> element, when
  // reachable — used only to save accurate "Continue Watching" progress.
  // No visible controls are driven by this; the embed page keeps its own
  // player skin and controls untouched.
  bool _webVideoFound = false;
  Duration _webPosition = Duration.zero;
  Duration _webDuration = Duration.zero;
  bool _orientationLocked = true;

  /// Resolves the user's subtitle preference (Settings > Subtitles) on
  /// servers that support it (vidsrc.xyz/vidsrc.to): 'auto' falls back to
  /// matching the app's content language, 'off' requests none, or an
  /// explicit ISO639 code always forces that language.
  String? get _subtitleLanguage {
    final pref = sl<LocalStorageService>().getSubtitleLanguagePref();
    switch (pref) {
      case 'off':
        return null;
      case 'auto':
        return sl<AppLocaleController>().value == 'ar' ? 'ar' : null;
      default:
        return pref;
    }
  }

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

    _checkConnectionAndStart();
  }

  Future<void> _checkConnectionAndStart() async {
    try {
      final result = await InternetAddress.lookup(
        'google.com',
      ).timeout(const Duration(seconds: 2));
      _isOffline = result.isEmpty || result[0].rawAddress.isEmpty;
    } catch (_) {
      _isOffline = true;
    }

    if (_isOffline) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    _initWebView();

    _totalDuration = widget.movie.mediaType == 'tv'
        ? const Duration(minutes: 45)
        : const Duration(hours: 2, minutes: 15);

    final savedProgress = widget.movie.mediaType == 'tv'
        ? sl<LocalStorageService>().getEpisodeProgress(
            widget.movie.id,
            widget.season,
            widget.episode,
          )
        : sl<LocalStorageService>().getMovieProgress(widget.movie.id);
    if (savedProgress > 0.01 && savedProgress < 0.99) {
      _currentPosition = Duration(
        seconds: (_totalDuration.inSeconds * savedProgress).toInt(),
      );
    }

    _startPlaybackTimer();
  }

  void _initWebView() {
    final videoUrl = ApiConstants.videoUrl(
      widget.movie.id,
      widget.movie.mediaType,
      season: widget.season,
      episode: widget.episode,
      server: _currentServer,
      subtitleLanguage: _subtitleLanguage,
    );

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..addJavaScriptChannel('MoTvBridge', onMessageReceived: _onBridgeMessage)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            // Neutralize popup/popunder ads (window.open is the main vector
            // these sites use to spawn a whole extra browser context) before
            // the page's own scripts get a chance to run.
            _controller?.runJavaScript(_antiPopupScript);
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
            _controller?.runJavaScript(_playerBridgeScript);
          },
          onNavigationRequest: (NavigationRequest request) {
            // Match on the hostname only, not the full URL — ad trackers
            // routinely stuff allowlisted-looking keywords (like "player")
            // into query strings/paths to slip past a whole-URL substring
            // check.
            final host = Uri.tryParse(request.url)?.host.toLowerCase() ?? '';
            if (request.url == 'about:blank' ||
                host.contains('vidlink.pro') ||
                host.contains('vidsrc') ||
                host.contains('embed.su') ||
                host.contains('cloudnest') ||
                host.contains('player')) {
              return NavigationDecision.navigate;
            }
            debugPrint("Blocked ad redirect to: ${request.url}");
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(videoUrl));
  }

  /// Neutralizes `window.open`, the primary popup/popunder ad vector on
  /// these embed sites, before the page's own scripts get a chance to grab
  /// a reference to the original function.
  static const String _antiPopupScript = '''
(function() {
  try {
    window.open = function() { return null; };
  } catch (e) {}
})();
''';

  /// Looks for a `<video>` element reachable from the WebView's top frame
  /// (including same-origin nested iframes — cross-origin iframes can't be
  /// reached and are silently skipped) and bridges its play/pause/time
  /// state back to Dart via the `MoTvBridge` JavaScript channel.
  static const String _playerBridgeScript = '''
(function() {
  function findVideoDeep(doc) {
    try {
      var v = doc.querySelector('video');
      if (v) return v;
      var iframes = doc.querySelectorAll('iframe');
      for (var i = 0; i < iframes.length; i++) {
        try {
          var innerDoc = iframes[i].contentDocument || iframes[i].contentWindow.document;
          if (innerDoc) {
            var found = findVideoDeep(innerDoc);
            if (found) return found;
          }
        } catch (e) {}
      }
    } catch (e) {}
    return null;
  }

  function attach(video) {
    if (!video || video.__moTvBound) return true;
    video.__moTvBound = true;
    function report(type) {
      try {
        window.MoTvBridge.postMessage(JSON.stringify({
          type: type,
          playing: !video.paused,
          currentTime: video.currentTime || 0,
          duration: video.duration || 0
        }));
      } catch (e) {}
    }
    video.addEventListener('loadedmetadata', function() { report('found'); });
    video.addEventListener('timeupdate', function() { report('progress'); });
    video.addEventListener('play', function() { report('progress'); });
    video.addEventListener('pause', function() { report('progress'); });
    video.addEventListener('ended', function() { report('ended'); });
    report('found');
    return true;
  }

  function scan() {
    var video = findVideoDeep(document);
    return video ? attach(video) : false;
  }

  if (!scan()) {
    var attempts = 0;
    var interval = setInterval(function() {
      attempts++;
      if (scan() || attempts > 20) clearInterval(interval);
    }, 500);
  }
})();
''';

  void _onBridgeMessage(JavaScriptMessage message) {
    Map<String, dynamic> data;
    try {
      data = jsonDecode(message.message) as Map<String, dynamic>;
    } catch (_) {
      return;
    }

    final duration = ((data['duration'] as num?) ?? 0).toDouble();
    final currentTime = ((data['currentTime'] as num?) ?? 0).toDouble();

    setState(() {
      _webVideoFound = true;
      _webDuration = Duration(milliseconds: (duration * 1000).round());
      _webPosition = Duration(milliseconds: (currentTime * 1000).round());
    });

    if (duration > 0 && currentTime.toInt() % 5 == 0) {
      _saveProgressDirect(currentTime / duration);
    }
  }

  void _toggleOrientationLock() {
    setState(() {
      _orientationLocked = !_orientationLocked;
    });
    SystemChrome.setPreferredOrientations(
      _orientationLocked
          ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]
          : DeviceOrientation.values,
    );
  }

  Future<void> _loadVideo(StreamingServer server) async {
    if (_controller == null) return;
    setState(() {
      _currentServer = server;
      _isLoading = true;
      _webVideoFound = false;
      _webPosition = Duration.zero;
      _webDuration = Duration.zero;
    });
    // Switching servers reloads a whole new embed page (with its own ads/scripts)
    // into the same WebView; clearing cache keeps that from accumulating memory
    // across repeated switches within one playback session.
    await _controller!.clearCache();
    final videoUrl = ApiConstants.videoUrl(
      widget.movie.id,
      widget.movie.mediaType,
      season: widget.season,
      episode: widget.episode,
      server: server,
      subtitleLanguage: _subtitleLanguage,
    );
    await _controller!.loadRequest(Uri.parse(videoUrl));
  }

  void _startPlaybackTimer() {
    _playbackTimer?.cancel();
    _playbackTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_currentPosition < _totalDuration) {
        _currentPosition += const Duration(seconds: 1);
        if (_currentPosition.inSeconds % 5 == 0) {
          _saveCurrentProgress();
        }
      } else {
        _playbackTimer?.cancel();
        _saveCurrentProgress();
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
      sl<LocalStorageService>().saveMovieProgress(widget.movie.id, clamped);
    }
  }

  void _saveCurrentProgress() {
    double progress = 0.0;
    if (_webVideoFound && _webDuration.inSeconds > 0) {
      progress = _webPosition.inSeconds / _webDuration.inSeconds;
    } else if (_totalDuration.inSeconds > 0) {
      progress = _currentPosition.inSeconds / _totalDuration.inSeconds;
    }
    _saveProgressDirect(progress);
  }

  void _showServerSelection(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.grey[950],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Row(
            children: [
              const Icon(Icons.dns, color: Color(0xFFE50914)),
              const SizedBox(width: 10),
              Text(
                AppLocalizations.of(context)!.selectStreamingServer,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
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
                      color: isSelected
                          ? const Color(0xFFE50914).withAlpha(40)
                          : Colors.transparent,
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFFE50914)
                            : Colors.white10,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListTile(
                      title: Text(
                        server.name,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey[300],
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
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
                          ? const Icon(
                              Icons.check_circle,
                              color: Color(0xFFE50914),
                            )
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
    // Restore portrait orientation and standard system UI mode
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Widget _buildOfflineMessage() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 80, color: Colors.white24),
            const SizedBox(height: 20),
            Text(
              l10n.youAreOffline,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.connectToInternetToWatch,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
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
              child: Text(l10n.goBack),
            ),
          ],
        ),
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
                  icon: Icon(
                    _orientationLocked
                        ? Icons.screen_lock_rotation
                        : Icons.screen_rotation,
                    color: Colors.white,
                  ),
                  tooltip: _orientationLocked
                      ? AppLocalizations.of(context)!.unlockOrientation
                      : AppLocalizations.of(context)!.lockOrientation,
                  onPressed: _toggleOrientationLock,
                ),
                IconButton(
                  icon: const Icon(Icons.dns, color: Colors.white),
                  onPressed: () => _showServerSelection(context),
                  tooltip: AppLocalizations.of(context)!.switchServer,
                ),
              ],
            ),
      body: Stack(
        children: [
          if (_controller != null)
            Center(
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: WebViewWidget(controller: _controller!),
              ),
            )
          else
            _buildOfflineMessage(),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: Color(0xFFE50914)),
            ),
        ],
      ),
    );
  }
}
