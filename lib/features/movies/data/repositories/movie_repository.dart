import 'package:dartz/dartz.dart';
import 'package:mo_tv/core/base/base_repository.dart';
import 'package:mo_tv/core/errors/failures/failures.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/movies/data/models/cast_model.dart';
import 'package:mo_tv/features/movies/data/models/tv_show_details_model.dart';
import 'package:mo_tv/features/movies/data/models/company_model.dart';
import 'package:mo_tv/features/movies/data/models/actor_profile_model.dart';
import 'package:mo_tv/features/movies/data/services/movie_service.dart';

abstract class BaseMovieRepository {
  Future<Either<GFailure, List<MovieModel>>> getTrending({int page = 1, String language = 'en-US'});
  Future<Either<GFailure, List<MovieModel>>> getPopular({int page = 1, String language = 'en-US'});
  Future<Either<GFailure, List<MovieModel>>> getTopRated({int page = 1, String language = 'en-US'});
  Future<Either<GFailure, List<MovieModel>>> discoverMovies({
    List<int>? genres,
    String? originalLanguage,
    String? originCountry,
    int page = 1,
    String language = 'en-US',
  });
  Future<Either<GFailure, List<MovieModel>>> discoverTv({
    List<int>? genres,
    String? originalLanguage,
    String? originCountry,
    int? withNetworks,
    int page = 1,
    String language = 'en-US',
  });
  Future<Either<GFailure, List<CastModel>>> getCast(int id, String mediaType);
  Future<Either<GFailure, List<SeasonModel>>> getTvSeasons(int id);
  Future<Either<GFailure, List<EpisodeModel>>> getSeasonEpisodes(int tvId, int seasonNumber);
  Future<Either<GFailure, List<MovieModel>>> search(String query);
  Future<Either<GFailure, List<MovieModel>>> getActorCredits(int actorId);
  Future<Either<GFailure, ActorProfileModel>> getActorProfile(int actorId);
  Future<Either<GFailure, List<MovieModel>>> getRecommendations(int id, String mediaType);
  Future<Either<GFailure, List<MovieModel>>> getMoviesByCompany(int companyId, {int page = 1});
  Future<Either<GFailure, CompanyModel>> getCompanyDetails(int companyId);
}

class MovieRepository extends BaseRepository implements BaseMovieRepository {
  final MovieService service;

  MovieRepository(this.service);

  @override
  Future<Either<GFailure, List<MovieModel>>> getTrending({int page = 1, String language = 'en-US'}) async {
    return await safeCall(() => service.getTrending(page: page, language: language));
  }

  @override
  Future<Either<GFailure, List<MovieModel>>> getPopular({int page = 1, String language = 'en-US'}) async {
    return await safeCall(() => service.getPopular(page: page, language: language));
  }

  @override
  Future<Either<GFailure, List<MovieModel>>> getTopRated({int page = 1, String language = 'en-US'}) async {
    return await safeCall(() => service.getTopRated(page: page, language: language));
  }

  @override
  Future<Either<GFailure, List<MovieModel>>> discoverMovies({
    List<int>? genres,
    String? originalLanguage,
    String? originCountry,
    int page = 1,
    String language = 'en-US',
  }) async {
    return await safeCall(() => service.discoverMovies(
          genres: genres,
          originalLanguage: originalLanguage,
          originCountry: originCountry,
          page: page,
          language: language,
        ));
  }

  @override
  Future<Either<GFailure, List<MovieModel>>> discoverTv({
    List<int>? genres,
    String? originalLanguage,
    String? originCountry,
    int? withNetworks,
    int page = 1,
    String language = 'en-US',
  }) async {
    return await safeCall(() => service.discoverTv(
          genres: genres,
          originalLanguage: originalLanguage,
          originCountry: originCountry,
          withNetworks: withNetworks,
          page: page,
          language: language,
        ));
  }

  @override
  Future<Either<GFailure, List<CastModel>>> getCast(int id, String mediaType) async {
    return await safeCall(() => service.getCast(id, mediaType));
  }

  @override
  Future<Either<GFailure, List<SeasonModel>>> getTvSeasons(int id) async {
    return await safeCall(() => service.getTvSeasons(id));
  }

  @override
  Future<Either<GFailure, List<EpisodeModel>>> getSeasonEpisodes(int tvId, int seasonNumber) async {
    return await safeCall(() => service.getSeasonEpisodes(tvId, seasonNumber));
  }

  @override
  Future<Either<GFailure, List<MovieModel>>> search(String query) async {
    return await safeCall(() => service.search(query));
  }

  @override
  Future<Either<GFailure, List<MovieModel>>> getActorCredits(int actorId) async {
    return await safeCall(() => service.getActorCredits(actorId));
  }

  @override
  Future<Either<GFailure, ActorProfileModel>> getActorProfile(int actorId) async {
    return await safeCall(() => service.getActorProfile(actorId));
  }

  @override
  Future<Either<GFailure, List<MovieModel>>> getRecommendations(int id, String mediaType) async {
    return await safeCall(() => service.getRecommendations(id, mediaType));
  }

  @override
  Future<Either<GFailure, List<MovieModel>>> getMoviesByCompany(int companyId, {int page = 1}) async {
    return await safeCall(() => service.getMoviesByCompany(companyId, page: page));
  }

  @override
  Future<Either<GFailure, CompanyModel>> getCompanyDetails(int companyId) async {
    return await safeCall(() => service.getCompanyDetails(companyId));
  }
}
