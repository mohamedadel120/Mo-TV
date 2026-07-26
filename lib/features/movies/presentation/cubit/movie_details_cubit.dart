import 'package:mo_tv/core/base/base_cubit.dart';
import 'package:mo_tv/core/base/base_state.dart';
import 'package:mo_tv/core/services/app_locale_controller.dart';
import 'package:mo_tv/features/movies/data/models/cast_model.dart';
import 'package:mo_tv/features/movies/data/models/tv_show_details_model.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/movies/data/repositories/movie_repository.dart';

class MovieDetailsStateData {
  final List<CastModel> cast;
  final List<SeasonModel> seasons;
  final List<EpisodeModel> episodes;
  final List<MovieModel> recommendations;
  final int selectedSeasonNumber;
  final String? tvStatus;
  final Map<int, String> genreNames;
  final String? trailerKey;
  final bool isLoadingCast;
  final bool isLoadingSeasons;
  final bool isLoadingEpisodes;
  final bool isLoadingRecommendations;

  const MovieDetailsStateData({
    this.cast = const [],
    this.seasons = const [],
    this.episodes = const [],
    this.recommendations = const [],
    this.selectedSeasonNumber = 1,
    this.tvStatus,
    this.genreNames = const {},
    this.trailerKey,
    this.isLoadingCast = false,
    this.isLoadingSeasons = false,
    this.isLoadingEpisodes = false,
    this.isLoadingRecommendations = false,
  });

  MovieDetailsStateData copyWith({
    List<CastModel>? cast,
    List<SeasonModel>? seasons,
    List<EpisodeModel>? episodes,
    List<MovieModel>? recommendations,
    int? selectedSeasonNumber,
    String? tvStatus,
    Map<int, String>? genreNames,
    String? trailerKey,
    bool? isLoadingCast,
    bool? isLoadingSeasons,
    bool? isLoadingEpisodes,
    bool? isLoadingRecommendations,
  }) {
    return MovieDetailsStateData(
      cast: cast ?? this.cast,
      seasons: seasons ?? this.seasons,
      episodes: episodes ?? this.episodes,
      recommendations: recommendations ?? this.recommendations,
      selectedSeasonNumber: selectedSeasonNumber ?? this.selectedSeasonNumber,
      tvStatus: tvStatus ?? this.tvStatus,
      genreNames: genreNames ?? this.genreNames,
      trailerKey: trailerKey ?? this.trailerKey,
      isLoadingCast: isLoadingCast ?? this.isLoadingCast,
      isLoadingSeasons: isLoadingSeasons ?? this.isLoadingSeasons,
      isLoadingEpisodes: isLoadingEpisodes ?? this.isLoadingEpisodes,
      isLoadingRecommendations:
          isLoadingRecommendations ?? this.isLoadingRecommendations,
    );
  }
}

class MovieDetailsCubit extends BaseCubit<MovieDetailsStateData> {
  final BaseMovieRepository movieRepository;
  final AppLocaleController localeController;

  MovieDetailsCubit(this.movieRepository, this.localeController);

  Future<void> loadDetails(int id, String mediaType) async {
    final initialData = MovieDetailsStateData(
      isLoadingCast: true,
      isLoadingSeasons: mediaType == 'tv',
      isLoadingRecommendations: true,
    );
    emitSuccess(initialData);

    try {
      var currentData = initialData;
      final language = localeController.tmdbLanguageCode;

      final castRes = await movieRepository.getCast(id, mediaType);
      castRes.fold(
        (f) => currentData = currentData.copyWith(isLoadingCast: false),
        (cast) =>
            currentData = currentData.copyWith(cast: cast, isLoadingCast: false),
      );
      emitSuccess(currentData);

      final genresRes = await movieRepository.getGenres(mediaType, language: language);
      genresRes.fold((_) {}, (genres) {
        currentData = currentData.copyWith(genreNames: genres);
      });
      emitSuccess(currentData);

      final trailerRes = await movieRepository.getTrailerKey(id, mediaType);
      trailerRes.fold((_) {}, (key) {
        if (key != null) {
          currentData = currentData.copyWith(trailerKey: key);
        }
      });
      emitSuccess(currentData);

      final recsRes = await movieRepository.getRecommendations(id, mediaType);
      recsRes.fold(
        (f) => currentData = currentData.copyWith(isLoadingRecommendations: false),
        (recs) {
          final recommendationsWithMediaType = recs.map((m) {
            if (m.mediaType != 'tv' && m.mediaType != 'movie') {
              return MovieModel(
                id: m.id,
                title: m.title,
                overview: m.overview,
                backdropPath: m.backdropPath,
                posterPath: m.posterPath,
                releaseDate: m.releaseDate,
                voteAverage: m.voteAverage,
                mediaType: mediaType,
              );
            }
            return m;
          }).toList();
          currentData = currentData.copyWith(
            recommendations: recommendationsWithMediaType,
            isLoadingRecommendations: false,
          );
        },
      );
      emitSuccess(currentData);

      if (mediaType == 'tv') {
        final statusRes = await movieRepository.getTvStatus(id);
        statusRes.fold((_) {}, (status) {
          currentData = currentData.copyWith(tvStatus: status);
        });
        emitSuccess(currentData);

        final seasonsRes = await movieRepository.getTvSeasons(id);
        await seasonsRes.fold(
          (f) async {
            currentData = currentData.copyWith(isLoadingSeasons: false);
            emitSuccess(currentData);
          },
          (seasons) async {
            final validSeasons =
                seasons.where((s) => s.seasonNumber > 0).toList();
            if (validSeasons.isEmpty && seasons.isNotEmpty) {
              validSeasons.addAll(seasons);
            }

            // Default to the latest season — the dropdown still lets the
            // user switch back to earlier ones.
            final initialSeason = validSeasons.isNotEmpty
                ? validSeasons
                    .map((s) => s.seasonNumber)
                    .reduce((a, b) => a > b ? a : b)
                : 1;
            currentData = currentData.copyWith(
              seasons: validSeasons,
              selectedSeasonNumber: initialSeason,
              isLoadingSeasons: false,
            );
            emitSuccess(currentData);

            await loadSeasonEpisodes(id, initialSeason);
          },
        );
      }
    } catch (e) {
      emitError('Failed to load details: $e');
    }
  }

  Future<void> loadSeasonEpisodes(int tvId, int seasonNumber) async {
    final currentState = state;
    if (currentState is! SuccessState<MovieDetailsStateData>) return;

    var currentData = currentState.data.copyWith(
      isLoadingEpisodes: true,
      selectedSeasonNumber: seasonNumber,
    );
    emitSuccess(currentData);

    final episodesRes =
        await movieRepository.getSeasonEpisodes(tvId, seasonNumber);
    episodesRes.fold(
      (f) {
        emitSuccess(currentData.copyWith(isLoadingEpisodes: false));
      },
      (episodes) {
        emitSuccess(currentData.copyWith(
          episodes: episodes,
          isLoadingEpisodes: false,
        ));
      },
    );
  }
}
