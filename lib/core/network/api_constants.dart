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
  static String get apiKey => dotenv.get('TMDB_API_KEY');
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p/w500';
  static const String imageOriginalBaseUrl =
      'https://image.tmdb.org/t/p/original';

  static String imageUrl(String path) => '$imageBaseUrl$path';
  static String originalImageUrl(String path) => '$imageOriginalBaseUrl$path';

  /// [subtitleLanguage] is an ISO639 language code (e.g. 'ar') requesting a
  /// default subtitle track. Only vidsrc.xyz/vidsrc.to document support for
  /// this (`ds_lang`, confirmed on their vidsrc-embed.su/vidsrcme.su docs,
  /// presumed — not separately verified — to carry over to these mirror
  /// domains); vidlink.pro and embed.su have no equivalent, so it's ignored
  /// for those servers.
  static String videoUrl(int tmdbId, String mediaType, {
    int season = 1,
    int episode = 1,
    StreamingServer server = StreamingServer.vidLink,
    String? subtitleLanguage,
  }) {
    switch (server) {
      case StreamingServer.vidLink:
        if (mediaType == 'tv') {
          return 'https://vidlink.pro/tv/$tmdbId/$season/$episode?primaryColor=e50914';
        } else {
          return 'https://vidlink.pro/movie/$tmdbId?primaryColor=e50914';
        }
      case StreamingServer.vidSrcXyz:
        final base = mediaType == 'tv'
            ? 'https://vidsrc.xyz/embed/tv/$tmdbId/$season-$episode'
            : 'https://vidsrc.xyz/embed/movie/$tmdbId';
        return subtitleLanguage != null ? '$base?ds_lang=$subtitleLanguage' : base;
      case StreamingServer.vidSrcTo:
        final base = mediaType == 'tv'
            ? 'https://vidsrc.to/embed/tv/$tmdbId/$season/$episode'
            : 'https://vidsrc.to/embed/movie/$tmdbId';
        return subtitleLanguage != null ? '$base?ds_lang=$subtitleLanguage' : base;
      case StreamingServer.embedSu:
        if (mediaType == 'tv') {
          return 'https://embed.su/embed/tv/$tmdbId/$season/$episode';
        } else {
          return 'https://embed.su/embed/movie/$tmdbId';
        }
    }
  }
}
