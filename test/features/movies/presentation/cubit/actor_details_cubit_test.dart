import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mo_tv/core/base/base_state.dart';
import 'package:mo_tv/core/errors/failures/failures.dart';
import 'package:mo_tv/features/movies/data/models/actor_profile_model.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/movies/data/repositories/movie_repository.dart';
import 'package:mo_tv/features/movies/presentation/cubit/actor_details_cubit.dart';

class _MockMovieRepository extends Mock implements BaseMovieRepository {}

MovieModel _movie(int id, String mediaType, String releaseDate) => MovieModel(
      id: id,
      title: 'Title $id',
      overview: '',
      backdropPath: '',
      posterPath: '',
      releaseDate: releaseDate,
      voteAverage: 0,
      mediaType: mediaType,
    );

void main() {
  late _MockMovieRepository repository;

  setUp(() {
    repository = _MockMovieRepository();
  });

  group('ActorDetailsCubit', () {
    blocTest<ActorDetailsCubit, BaseState>(
      'sorts movies and TV shows newest-first by release date, pushing '
      'titles with an unknown release date to the end',
      build: () {
        when(() => repository.getActorCredits(1)).thenAnswer(
          (_) async => Right([
            _movie(1, 'movie', '2020-01-01'),
            _movie(2, 'movie', '2023-06-15'),
            _movie(3, 'movie', ''),
            _movie(4, 'tv', '2019-01-01'),
            _movie(5, 'tv', '2024-01-01'),
          ]),
        );
        when(() => repository.getActorProfile(1)).thenAnswer(
          (_) async => const Right(ActorProfileModel(biography: 'bio')),
        );
        return ActorDetailsCubit(repository);
      },
      act: (cubit) => cubit.loadActorCredits(1),
      verify: (cubit) {
        final data = (cubit.state as SuccessState<ActorDetailsData>).data;
        expect(data.movies.map((m) => m.id).toList(), [2, 1, 3]);
        expect(data.tvShows.map((m) => m.id).toList(), [5, 4]);
        expect(data.profile?.biography, 'bio');
      },
    );

    blocTest<ActorDetailsCubit, BaseState>(
      'emits an error state when fetching credits fails',
      build: () {
        when(() => repository.getActorCredits(1))
            .thenAnswer((_) async => const Left(ServerFailure('boom')));
        when(() => repository.getActorProfile(1)).thenAnswer(
          (_) async => const Right(ActorProfileModel(biography: '')),
        );
        return ActorDetailsCubit(repository);
      },
      act: (cubit) => cubit.loadActorCredits(1),
      expect: () => [isA<LoadingState>(), isA<ErrorState>()],
    );
  });
}
