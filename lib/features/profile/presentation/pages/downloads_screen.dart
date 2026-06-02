import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mo_tv/core/network/api_constants.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/movies/data/models/tv_show_details_model.dart';
import 'package:mo_tv/features/movies/presentation/pages/movie_details_screen.dart';
import 'package:mo_tv/features/video_player/presentation/pages/video_player_screen.dart';

class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({super.key});

  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends State<DownloadsScreen> {
  late List<MovieModel> _downloads;
  late List<DownloadedEpisode> _downloadedEpisodes;

  @override
  void initState() {
    super.initState();
    _loadDownloads();
  }

  void _loadDownloads() {
    setState(() {
      _downloads = sl<LocalStorageService>().getDownloads();
      _downloadedEpisodes = sl<LocalStorageService>().getDownloadedEpisodes();
    });
  }

  void _deleteDownload(int movieId) async {
    try {
      final localPath = await sl<LocalStorageService>().getLocalVideoPath('movie', movieId);
      final file = File(localPath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}

    await sl<LocalStorageService>().removeFromDownloads(movieId);
    _loadDownloads();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Removed from downloads'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _deleteEpisodeDownload(DownloadedEpisode ep) async {
    try {
      final localPath = await sl<LocalStorageService>().getLocalVideoPath('episode', ep.episode.id);
      final file = File(localPath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}

    await sl<LocalStorageService>().removeFromDownloadedEpisodes(
      ep.tvShow.id,
      ep.seasonNumber,
      ep.episode.id,
    );
    _loadDownloads();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Removed Episode ${ep.episode.episodeNumber} from downloads'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          iconTheme: const IconThemeData(color: Colors.white),
          title: const Text(
            'Downloads',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            indicatorColor: Color(0xFFE50914),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: 'Movies & Shows'),
              Tab(text: 'Episodes'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildMoviesAndShowsList(),
            _buildEpisodesList(),
          ],
        ),
      ),
    );
  }

  Widget _buildMoviesAndShowsList() {
    if (_downloads.isEmpty) {
      return _buildEmptyState('Downloaded movies and TV shows will appear here.');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _downloads.length,
      itemBuilder: (context, index) {
        final movie = _downloads[index];
        final String size = (movie.id % 2 == 0) ? '1.4 GB' : '820 MB';
        return Dismissible(
          key: Key('download_${movie.id}'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20.0),
            color: const Color(0xFFE50914),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (direction) {
            _deleteDownload(movie.id);
          },
          child: Card(
            color: Colors.grey[950],
            margin: const EdgeInsets.only(bottom: 12.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(8.0),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MovieDetailsScreen(movie: movie),
                  ),
                ).then((_) => _loadDownloads());
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4.0),
                          child: SizedBox(
                            width: 100,
                            height: 60,
                            child: movie.backdropPath.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: ApiConstants.imageUrl(
                                        movie.backdropPath),
                                    fit: BoxFit.cover,
                                    errorWidget: (context, url, error) =>
                                        Container(
                                      color: Colors.grey[800],
                                      child: const Icon(Icons.movie,
                                          color: Colors.white24),
                                    ),
                                  )
                                : Container(
                                    color: Colors.grey[800],
                                    child: const Icon(Icons.movie,
                                        color: Colors.white24),
                                  ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black54,
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(Icons.play_arrow,
                                color: Colors.white, size: 20),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => VideoPlayerScreen(
                                    movie: movie,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            movie.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${movie.releaseDate.isNotEmpty ? movie.releaseDate.substring(0, 4) : 'N/A'}  •  $size  •  HD',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.grey),
                      onPressed: () => _deleteDownload(movie.id),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEpisodesList() {
    if (_downloadedEpisodes.isEmpty) {
      return _buildEmptyState('Downloaded TV episodes will appear here.');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _downloadedEpisodes.length,
      itemBuilder: (context, index) {
        final ep = _downloadedEpisodes[index];
        final size = (ep.episode.id % 2 == 0) ? '180 MB' : '220 MB';
        return Dismissible(
          key: Key('episode_download_${ep.episode.id}'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20.0),
            color: const Color(0xFFE50914),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (direction) {
            _deleteEpisodeDownload(ep);
          },
          child: Card(
            color: Colors.grey[950],
            margin: const EdgeInsets.only(bottom: 12.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(8.0),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MovieDetailsScreen(movie: ep.tvShow),
                  ),
                ).then((_) => _loadDownloads());
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4.0),
                          child: SizedBox(
                            width: 100,
                            height: 60,
                            child: ep.episode.stillPath.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: ApiConstants.imageUrl(
                                        ep.episode.stillPath),
                                    fit: BoxFit.cover,
                                    errorWidget: (context, url, error) =>
                                        Container(
                                      color: Colors.grey[800],
                                      child: const Icon(Icons.movie,
                                          color: Colors.white24),
                                    ),
                                  )
                                : ep.tvShow.backdropPath.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: ApiConstants.imageUrl(
                                            ep.tvShow.backdropPath),
                                        fit: BoxFit.cover,
                                        errorWidget: (context, url, error) =>
                                            Container(
                                          color: Colors.grey[800],
                                          child: const Icon(Icons.movie,
                                              color: Colors.white24),
                                        ),
                                      )
                                    : Container(
                                        color: Colors.grey[800],
                                        child: const Icon(Icons.movie,
                                            color: Colors.white24),
                                      ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black54,
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(Icons.play_arrow,
                                color: Colors.white, size: 20),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => VideoPlayerScreen(
                                    movie: ep.tvShow,
                                    season: ep.seasonNumber,
                                    episode: ep.episode.episodeNumber,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ep.tvShow.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'S${ep.seasonNumber}:E${ep.episode.episodeNumber} - ${ep.episode.name}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$size  •  HD',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.grey),
                      onPressed: () => _deleteEpisodeDownload(ep),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.download_for_offline,
              size: 80,
              color: Colors.white24,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No Downloads Yet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
