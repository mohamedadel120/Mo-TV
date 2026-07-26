import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:mo_tv/core/base/base_cubit.dart';
import 'package:mo_tv/core/base/base_state.dart';
import 'package:mo_tv/core/errors/failures/failures.dart';
import 'package:mo_tv/core/services/app_locale_controller.dart';
import 'package:mo_tv/core/services/favorite_genres_controller.dart';
import 'package:mo_tv/core/services/kids_mode_controller.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/movies/data/repositories/movie_repository.dart';
import 'package:mo_tv/features/movies/presentation/cubit/category_movies_cubit.dart'
    show mergeMovieAndTv, CategoryFetchers;

class HomeData {
  final List<MovieModel> trending;
  final List<MovieModel> popular;
  final List<MovieModel> topRated;
  final List<MovieModel> arabicMovies;
  final List<MovieModel> arabicSeries;
  final List<MovieModel> animationMovies;
  final List<MovieModel> animationSeries;
  final List<MovieModel> arabicAnimation;
  final List<MovieModel> newReleases;
  final List<MovieModel> forYou;
  final List<MovieModel> becauseYouWatched;
  final String becauseYouWatchedTitle;

  const HomeData({
    required this.trending,
    required this.popular,
    required this.topRated,
    this.arabicMovies = const [],
    this.arabicSeries = const [],
    this.animationMovies = const [],
    this.animationSeries = const [],
    this.arabicAnimation = const [],
    this.newReleases = const [],
    this.forYou = const [],
    this.becauseYouWatched = const [],
    this.becauseYouWatchedTitle = '',
  });

  Map<String, dynamic> toJson() => {
        'trending': trending.map((m) => m.toJson()).toList(),
        'popular': popular.map((m) => m.toJson()).toList(),
        'topRated': topRated.map((m) => m.toJson()).toList(),
        'arabicMovies': arabicMovies.map((m) => m.toJson()).toList(),
        'arabicSeries': arabicSeries.map((m) => m.toJson()).toList(),
        'animationMovies': animationMovies.map((m) => m.toJson()).toList(),
        'animationSeries': animationSeries.map((m) => m.toJson()).toList(),
        'arabicAnimation': arabicAnimation.map((m) => m.toJson()).toList(),
        'newReleases': newReleases.map((m) => m.toJson()).toList(),
        'forYou': forYou.map((m) => m.toJson()).toList(),
        'becauseYouWatched': becauseYouWatched.map((m) => m.toJson()).toList(),
        'becauseYouWatchedTitle': becauseYouWatchedTitle,
      };

  factory HomeData.fromJson(Map<String, dynamic> json) {
    List<MovieModel> parse(String key) => ((json[key] as List?) ?? [])
        .map((m) => MovieModel.fromJson(m as Map<String, dynamic>))
        .toList();
    return HomeData(
      trending: parse('trending'),
      popular: parse('popular'),
      topRated: parse('topRated'),
      arabicMovies: parse('arabicMovies'),
      arabicSeries: parse('arabicSeries'),
      animationMovies: parse('animationMovies'),
      animationSeries: parse('animationSeries'),
      arabicAnimation: parse('arabicAnimation'),
      newReleases: parse('newReleases'),
      forYou: parse('forYou'),
      becauseYouWatched: parse('becauseYouWatched'),
      becauseYouWatchedTitle: json['becauseYouWatchedTitle'] as String? ?? '',
    );
  }
}

class HomeCubit extends BaseCubit<HomeData> {
  final BaseMovieRepository movieRepository;
  final AppLocaleController localeController;
  final LocalStorageService localStorageService;
  final FavoriteGenresController favoriteGenresController;
  final KidsModeController kidsModeController;

  HomeCubit(
    this.movieRepository,
    this.localeController,
    this.localStorageService,
    this.favoriteGenresController,
    this.kidsModeController,
  );

  /// Looks at recent watch history and picks the most-watched genre so a
  /// "For You" rail can be built from it when there's no explicit
  /// preference. Returns null with no history.
  int? _topWatchedGenre() {
    final history = localStorageService.getWatchHistory();
    final genreCounts = <int, int>{};
    for (final movie in history) {
      for (final genreId in movie.genreIds) {
        genreCounts[genreId] = (genreCounts[genreId] ?? 0) + 1;
      }
    }
    if (genreCounts.isEmpty) return null;
    return genreCounts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  /// "For You" genres: explicit favorites (picked in Settings) take
  /// priority over inferring from watch history.
  List<int> _forYouGenres() {
    final favorites = favoriteGenresController.value;
    if (favorites.isNotEmpty) return favorites;
    final inferred = _topWatchedGenre();
    return inferred != null ? [inferred] : const [];
  }

  List<MovieModel> _excludeJapanese(List<MovieModel> movies) =>
      movies.where((m) => m.originalLanguage != 'ja').toList();

  Future<void> loadHomeData() async {
    // Show cached data instantly (if any) while a fresh fetch runs in the
    // background — avoids a blank shimmer on every repeat app open.
    final cachedJson = localStorageService.getCachedHomeDataJson();
    final hadCache = cachedJson != null;
    if (hadCache) {
      try {
        emitSuccess(HomeData.fromJson(jsonDecode(cachedJson) as Map<String, dynamic>));
      } catch (_) {
        // Corrupt cache — ignore and fall through to a normal loading state.
      }
    }
    if (state is! SuccessState<HomeData>) {
      emitLoading();
    }

    final language = localeController.tmdbLanguageCode;
    final currentYear = DateTime.now().year;
    final kidsMode = kidsModeController.value;
    final forYouGenres = _forYouGenres();
    if (forYouGenres.isNotEmpty) {
      CategoryFetchers.register(
        'forYou',
        (repo, page, lang) => mergeMovieAndTv(
          repo.discoverMovies(anyGenres: forYouGenres, kidsMode: kidsMode, page: page, language: lang),
          repo.discoverTv(anyGenres: forYouGenres, kidsMode: kidsMode, page: page, language: lang),
        ),
      );
    }

    // Most-recently-watched title drives the "Because You Watched" rail —
    // TMDB's own per-title recommendations, reusing the same repository
    // method movie_details_screen.dart's "More Like This" section uses.
    final watchHistory = localStorageService.getWatchHistory();
    final recommendationSource = watchHistory.isNotEmpty ? watchHistory.first : null;
    if (recommendationSource != null) {
      CategoryFetchers.register(
        'becauseYouWatched',
        (repo, page, lang) => repo.getRecommendations(
          recommendationSource.id,
          recommendationSource.mediaType,
          page: page,
        ),
      );
    }

    final results = await Future.wait([
      movieRepository.getTrending(language: language),
      movieRepository.getPopular(language: language),
      movieRepository.getTopRated(language: language),
      movieRepository.discoverMovies(originalLanguage: 'ar', kidsMode: kidsMode, language: language),
      movieRepository.discoverTv(originalLanguage: 'ar', kidsMode: kidsMode, language: language),
      movieRepository.discoverMovies(genres: const [16], kidsMode: kidsMode, language: language),
      movieRepository.discoverTv(genres: const [16], kidsMode: kidsMode, language: language),
      // Animation genuinely produced in Arabic — not foreign cartoons dubbed
      // into Arabic, since TMDB has no usable data for actual dubbing.
      mergeMovieAndTv(
        movieRepository.discoverMovies(
            genres: const [16], originalLanguage: 'ar', kidsMode: kidsMode, language: language),
        movieRepository.discoverTv(
            genres: const [16], originalLanguage: 'ar', kidsMode: kidsMode, language: language),
      ),
      mergeMovieAndTv(
        movieRepository.discoverMovies(primaryReleaseYear: currentYear, kidsMode: kidsMode, language: language),
        movieRepository.discoverTv(firstAirDateYear: currentYear, kidsMode: kidsMode, language: language),
      ),
      forYouGenres.isNotEmpty
          ? mergeMovieAndTv(
              movieRepository.discoverMovies(anyGenres: forYouGenres, kidsMode: kidsMode, language: language),
              movieRepository.discoverTv(anyGenres: forYouGenres, kidsMode: kidsMode, language: language),
            )
          : Future.value(const Right<GFailure, List<MovieModel>>([])),
      recommendationSource != null
          ? movieRepository.getRecommendations(recommendationSource.id, recommendationSource.mediaType)
          : Future.value(const Right<GFailure, List<MovieModel>>([])),
    ]);

    final trendingRes = results[0];
    final popularRes = results[1];
    final topRatedRes = results[2];
    final arabicMoviesRes = results[3];
    final arabicSeriesRes = results[4];
    final animationMoviesRes = results[5];
    final animationSeriesRes = results[6];
    final arabicAnimationRes = results[7];
    final newReleasesRes = results[8];
    final forYouRes = results[9];
    final becauseYouWatchedRes = results[10];

    String? errorMessage;
    List<MovieModel> trending = [];
    List<MovieModel> popular = [];
    List<MovieModel> topRated = [];
    List<MovieModel> arabicMovies = [];
    List<MovieModel> arabicSeries = [];
    List<MovieModel> animationMovies = [];
    List<MovieModel> animationSeries = [];
    List<MovieModel> arabicAnimation = [];
    List<MovieModel> newReleases = [];
    List<MovieModel> forYou = [];
    List<MovieModel> becauseYouWatched = [];

    trendingRes.fold(
      (f) => errorMessage = f.message,
      (data) => trending = data,
    );

    popularRes.fold(
      (f) => errorMessage = f.message,
      (data) => popular = data,
    );

    topRatedRes.fold(
      (f) => errorMessage = f.message,
      (data) => topRated = data,
    );

    // All of these rails are supplementary — don't fail the whole home
    // screen if only these come back empty/erroring.
    arabicMoviesRes.fold((_) {}, (data) => arabicMovies = data);
    arabicSeriesRes.fold((_) {}, (data) => arabicSeries = data);
    // Exclude anime (Japanese-language animation) from the general
    // Animation rails — it dominates TMDB's Animation genre otherwise.
    animationMoviesRes.fold(
        (_) {}, (data) => animationMovies = _excludeJapanese(data));
    animationSeriesRes.fold(
        (_) {}, (data) => animationSeries = _excludeJapanese(data));
    arabicAnimationRes.fold((_) {}, (data) => arabicAnimation = data);
    newReleasesRes.fold((_) {}, (data) => newReleases = data);
    forYouRes.fold((_) {}, (data) => forYou = data);
    becauseYouWatchedRes.fold((_) {}, (data) => becauseYouWatched = data);

    if (errorMessage != null &&
        trending.isEmpty &&
        popular.isEmpty &&
        topRated.isEmpty) {
      // If we already showed cached data, keep it rather than replacing a
      // working screen with an error over a transient network failure.
      if (!hadCache) {
        emitError(errorMessage!);
      }
    } else {
      final homeData = HomeData(
        trending: trending,
        popular: popular,
        topRated: topRated,
        arabicMovies: arabicMovies,
        arabicSeries: arabicSeries,
        animationMovies: animationMovies,
        animationSeries: animationSeries,
        arabicAnimation: arabicAnimation,
        newReleases: newReleases,
        forYou: forYou,
        becauseYouWatched: becauseYouWatched,
        becauseYouWatchedTitle: recommendationSource?.title ?? '',
      );
      emitSuccess(homeData);
      await localStorageService.setCachedHomeDataJson(jsonEncode(homeData.toJson()));
    }
  }
}
