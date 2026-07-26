import 'package:dartz/dartz.dart';
import 'package:mo_tv/core/base/base_cubit.dart';
import 'package:mo_tv/core/errors/failures/failures.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/movies/data/models/actor_profile_model.dart';
import 'package:mo_tv/features/movies/data/repositories/movie_repository.dart';

class ActorDetailsData {
  final List<MovieModel> movies;
  final List<MovieModel> tvShows;
  final ActorProfileModel? profile;

  const ActorDetailsData({
    required this.movies,
    required this.tvShows,
    this.profile,
  });
}

class ActorDetailsCubit extends BaseCubit<ActorDetailsData> {
  final BaseMovieRepository movieRepository;

  ActorDetailsCubit(this.movieRepository);

  Future<void> loadActorCredits(int actorId) async {
    emitLoading();
    final results = await Future.wait([
      movieRepository.getActorCredits(actorId),
      movieRepository.getActorProfile(actorId),
    ]);

    final creditsResult = results[0] as Either<GFailure, List<MovieModel>>;
    final profileResult = results[1] as Either<GFailure, ActorProfileModel>;

    creditsResult.fold(
      (failure) => emitError('Failed to load actor credits: ${failure.message}'),
      (credits) {
        // Newest work first — release date descending, empty/unknown dates last.
        int byNewest(MovieModel a, MovieModel b) => b.releaseDate.compareTo(a.releaseDate);
        final movies = credits.where((c) => c.mediaType == 'movie').toList()
          ..sort(byNewest);
        final tvShows = credits.where((c) => c.mediaType == 'tv').toList()
          ..sort(byNewest);

        profileResult.fold(
          (failure) {
            emitSuccess(ActorDetailsData(movies: movies, tvShows: tvShows, profile: null));
          },
          (profile) {
            emitSuccess(ActorDetailsData(movies: movies, tvShows: tvShows, profile: profile));
          },
        );
      },
    );
  }
}
