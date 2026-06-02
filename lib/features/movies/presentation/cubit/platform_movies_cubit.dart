import 'package:mo_tv/core/base/base_cubit.dart';
import 'package:mo_tv/core/base/base_state.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/movies/data/repositories/movie_repository.dart';

class PlatformMoviesStateData {
  final List<MovieModel> movies;
  final int currentPage;
  final bool hasReachedMax;
  final bool isMoreLoading;

  const PlatformMoviesStateData({
    required this.movies,
    required this.currentPage,
    required this.hasReachedMax,
    required this.isMoreLoading,
  });

  PlatformMoviesStateData copyWith({
    List<MovieModel>? movies,
    int? currentPage,
    bool? hasReachedMax,
    bool? isMoreLoading,
  }) {
    return PlatformMoviesStateData(
      movies: movies ?? this.movies,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isMoreLoading: isMoreLoading ?? this.isMoreLoading,
    );
  }
}

class PlatformMoviesCubit extends BaseCubit<PlatformMoviesStateData> {
  final BaseMovieRepository repository;

  PlatformMoviesCubit(this.repository);

  Future<void> loadInitialMovies(int companyId) async {
    emitLoading();
    final result = await repository.getMoviesByCompany(companyId, page: 1);
    result.fold(
      (failure) => emitError(failure.message),
      (movies) {
        emitSuccess(PlatformMoviesStateData(
          movies: movies,
          currentPage: 1,
          hasReachedMax: movies.isEmpty,
          isMoreLoading: false,
        ));
      },
    );
  }

  Future<void> loadMoreMovies(int companyId) async {
    final currentState = state;
    if (currentState is! SuccessState<PlatformMoviesStateData>) return;
    
    final currentData = currentState.data;
    if (currentData.isMoreLoading || currentData.hasReachedMax) return;

    emitSuccess(currentData.copyWith(isMoreLoading: true));

    final nextPage = currentData.currentPage + 1;
    final result = await repository.getMoviesByCompany(companyId, page: nextPage);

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
