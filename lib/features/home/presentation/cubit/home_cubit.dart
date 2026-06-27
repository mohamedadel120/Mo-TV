import 'package:mo_tv/core/base/base_cubit.dart';
import 'package:mo_tv/core/services/app_locale_controller.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/movies/data/repositories/movie_repository.dart';

class HomeData {
  final List<MovieModel> trending;
  final List<MovieModel> popular;
  final List<MovieModel> topRated;
  final List<MovieModel> arabicMovies;
  final List<MovieModel> arabicSeries;
  final List<MovieModel> animationMovies;
  final List<MovieModel> animationSeries;
  final List<MovieModel> dubbedAnimation;

  const HomeData({
    required this.trending,
    required this.popular,
    required this.topRated,
    this.arabicMovies = const [],
    this.arabicSeries = const [],
    this.animationMovies = const [],
    this.animationSeries = const [],
    this.dubbedAnimation = const [],
  });
}

class HomeCubit extends BaseCubit<HomeData> {
  final BaseMovieRepository movieRepository;
  final AppLocaleController localeController;

  HomeCubit(this.movieRepository, this.localeController);

  Future<void> loadHomeData() async {
    emitLoading();

    final language = localeController.tmdbLanguageCode;
    final results = await Future.wait([
      movieRepository.getTrending(language: language),
      movieRepository.getPopular(language: language),
      movieRepository.getTopRated(language: language),
      movieRepository.discoverMovies(originalLanguage: 'ar', language: language),
      movieRepository.discoverTv(originalLanguage: 'ar', language: language),
      movieRepository.discoverMovies(genres: const [16], language: language),
      movieRepository.discoverTv(genres: const [16], language: language),
      // Spacetoon (TMDB network 5083) — practical proxy for "dubbed into
      // Arabic" cartoons/anime, since TMDB has no dub-audio-track filter.
      movieRepository.discoverTv(genres: const [16], withNetworks: 5083, language: language),
    ]);

    final trendingRes = results[0];
    final popularRes = results[1];
    final topRatedRes = results[2];
    final arabicMoviesRes = results[3];
    final arabicSeriesRes = results[4];
    final animationMoviesRes = results[5];
    final animationSeriesRes = results[6];
    final dubbedAnimationRes = results[7];

    String? errorMessage;
    List<MovieModel> trending = [];
    List<MovieModel> popular = [];
    List<MovieModel> topRated = [];
    List<MovieModel> arabicMovies = [];
    List<MovieModel> arabicSeries = [];
    List<MovieModel> animationMovies = [];
    List<MovieModel> animationSeries = [];
    List<MovieModel> dubbedAnimation = [];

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

    // Arabic and animation rails are supplementary — don't fail the whole
    // home screen if only these come back empty/erroring.
    arabicMoviesRes.fold((_) {}, (data) => arabicMovies = data);
    arabicSeriesRes.fold((_) {}, (data) => arabicSeries = data);
    animationMoviesRes.fold((_) {}, (data) => animationMovies = data);
    animationSeriesRes.fold((_) {}, (data) => animationSeries = data);
    dubbedAnimationRes.fold((_) {}, (data) => dubbedAnimation = data);

    if (errorMessage != null &&
        trending.isEmpty &&
        popular.isEmpty &&
        topRated.isEmpty) {
      emitError(errorMessage!);
    } else {
      emitSuccess(HomeData(
        trending: trending,
        popular: popular,
        topRated: topRated,
        arabicMovies: arabicMovies,
        arabicSeries: arabicSeries,
        animationMovies: animationMovies,
        animationSeries: animationSeries,
        dubbedAnimation: dubbedAnimation,
      ));
    }
  }
}
