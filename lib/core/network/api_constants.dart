import 'package:flutter_dotenv/flutter_dotenv.dart';

enum StreamingServer {
  vidLink('VidLink', 'Fast server with auto-skip and layout customization'),
  vidSrcXyz('VidSrc XYZ', 'Very stable server with multi-subtitle options'),
  vidSrcTo('VidSrc TO', 'Modern player interface with fast speeds'),
  embedSu('SuperEmbed', 'Alternative fallback server with backup players');

  final String name;
  final String description;
  const StreamingServer(this.name, this.description);
}

class ApiConstants {
  static const String baseUrl = 'https://api.themoviedb.org/3';
  static String get apiKey => dotenv.get('TMDB_API_KEY', fallback: '3fd2be6f0c70a2a598f084ddfb75487c');
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p/w500';
  static const String imageOriginalBaseUrl =
      'https://image.tmdb.org/t/p/original';

  static String imageUrl(String path) => '$imageBaseUrl$path';
  static String originalImageUrl(String path) => '$imageOriginalBaseUrl$path';

  static String videoUrl(int tmdbId, String mediaType, {
    int season = 1,
    int episode = 1,
    StreamingServer server = StreamingServer.vidLink,
  }) {
    switch (server) {
      case StreamingServer.vidLink:
        if (mediaType == 'tv') {
          return 'https://vidlink.pro/tv/$tmdbId/$season/$episode?primaryColor=e50914';
        } else {
          return 'https://vidlink.pro/movie/$tmdbId?primaryColor=e50914';
        }
      case StreamingServer.vidSrcXyz:
        if (mediaType == 'tv') {
          return 'https://vidsrc.xyz/embed/tv/$tmdbId/$season-$episode';
        } else {
          return 'https://vidsrc.xyz/embed/movie/$tmdbId';
        }
      case StreamingServer.vidSrcTo:
        if (mediaType == 'tv') {
          return 'https://vidsrc.to/embed/tv/$tmdbId/$season/$episode';
        } else {
          return 'https://vidsrc.to/embed/movie/$tmdbId';
        }
      case StreamingServer.embedSu:
        if (mediaType == 'tv') {
          return 'https://embed.su/embed/tv/$tmdbId/$season/$episode';
        } else {
          return 'https://embed.su/embed/movie/$tmdbId';
        }
    }
  }
}
