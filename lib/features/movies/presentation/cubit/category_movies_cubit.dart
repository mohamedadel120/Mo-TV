import 'package:mo_tv/core/base/base_cubit.dart';
import 'package:mo_tv/core/base/base_state.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/movies/data/repositories/movie_repository.dart';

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
  final String categoryTitle;

  CategoryMoviesCubit(this.repository, this.categoryTitle);

  Future<void> loadInitialMovies() async {
    emitLoading();
    final result = categoryTitle == 'Trending Now'
        ? await repository.getTrending(page: 1)
        : categoryTitle == 'Popular'
            ? await repository.getPopular(page: 1)
            : await repository.getTopRated(page: 1);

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
    final result = categoryTitle == 'Trending Now'
        ? await repository.getTrending(page: nextPage)
        : categoryTitle == 'Popular'
            ? await repository.getPopular(page: nextPage)
            : await repository.getTopRated(page: nextPage);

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
