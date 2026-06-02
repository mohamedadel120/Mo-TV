import 'package:mo_tv/features/movies/data/models/movie_model.dart';

class SeasonModel {
  final int id;
  final String name;
  final int seasonNumber;
  final int episodeCount;
  final String posterPath;

  SeasonModel({
    required this.id,
    required this.name,
    required this.seasonNumber,
    required this.episodeCount,
    required this.posterPath,
  });

  factory SeasonModel.fromJson(Map<String, dynamic> json) {
    return SeasonModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      seasonNumber: json['season_number'] ?? 1,
      episodeCount: json['episode_count'] ?? 0,
      posterPath: json['poster_path'] ?? '',
    );
  }
}

class EpisodeModel {
  final int id;
  final String name;
  final int episodeNumber;
  final String overview;
  final String stillPath;
  final String airDate;

  EpisodeModel({
    required this.id,
    required this.name,
    required this.episodeNumber,
    required this.overview,
    required this.stillPath,
    required this.airDate,
  });

  factory EpisodeModel.fromJson(Map<String, dynamic> json) {
    return EpisodeModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      episodeNumber: json['episode_number'] ?? 1,
      overview: json['overview'] ?? '',
      stillPath: json['still_path'] ?? '',
      airDate: json['air_date'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'episode_number': episodeNumber,
      'overview': overview,
      'still_path': stillPath,
      'air_date': airDate,
    };
  }
}

class DownloadedEpisode {
  final MovieModel tvShow;
  final int seasonNumber;
  final EpisodeModel episode;

  DownloadedEpisode({
    required this.tvShow,
    required this.seasonNumber,
    required this.episode,
  });

  Map<String, dynamic> toJson() {
    return {
      'tvShow': tvShow.toJson(),
      'seasonNumber': seasonNumber,
      'episode': episode.toJson(),
    };
  }

  factory DownloadedEpisode.fromJson(Map<String, dynamic> json) {
    return DownloadedEpisode(
      tvShow: MovieModel.fromJson(json['tvShow'] as Map<String, dynamic>),
      seasonNumber: json['seasonNumber'] as int,
      episode: EpisodeModel.fromJson(json['episode'] as Map<String, dynamic>),
    );
  }
}
