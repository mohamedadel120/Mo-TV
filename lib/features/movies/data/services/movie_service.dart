import 'package:mo_tv/core/base/base_service.dart';
import 'package:mo_tv/core/networking/api_client.dart';
import 'package:mo_tv/core/network/api_constants.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/movies/data/models/cast_model.dart';
import 'package:mo_tv/features/movies/data/models/tv_show_details_model.dart';
import 'package:mo_tv/features/movies/data/models/company_model.dart';

import 'package:mo_tv/features/movies/data/models/actor_profile_model.dart';

class MovieService extends BaseService {
  MovieService(super.apiClient);

  Future<List<MovieModel>> getTrending({int page = 1, String language = 'en-US'}) async {
    return await handleDirectApiRequest<List<MovieModel>>(
      httpMethod: HttpMethods.get,
      endPoint: '/trending/all/day',
      queryParameters: {'api_key': ApiConstants.apiKey, 'page': page, 'language': language},
      fromJson: (json) => List<MovieModel>.from(
        (json['results'] as List).map((x) => MovieModel.fromJson(x)),
      ),
    );
  }

  Future<List<MovieModel>> getPopular({int page = 1, String language = 'en-US'}) async {
    return await handleDirectApiRequest<List<MovieModel>>(
      httpMethod: HttpMethods.get,
      endPoint: '/movie/popular',
      queryParameters: {'api_key': ApiConstants.apiKey, 'page': page, 'language': language},
      fromJson: (json) => List<MovieModel>.from(
        (json['results'] as List).map((x) => MovieModel.fromJson(x)),
      ),
    );
  }

  Future<List<MovieModel>> getTopRated({int page = 1, String language = 'en-US'}) async {
    return await handleDirectApiRequest<List<MovieModel>>(
      httpMethod: HttpMethods.get,
      endPoint: '/movie/top_rated',
      queryParameters: {'api_key': ApiConstants.apiKey, 'page': page, 'language': language},
      fromJson: (json) => List<MovieModel>.from(
        (json['results'] as List).map((x) => MovieModel.fromJson(x)),
      ),
    );
  }

  /// Discovers movies matching the given filters (genre ids, original
  /// language, origin country). Used to build dynamic rails such as
  /// "Arabic Movies" or "Animation" without a dedicated endpoint per rail.
  Future<List<MovieModel>> discoverMovies({
    List<int>? genres,
    String? originalLanguage,
    String? originCountry,
    int page = 1,
    String language = 'en-US',
  }) async {
    return await handleDirectApiRequest<List<MovieModel>>(
      httpMethod: HttpMethods.get,
      endPoint: '/discover/movie',
      queryParameters: {
        'api_key': ApiConstants.apiKey,
        'page': page,
        'language': language,
        if (genres != null && genres.isNotEmpty) 'with_genres': genres.join(','),
        'with_original_language': ?originalLanguage,
        'with_origin_country': ?originCountry,
      },
      fromJson: (json) => List<MovieModel>.from((json['results'] as List).map((x) {
        x['media_type'] = 'movie';
        return MovieModel.fromJson(x);
      })),
    );
  }

  /// Same as [discoverMovies] but for TV/series via `/discover/tv`.
  Future<List<MovieModel>> discoverTv({
    List<int>? genres,
    String? originalLanguage,
    String? originCountry,
    int? withNetworks,
    int page = 1,
    String language = 'en-US',
  }) async {
    return await handleDirectApiRequest<List<MovieModel>>(
      httpMethod: HttpMethods.get,
      endPoint: '/discover/tv',
      queryParameters: {
        'api_key': ApiConstants.apiKey,
        'page': page,
        'language': language,
        if (genres != null && genres.isNotEmpty) 'with_genres': genres.join(','),
        'with_original_language': ?originalLanguage,
        'with_origin_country': ?originCountry,
        'with_networks': ?withNetworks,
      },
      fromJson: (json) => List<MovieModel>.from((json['results'] as List).map((x) {
        x['media_type'] = 'tv';
        return MovieModel.fromJson(x);
      })),
    );
  }

  Future<List<CastModel>> getCast(int id, String mediaType) async {
    final type = mediaType == 'tv' ? 'tv' : 'movie';
    return await handleDirectApiRequest<List<CastModel>>(
      httpMethod: HttpMethods.get,
      endPoint: '/$type/$id/credits',
      queryParameters: {'api_key': ApiConstants.apiKey},
      fromJson: (json) => List<CastModel>.from(
        (json['cast'] as List).map((x) => CastModel.fromJson(x)),
      ),
    );
  }

  Future<List<SeasonModel>> getTvSeasons(int id) async {
    return await handleDirectApiRequest<List<SeasonModel>>(
      httpMethod: HttpMethods.get,
      endPoint: '/tv/$id',
      queryParameters: {'api_key': ApiConstants.apiKey},
      fromJson: (json) => List<SeasonModel>.from(
        (json['seasons'] as List).map((x) => SeasonModel.fromJson(x)),
      ),
    );
  }

  Future<List<EpisodeModel>> getSeasonEpisodes(int tvId, int seasonNumber) async {
    return await handleDirectApiRequest<List<EpisodeModel>>(
      httpMethod: HttpMethods.get,
      endPoint: '/tv/$tvId/season/$seasonNumber',
      queryParameters: {'api_key': ApiConstants.apiKey},
      fromJson: (json) => List<EpisodeModel>.from(
        (json['episodes'] as List).map((x) => EpisodeModel.fromJson(x)),
      ),
    );
  }

  Future<List<MovieModel>> search(String query) async {
    if (query.isEmpty) return [];
    return await handleDirectApiRequest<List<MovieModel>>(
      httpMethod: HttpMethods.get,
      endPoint: '/search/multi',
      queryParameters: {'api_key': ApiConstants.apiKey, 'query': query},
      fromJson: (json) {
        final results = (json['results'] as List)
            .where((x) => x['media_type'] == 'movie' || x['media_type'] == 'tv')
            .toList();
        return List<MovieModel>.from(
          results.map((x) => MovieModel.fromJson(x)),
        );
      },
    );
  }

  Future<List<MovieModel>> getActorCredits(int actorId) async {
    return await handleDirectApiRequest<List<MovieModel>>(
      httpMethod: HttpMethods.get,
      endPoint: '/person/$actorId/combined_credits',
      queryParameters: {'api_key': ApiConstants.apiKey},
      fromJson: (json) {
        final results = (json['cast'] as List)
            .where((x) => x['media_type'] == 'movie' || x['media_type'] == 'tv')
            .toList();
        return List<MovieModel>.from(
          results.map((x) => MovieModel.fromJson(x)),
        );
      },
    );
  }

  Future<ActorProfileModel> getActorProfile(int actorId) async {
    return await handleDirectApiRequest<ActorProfileModel>(
      httpMethod: HttpMethods.get,
      endPoint: '/person/$actorId',
      queryParameters: {'api_key': ApiConstants.apiKey},
      fromJson: (json) => ActorProfileModel.fromJson(json),
    );
  }

  Future<List<MovieModel>> getRecommendations(int id, String mediaType) async {
    final type = mediaType == 'tv' ? 'tv' : 'movie';
    return await handleDirectApiRequest<List<MovieModel>>(
      httpMethod: HttpMethods.get,
      endPoint: '/$type/$id/recommendations',
      queryParameters: {'api_key': ApiConstants.apiKey},
      fromJson: (json) => List<MovieModel>.from(
        (json['results'] as List).map((x) => MovieModel.fromJson(x)),
      ),
    );
  }

  Future<List<MovieModel>> getMoviesByCompany(int companyId, {int page = 1}) async {
    final movieResponse = await handleDirectApiRequest<List<MovieModel>>(
      httpMethod: HttpMethods.get,
      endPoint: '/discover/movie',
      queryParameters: {
        'api_key': ApiConstants.apiKey,
        'with_companies': companyId,
        'page': page,
      },
      fromJson: (json) => List<MovieModel>.from((json['results'] as List).map((x) {
        x['media_type'] = 'movie';
        return MovieModel.fromJson(x);
      })),
    );
    final tvResponse = await handleDirectApiRequest<List<MovieModel>>(
      httpMethod: HttpMethods.get,
      endPoint: '/discover/tv',
      queryParameters: {
        'api_key': ApiConstants.apiKey,
        'with_companies': companyId,
        'page': page,
      },
      fromJson: (json) => List<MovieModel>.from((json['results'] as List).map((x) {
        x['media_type'] = 'tv';
        return MovieModel.fromJson(x);
      })),
    );
    return [...movieResponse, ...tvResponse];
  }

  Future<CompanyModel> getCompanyDetails(int companyId) async {
    return await handleDirectApiRequest<CompanyModel>(
      httpMethod: HttpMethods.get,
      endPoint: '/company/$companyId',
      queryParameters: {'api_key': ApiConstants.apiKey},
      fromJson: (json) => CompanyModel.fromJson(json),
    );
  }
}
