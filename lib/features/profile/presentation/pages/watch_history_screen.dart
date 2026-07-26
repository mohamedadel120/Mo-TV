import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mo_tv/core/network/api_constants.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/movies/presentation/pages/movie_details_screen.dart';
import 'package:mo_tv/l10n/app_localizations.dart';

class WatchHistoryScreen extends StatefulWidget {
  const WatchHistoryScreen({super.key});

  @override
  State<WatchHistoryScreen> createState() => _WatchHistoryScreenState();
}

class _WatchHistoryScreenState extends State<WatchHistoryScreen> {
  List<MovieModel> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    setState(() {
      _history = sl<LocalStorageService>().getWatchHistory();
    });
  }

  Future<void> _clearHistory() async {
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[950],
        title: Text(
          l10n.clearHistory,
          style: const TextStyle(color: Colors.white),
        ),

        content: Text(
          l10n.clearHistoryConfirm,
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              l10n.cancel,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              l10n.clear,
              style: const TextStyle(color: Color(0xFFE50914)),
            ),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await sl<LocalStorageService>().clearWatchHistory();
      _loadHistory();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.watchHistoryCleared)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.watchHistory,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep, color: Color(0xFFE50914)),
              onPressed: _clearHistory,
              tooltip: l10n.clearHistory,
            ),
        ],
      ),
      body: _history.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, color: Colors.grey[700], size: 80),
                  const SizedBox(height: 16),
                  Text(
                    l10n.noWatchHistory,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.watchHistoryEmptyHint,
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _history.length,
              itemBuilder: (context, index) {
                final movie = _history[index];
                final lastEp = movie.mediaType == 'tv'
                    ? sl<LocalStorageService>().getLastTvWatchedEpisode(
                        movie.id,
                      )
                    : {'season': 1, 'episode': 1};
                final progress = movie.mediaType == 'tv'
                    ? sl<LocalStorageService>().getEpisodeProgress(
                        movie.id,
                        lastEp['season']!,
                        lastEp['episode']!,
                      )
                    : sl<LocalStorageService>().getMovieProgress(movie.id);
                final displayProgress = progress > 0.0 ? progress : 0.05;
                return Dismissible(
                  key: Key('history_${movie.id}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE50914),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  onDismissed: (direction) async {
                    await sl<LocalStorageService>().removeFromWatchHistory(
                      movie.id,
                    );
                    _loadHistory();
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey[950],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(8),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: movie.posterPath.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: ApiConstants.imageUrl(
                                  movie.posterPath,
                                ),
                                width: 50,
                                height: 75,
                                memCacheWidth: 100,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                width: 50,
                                height: 75,
                                color: Colors.grey[800],
                                child: const Icon(
                                  Icons.movie,
                                  color: Colors.white54,
                                ),
                              ),
                      ),
                      title: Text(
                        movie.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            movie.mediaType.toUpperCase(),
                            style: TextStyle(
                              color: movie.mediaType == 'tv'
                                  ? Colors.cyan
                                  : Colors.amber,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: displayProgress.clamp(0.0, 1.0),
                            color: const Color(0xFFE50914),
                            backgroundColor: Colors.white10,
                            minHeight: 3,
                          ),
                        ],
                      ),
                      trailing: const Icon(
                        Icons.play_circle_outline,
                        color: Colors.white70,
                        size: 28,
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                MovieDetailsScreen(movie: movie),
                          ),
                        ).then((_) => _loadHistory());
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
