import 'package:mo_tv/core/base/base_cubit.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/movies/data/repositories/movie_repository.dart';

class HomeData {
  final List<MovieModel> trending;
  final List<MovieModel> popular;
  final List<MovieModel> topRated;

  const HomeData({
    required this.trending,
    required this.popular,
    required this.topRated,
  });
}

class HomeCubit extends BaseCubit<HomeData> {
  final BaseMovieRepository movieRepository;

  HomeCubit(this.movieRepository);

  Future<void> loadHomeData() async {
    emitLoading();

    final results = await Future.wait([
      movieRepository.getTrending(),
      movieRepository.getPopular(),
      movieRepository.getTopRated(),
    ]);

    final trendingRes = results[0];
    final popularRes = results[1];
    final topRatedRes = results[2];

    String? errorMessage;
    List<MovieModel> trending = [];
    List<MovieModel> popular = [];
    List<MovieModel> topRated = [];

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
      ));
    }
  }
}
