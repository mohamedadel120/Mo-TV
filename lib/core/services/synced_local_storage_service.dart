import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mo_tv/core/services/auth_service.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';

/// Adds opt-in cloud sync on top of [LocalStorageService]: every mutating
/// call still writes locally first (unchanged, keeps offline/guest mode
/// working), then — only if a user is signed in — mirrors the write to
/// Supabase. Registered under the `LocalStorageService` type in the service
/// locator, so every existing `sl<LocalStorageService>()` call site gets
/// sync for free with no signature changes.
class SyncedLocalStorageService extends LocalStorageService {
  final AuthService Function() _authService;

  SyncedLocalStorageService(super.prefs, this._authService);

  // Firebase.apps is empty in plain unit tests / the splash-screen widget
  // test, which never call Firebase.initializeApp() — treat that the same
  // as "signed out" rather than throwing.
  String? get _userId {
    if (Firebase.apps.isEmpty) return null;
    return _authService().currentUser?.uid;
  }

  SupabaseClient get _db => Supabase.instance.client;

  @override
  Future<void> addToWatchlist(MovieModel movie) async {
    await super.addToWatchlist(movie);
    final userId = _userId;
    if (userId == null) return;
    _db.from('watchlist').upsert({
      'user_id': userId,
      'movie_id': movie.id,
      'media_type': movie.mediaType,
      'movie_json': movie.toJson(),
    }).catchError((_) {});
  }

  @override
  Future<void> removeFromWatchlist(int movieId) async {
    await super.removeFromWatchlist(movieId);
    final userId = _userId;
    if (userId == null) return;
    _db
        .from('watchlist')
        .delete()
        .eq('user_id', userId)
        .eq('movie_id', movieId)
        .catchError((_) {});
  }

  @override
  Future<void> addToWatchHistory(MovieModel movie) async {
    await super.addToWatchHistory(movie);
    final userId = _userId;
    if (userId == null) return;
    _db.from('watch_history').upsert({
      'user_id': userId,
      'movie_id': movie.id,
      'media_type': movie.mediaType,
      'movie_json': movie.toJson(),
      'watched_at': DateTime.now().toIso8601String(),
    }).catchError((_) {});
  }

  @override
  Future<void> removeFromWatchHistory(int movieId) async {
    await super.removeFromWatchHistory(movieId);
    final userId = _userId;
    if (userId == null) return;
    _db
        .from('watch_history')
        .delete()
        .eq('user_id', userId)
        .eq('movie_id', movieId)
        .catchError((_) {});
  }

  @override
  Future<void> clearWatchHistory() async {
    await super.clearWatchHistory();
    final userId = _userId;
    if (userId == null) return;
    _db.from('watch_history').delete().eq('user_id', userId).catchError((_) {});
  }

  @override
  Future<void> saveEpisodeProgress(
      int tvId, int seasonNumber, int episodeNumber, double progress) async {
    await super.saveEpisodeProgress(tvId, seasonNumber, episodeNumber, progress);
    final userId = _userId;
    if (userId == null) return;
    _db.from('progress').upsert({
      'user_id': userId,
      'content_id': tvId,
      'media_type': 'tv',
      'season': seasonNumber,
      'episode': episodeNumber,
      'progress': progress,
      'updated_at': DateTime.now().toIso8601String(),
    }).catchError((_) {});
  }

  @override
  Future<void> saveMovieProgress(int movieId, double progress) async {
    await super.saveMovieProgress(movieId, progress);
    final userId = _userId;
    if (userId == null) return;
    _db.from('progress').upsert({
      'user_id': userId,
      'content_id': movieId,
      'media_type': 'movie',
      'progress': progress,
      'updated_at': DateTime.now().toIso8601String(),
    }).catchError((_) {});
  }

  @override
  Future<void> saveLastTvWatchedEpisode(int tvId, int season, int episode) async {
    await super.saveLastTvWatchedEpisode(tvId, season, episode);
    final userId = _userId;
    if (userId == null) return;
    // Updates the watch_history row rather than upserting, since this is
    // always called after addToWatchHistory already created it.
    _db
        .from('watch_history')
        .update({'last_season': season, 'last_episode': episode})
        .eq('user_id', userId)
        .eq('movie_id', tvId)
        .catchError((_) {});
  }

  @override
  Future<void> setFavoriteGenres(List<int> genreIds) async {
    await super.setFavoriteGenres(genreIds);
    final userId = _userId;
    if (userId == null) return;
    await _db.from('favorite_genres').delete().eq('user_id', userId).catchError((_) {});
    if (genreIds.isEmpty) return;
    _db
        .from('favorite_genres')
        .upsert(genreIds.map((id) => {'user_id': userId, 'genre_id': id}).toList())
        .catchError((_) {});
  }

  /// Reconciles local and cloud state right after sign-in. If the account
  /// already has cloud data (a returning user, possibly on a new device),
  /// cloud wins and replaces local. If the cloud is empty (a brand-new
  /// account), whatever is already on this device is pushed up to seed it.
  /// Best-effort — local data stays authoritative if the network hiccups.
  Future<void> syncOnSignIn() async {
    final userId = _userId;
    if (userId == null) return;

    try {
      final results = await Future.wait([
        _db.from('watchlist').select().eq('user_id', userId),
        _db.from('watch_history').select().eq('user_id', userId).order('watched_at'),
        _db.from('progress').select().eq('user_id', userId),
        _db.from('favorite_genres').select().eq('user_id', userId),
      ]);
      final remoteWatchlist = results[0];
      final remoteHistory = results[1];
      final remoteProgress = results[2];
      final remoteGenres = results[3];

      final hasCloudData = [remoteWatchlist, remoteHistory, remoteProgress, remoteGenres]
          .any((rows) => rows.isNotEmpty);

      if (hasCloudData) {
        for (final movie in super.getWatchlist()) {
          await super.removeFromWatchlist(movie.id);
        }
        for (final row in remoteWatchlist) {
          await super.addToWatchlist(MovieModel.fromJson(row['movie_json'] as Map<String, dynamic>));
        }

        await super.clearWatchHistory();
        // Oldest first, so the most-recently-watched ends up on top locally
        // (addToWatchHistory always inserts at the front).
        for (final row in remoteHistory.reversed) {
          final movie = MovieModel.fromJson(row['movie_json'] as Map<String, dynamic>);
          await super.addToWatchHistory(movie);
          final lastSeason = row['last_season'] as int?;
          final lastEpisode = row['last_episode'] as int?;
          if (lastSeason != null && lastEpisode != null) {
            await super.saveLastTvWatchedEpisode(movie.id, lastSeason, lastEpisode);
          }
        }

        for (final row in remoteProgress) {
          final progress = (row['progress'] as num).toDouble();
          final contentId = row['content_id'] as int;
          if (row['media_type'] == 'movie') {
            await super.saveMovieProgress(contentId, progress);
          } else {
            await super.saveEpisodeProgress(
                contentId, row['season'] as int, row['episode'] as int, progress);
          }
        }

        await super.setFavoriteGenres(remoteGenres.map((row) => row['genre_id'] as int).toList());
      } else {
        for (final movie in getWatchlist()) {
          await addToWatchlist(movie);
        }
        for (final movie in getWatchHistory()) {
          await addToWatchHistory(movie);
        }
        await setFavoriteGenres(getFavoriteGenres());
      }
    } catch (_) {
      // Offline or a transient error — try again on the next sign-in/app
      // launch rather than surfacing this to the user.
    }
  }
}
