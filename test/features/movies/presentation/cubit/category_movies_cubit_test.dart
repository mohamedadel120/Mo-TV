import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mo_tv/core/base/base_state.dart';
import 'package:mo_tv/core/services/app_locale_controller.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/movies/data/repositories/movie_repository.dart';
import 'package:mo_tv/features/movies/presentation/cubit/category_movies_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockMovieRepository extends Mock implements BaseMovieRepository {}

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
  late _MockMovieRepository repository;
  late AppLocaleController localeController;

  // A fetcher registered directly under a test-only id, bypassing the real
  // discover-endpoint fetchers (and their sl<KidsModeController>() lookup)
  // so this only exercises CategoryMoviesCubit's own pagination logic.
  const testCategoryId = 'test_category';

  setUpAll(() {
    CategoryFetchers.register(
      testCategoryId,
      (repo, page, language) => repo.getPopular(page: page, language: language),
    );
  });

  setUp(() async {
    repository = _MockMovieRepository();
    SharedPreferences.setMockInitialValues({});
    localeController = AppLocaleController(LocalStorageService(await SharedPreferences.getInstance()));
  });

  group('CategoryMoviesCubit', () {
    blocTest<CategoryMoviesCubit, BaseState>(
      'loadInitialMovies emits the first page of results',
      build: () {
        when(() => repository.getPopular(page: 1, language: any(named: 'language')))
            .thenAnswer((_) async => Right([_movie(1), _movie(2)]));
        return CategoryMoviesCubit(repository, localeController, testCategoryId);
      },
      act: (cubit) => cubit.loadInitialMovies(),
      expect: () => [
        isA<LoadingState>(),
        isA<SuccessState<CategoryMoviesStateData>>().having(
          (s) => s.data.movies.length,
          'movies.length',
          2,
        ),
      ],
    );

    blocTest<CategoryMoviesCubit, BaseState>(
      'loadMoreMovies appends the next page and advances currentPage',
      build: () {
        when(() => repository.getPopular(page: 1, language: any(named: 'language')))
            .thenAnswer((_) async => Right([_movie(1)]));
        when(() => repository.getPopular(page: 2, language: any(named: 'language')))
            .thenAnswer((_) async => Right([_movie(2)]));
        return CategoryMoviesCubit(repository, localeController, testCategoryId);
      },
      act: (cubit) async {
        await cubit.loadInitialMovies();
        await cubit.loadMoreMovies();
      },
      verify: (cubit) {
        final data = (cubit.state as SuccessState<CategoryMoviesStateData>).data;
        expect(data.movies.map((m) => m.id).toList(), [1, 2]);
        expect(data.currentPage, 2);
        expect(data.hasReachedMax, isFalse);
      },
    );

    blocTest<CategoryMoviesCubit, BaseState>(
      'loadMoreMovies marks hasReachedMax once a page comes back empty',
      build: () {
        when(() => repository.getPopular(page: 1, language: any(named: 'language')))
            .thenAnswer((_) async => Right([_movie(1)]));
        when(() => repository.getPopular(page: 2, language: any(named: 'language')))
            .thenAnswer((_) async => const Right([]));
        return CategoryMoviesCubit(repository, localeController, testCategoryId);
      },
      act: (cubit) async {
        await cubit.loadInitialMovies();
        await cubit.loadMoreMovies();
      },
      verify: (cubit) {
        final data = (cubit.state as SuccessState<CategoryMoviesStateData>).data;
        expect(data.hasReachedMax, isTrue);
        expect(data.movies.length, 1);
      },
    );

    blocTest<CategoryMoviesCubit, BaseState>(
      'loadMoreMovies is a no-op once hasReachedMax is already true',
      build: () {
        when(() => repository.getPopular(page: 1, language: any(named: 'language')))
            .thenAnswer((_) async => const Right([]));
        return CategoryMoviesCubit(repository, localeController, testCategoryId);
      },
      act: (cubit) async {
        await cubit.loadInitialMovies();
        await cubit.loadMoreMovies();
      },
      verify: (_) {
        // Only page 1 should ever have been requested.
        verify(() => repository.getPopular(page: 1, language: any(named: 'language'))).called(1);
        verifyNever(() => repository.getPopular(page: 2, language: any(named: 'language')));
      },
    );
  });
}
