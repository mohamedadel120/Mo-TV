import 'package:equatable/equatable.dart';

class MovieModel extends Equatable {
  final int id;
  final String title;
  final String overview;
  final String backdropPath;
  final String posterPath;
  final String releaseDate;
  final double voteAverage;
  final String mediaType; // 'movie' or 'tv'
  final List<int> genreIds;
  final double popularity;
  final String originalLanguage;

  const MovieModel({
    required this.id,
    required this.title,
    required this.overview,
    required this.backdropPath,
    required this.posterPath,
    required this.releaseDate,
    required this.voteAverage,
    this.mediaType = 'movie',
    this.genreIds = const [],
    this.popularity = 0.0,
    this.originalLanguage = '',
  });

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    return MovieModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? json['name'] ?? '', // Handles both movies and TV shows
      overview: json['overview'] ?? '',
      backdropPath: json['backdrop_path'] ?? '',
      posterPath: json['poster_path'] ?? '',
      releaseDate: json['release_date'] ?? json['first_air_date'] ?? '',
      voteAverage: (json['vote_average'] ?? 0.0).toDouble(),
      mediaType: json['media_type'] ?? 'movie',
      genreIds: List<int>.from(json['genre_ids'] ?? []),
      popularity: (json['popularity'] ?? 0.0).toDouble(),
      originalLanguage: json['original_language'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'overview': overview,
      'backdrop_path': backdropPath,
      'poster_path': posterPath,
      'release_date': releaseDate,
      'vote_average': voteAverage,
      'media_type': mediaType,
      'genre_ids': genreIds,
      'popularity': popularity,
      'original_language': originalLanguage,
    };
  }

  @override
  List<Object?> get props => [
        id,
        title,
        overview,
        backdropPath,
        posterPath,
        releaseDate,
        voteAverage,
        mediaType,
        genreIds,
        popularity,
        originalLanguage,
      ];
}
