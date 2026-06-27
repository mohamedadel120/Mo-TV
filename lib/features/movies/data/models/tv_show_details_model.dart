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
