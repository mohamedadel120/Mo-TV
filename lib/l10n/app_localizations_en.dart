// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navProfile => 'Profile';

  @override
  String get doubleTapExit => 'Double tap back to exit the app';

  @override
  String get appName => 'Mo TV';

  @override
  String get retry => 'Retry';

  @override
  String get continueWatching => 'Continue Watching';

  @override
  String get railTrendingNow => 'Trending Now';

  @override
  String get railPopular => 'Popular';

  @override
  String get railTopRated => 'Top Rated';

  @override
  String get railArabicMovies => 'Arabic Movies';

  @override
  String get railArabicSeries => 'Arabic Series';

  @override
  String get railAnimationMovies => 'Animation Movies';

  @override
  String get railAnimationSeries => 'Animation Series';

  @override
  String get railDubbedAnimation => 'Dubbed Animation';

  @override
  String get dubbedBadge => 'Dubbed';

  @override
  String get viewAll => 'View All';

  @override
  String get play => 'Play';

  @override
  String playEpisode(int season, int episode) {
    return 'Play S$season:E$episode';
  }

  @override
  String get overview => 'Overview';

  @override
  String get castAndCrew => 'Cast & Crew';

  @override
  String get episodes => 'Episodes';

  @override
  String get moreLikeThis => 'More Like This';

  @override
  String get myList => 'My List';

  @override
  String get rate => 'Rate';

  @override
  String get share => 'Share';

  @override
  String get removedFromMyList => 'Removed from My List';

  @override
  String get addedToMyList => 'Added to My List';

  @override
  String get thanksForRating => 'Thank you for rating!';

  @override
  String get linkCopied => 'Link copied to clipboard!';

  @override
  String get noEpisodesForSeason => 'No episodes found for this season.';

  @override
  String get noOverviewAvailable => 'No overview available.';

  @override
  String get role => 'Role';

  @override
  String get born => 'Born';

  @override
  String get placeOfBirth => 'Place of Birth';

  @override
  String get died => 'Died';

  @override
  String get biography => 'Biography';

  @override
  String get showLess => 'Show Less';

  @override
  String get readMore => 'Read More';

  @override
  String get tabMovies => 'Movies';

  @override
  String get tabTvSeries => 'TV Series';

  @override
  String get noContentForCategory => 'No content found for this category.';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search for a movie, TV show...';

  @override
  String get noResultsFound => 'No results found.';

  @override
  String get findNextFavorite => 'Find your next favorite movie or show';

  @override
  String get searchForMoviesOrShows => 'Search for movies or TV shows';

  @override
  String get recentSearches => 'Recent Searches';

  @override
  String get clearAll => 'Clear All';

  @override
  String get yourListIsEmpty => 'Your list is empty';

  @override
  String get addMoviesToFindLater =>
      'Add movies and TV shows to easily find them later.';

  @override
  String get watchHistory => 'Watch History';

  @override
  String get clearHistory => 'Clear History';

  @override
  String get clearHistoryConfirm =>
      'Are you sure you want to clear your watch history?';

  @override
  String get cancel => 'Cancel';

  @override
  String get clear => 'Clear';

  @override
  String get watchHistoryCleared => 'Watch history cleared';

  @override
  String get noWatchHistory => 'No watch history';

  @override
  String get watchHistoryEmptyHint =>
      'Movies and TV shows you watch will appear here.';

  @override
  String get myProfile => 'My Profile';

  @override
  String get userProfile => 'User Profile';

  @override
  String get appSettings => 'App Settings';

  @override
  String get contentLanguage => 'CONTENT LANGUAGE';

  @override
  String get contentLanguageHint =>
      'Mirrors the app layout to right-to-left and requests Arabic titles/descriptions from TMDB where available.';

  @override
  String get productionStudios => 'Production Studios';

  @override
  String get noMoviesForPlatform => 'No movies found for this platform.';

  @override
  String get youAreOffline => 'You are offline';

  @override
  String get connectToInternetToWatch =>
      'Please connect to the internet to watch this title.';

  @override
  String get goBack => 'Go Back';

  @override
  String get selectStreamingServer => 'Select Streaming Server';

  @override
  String get switchServer => 'Switch Server';

  @override
  String seasonEpisodeLabel(int season, int episode) {
    return 'Season $season, Episode $episode';
  }
}
