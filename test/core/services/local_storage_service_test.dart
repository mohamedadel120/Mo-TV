import 'package:flutter_test/flutter_test.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

MovieModel _movie(int id) => MovieModel(
      id: id,
      title: 'Title $id',
      overview: '',
      backdropPath: '',
      posterPath: '',
      releaseDate: '',
      voteAverage: 0,
    );

void main() {
  late LocalStorageService storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = LocalStorageService(await SharedPreferences.getInstance());
  });

  group('watch history', () {
    test('caps history at 15 items, dropping the oldest', () async {
      for (var i = 1; i <= 16; i++) {
        await storage.addToWatchHistory(_movie(i));
      }
      final history = storage.getWatchHistory();
      expect(history.length, 15);
      expect(history.first.id, 16); // most recent first
      expect(history.map((m) => m.id), isNot(contains(1))); // oldest dropped
    });

    test('re-watching a title moves it back to the top instead of duplicating', () async {
      await storage.addToWatchHistory(_movie(1));
      await storage.addToWatchHistory(_movie(2));
      await storage.addToWatchHistory(_movie(1));
      final history = storage.getWatchHistory();
      expect(history.map((m) => m.id).toList(), [1, 2]);
    });
  });

  group('watchlist', () {
    test('add/remove/isInWatchlist round-trip correctly', () async {
      expect(storage.isInWatchlist(1), isFalse);
      await storage.addToWatchlist(_movie(1));
      expect(storage.isInWatchlist(1), isTrue);
      await storage.removeFromWatchlist(1);
      expect(storage.isInWatchlist(1), isFalse);
    });

    test('adding the same movie twice does not duplicate it', () async {
      await storage.addToWatchlist(_movie(1));
      await storage.addToWatchlist(_movie(1));
      expect(storage.getWatchlist().length, 1);
    });
  });

  group('progress tracking', () {
    test('episode progress defaults to 0.0 and persists what is saved', () async {
      expect(storage.getEpisodeProgress(1, 1, 1), 0.0);
      await storage.saveEpisodeProgress(1, 1, 1, 0.42);
      expect(storage.getEpisodeProgress(1, 1, 1), 0.42);
    });

    test('last watched TV episode defaults to season 1 episode 1', () {
      final last = storage.getLastTvWatchedEpisode(1);
      expect(last, {'season': 1, 'episode': 1});
    });
  });

  group('subtitle language preference', () {
    test('defaults to auto', () {
      expect(storage.getSubtitleLanguagePref(), 'auto');
    });

    test('persists an explicit choice', () async {
      await storage.setSubtitleLanguagePref('off');
      expect(storage.getSubtitleLanguagePref(), 'off');
    });
  });

  group('kids mode', () {
    test('defaults to disabled', () {
      expect(storage.getKidsMode(), isFalse);
    });

    test('persists once enabled', () async {
      await storage.setKidsMode(true);
      expect(storage.getKidsMode(), isTrue);
    });
  });
}
