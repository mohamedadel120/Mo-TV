import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mo_tv/core/base/base_state.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/profile/presentation/cubit/watchlist_cubit.dart';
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

  group('WatchlistCubit', () {
    blocTest<WatchlistCubit, BaseState>(
      'loadWatchlist emits the persisted list',
      build: () => WatchlistCubit(storage),
      act: (cubit) => cubit.loadWatchlist(),
      expect: () => [
        isA<LoadingState>(),
        isA<SuccessState<List<MovieModel>>>().having((s) => s.data, 'data', isEmpty),
      ],
    );

    blocTest<WatchlistCubit, BaseState>(
      'toggleWatchlist adds a movie that is not yet on the list',
      build: () => WatchlistCubit(storage),
      act: (cubit) => cubit.toggleWatchlist(_movie(1)),
      verify: (cubit) {
        expect(cubit.isFavorite(1), isTrue);
        final data = (cubit.state as SuccessState<List<MovieModel>>).data;
        expect(data.map((m) => m.id), [1]);
      },
    );

    blocTest<WatchlistCubit, BaseState>(
      'toggleWatchlist removes a movie already on the list',
      build: () => WatchlistCubit(storage),
      act: (cubit) async {
        await cubit.toggleWatchlist(_movie(1));
        await cubit.toggleWatchlist(_movie(1));
      },
      verify: (cubit) {
        expect(cubit.isFavorite(1), isFalse);
        final data = (cubit.state as SuccessState<List<MovieModel>>).data;
        expect(data, isEmpty);
      },
    );
  });
}
