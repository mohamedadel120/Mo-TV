import 'package:dartz/dartz.dart';
import 'package:mo_tv/core/base/base_cubit.dart';
import 'package:mo_tv/core/base/base_state.dart';
import 'package:mo_tv/core/errors/failures/failures.dart';
import 'package:mo_tv/core/services/app_locale_controller.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/movies/data/repositories/movie_repository.dart';

typedef CategoryPageFetcher = Future<Either<GFailure, List<MovieModel>>> Function(
  BaseMovieRepository repository,
  int page,
  String language,
);

/// Maps a stable category id (NOT the localized display title) to the
/// repository call that fetches its pages. Adding a new home rail only
/// requires adding an entry here — no cubit/screen changes needed.
/// Keeping ids stable (rather than keying off the displayed, localized
/// title) lets "View All" keep working regardless of the active language.
class CategoryFetchers {
  static final Map<String, CategoryPageFetcher> _fetchers = {
    'trendingNow': (repo, page, language) => repo.getTrending(page: page, language: language),
    'popular': (repo, page, language) => repo.getPopular(page: page, language: language),
    'topRated': (repo, page, language) => repo.getTopRated(page: page, language: language),
    'arabicMovies': (repo, page, language) =>
        repo.discoverMovies(originalLanguage: 'ar', page: page, language: language),
    'arabicSeries': (repo, page, language) =>
        repo.discoverTv(originalLanguage: 'ar', page: page, language: language),
    'animationMovies': (repo, page, language) =>
        repo.discoverMovies(genres: const [16], page: page, language: language),
    'animationSeries': (repo, page, language) =>
        repo.discoverTv(genres: const [16], page: page, language: language),
    // Spacetoon (TMDB network 5083) is the major pan-Arab dubbing network for
    // cartoons/anime — used as the practical proxy for "dubbed into Arabic"
    // since TMDB doesn't expose dub-audio-track filters via discover.
    'dubbedAnimation': (repo, page, language) =>
        repo.discoverTv(genres: const [16], withNetworks: 5083, page: page, language: language),
  };

  static CategoryPageFetcher fetcherFor(String id) {
    return _fetchers[id] ?? (repo, page, language) => repo.getTrending(page: page, language: language);
  }

  static void register(String id, CategoryPageFetcher fetcher) {
    _fetchers[id] = fetcher;
  }
}

class CategoryMoviesStateData {
  final List<MovieModel> movies;
  final int currentPage;
  final bool hasReachedMax;
  final bool isMoreLoading;

  const CategoryMoviesStateData({
    required this.movies,
    required this.currentPage,
    required this.hasReachedMax,
    required this.isMoreLoading,
  });

  CategoryMoviesStateData copyWith({
    List<MovieModel>? movies,
    int? currentPage,
    bool? hasReachedMax,
    bool? isMoreLoading,
  }) {
    return CategoryMoviesStateData(
      movies: movies ?? this.movies,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isMoreLoading: isMoreLoading ?? this.isMoreLoading,
    );
  }
}

class CategoryMoviesCubit extends BaseCubit<CategoryMoviesStateData> {
  final BaseMovieRepository repository;
  final AppLocaleController localeController;
  final String categoryId;

  CategoryMoviesCubit(this.repository, this.localeController, this.categoryId);

  Future<void> loadInitialMovies() async {
    emitLoading();
    final result = await CategoryFetchers.fetcherFor(categoryId)(
      repository,
      1,
      localeController.tmdbLanguageCode,
    );

    result.fold(
      (failure) => emitError(failure.message),
      (movies) {
        emitSuccess(CategoryMoviesStateData(
          movies: movies,
          currentPage: 1,
          hasReachedMax: movies.isEmpty,
          isMoreLoading: false,
        ));
      },
    );
  }

  Future<void> loadMoreMovies() async {
    final currentState = state;
    if (currentState is! SuccessState<CategoryMoviesStateData>) return;

    final currentData = currentState.data;
    if (currentData.isMoreLoading || currentData.hasReachedMax) return;

    emitSuccess(currentData.copyWith(isMoreLoading: true));

    final nextPage = currentData.currentPage + 1;
    final result = await CategoryFetchers.fetcherFor(categoryId)(
      repository,
      nextPage,
      localeController.tmdbLanguageCode,
    );

    result.fold(
      (failure) {
        emitSuccess(currentData.copyWith(isMoreLoading: false));
      },
      (fetched) {
        if (fetched.isEmpty) {
          emitSuccess(currentData.copyWith(isMoreLoading: false, hasReachedMax: true));
        } else {
          emitSuccess(currentData.copyWith(
            movies: [...currentData.movies, ...fetched],
            isMoreLoading: false,
            currentPage: nextPage,
          ));
        }
      },
    );
  }
}
