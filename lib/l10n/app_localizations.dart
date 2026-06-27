import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @doubleTapExit.
  ///
  /// In en, this message translates to:
  /// **'Double tap back to exit the app'**
  String get doubleTapExit;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Mo TV'**
  String get appName;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @continueWatching.
  ///
  /// In en, this message translates to:
  /// **'Continue Watching'**
  String get continueWatching;

  /// No description provided for @railTrendingNow.
  ///
  /// In en, this message translates to:
  /// **'Trending Now'**
  String get railTrendingNow;

  /// No description provided for @railPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get railPopular;

  /// No description provided for @railTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top Rated'**
  String get railTopRated;

  /// No description provided for @railArabicMovies.
  ///
  /// In en, this message translates to:
  /// **'Arabic Movies'**
  String get railArabicMovies;

  /// No description provided for @railArabicSeries.
  ///
  /// In en, this message translates to:
  /// **'Arabic Series'**
  String get railArabicSeries;

  /// No description provided for @railAnimationMovies.
  ///
  /// In en, this message translates to:
  /// **'Animation Movies'**
  String get railAnimationMovies;

  /// No description provided for @railAnimationSeries.
  ///
  /// In en, this message translates to:
  /// **'Animation Series'**
  String get railAnimationSeries;

  /// No description provided for @railDubbedAnimation.
  ///
  /// In en, this message translates to:
  /// **'Dubbed Animation'**
  String get railDubbedAnimation;

  /// No description provided for @dubbedBadge.
  ///
  /// In en, this message translates to:
  /// **'Dubbed'**
  String get dubbedBadge;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @playEpisode.
  ///
  /// In en, this message translates to:
  /// **'Play S{season}:E{episode}'**
  String playEpisode(int season, int episode);

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @castAndCrew.
  ///
  /// In en, this message translates to:
  /// **'Cast & Crew'**
  String get castAndCrew;

  /// No description provided for @episodes.
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get episodes;

  /// No description provided for @moreLikeThis.
  ///
  /// In en, this message translates to:
  /// **'More Like This'**
  String get moreLikeThis;

  /// No description provided for @myList.
  ///
  /// In en, this message translates to:
  /// **'My List'**
  String get myList;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rate;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @removedFromMyList.
  ///
  /// In en, this message translates to:
  /// **'Removed from My List'**
  String get removedFromMyList;

  /// No description provided for @addedToMyList.
  ///
  /// In en, this message translates to:
  /// **'Added to My List'**
  String get addedToMyList;

  /// No description provided for @thanksForRating.
  ///
  /// In en, this message translates to:
  /// **'Thank you for rating!'**
  String get thanksForRating;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied to clipboard!'**
  String get linkCopied;

  /// No description provided for @noEpisodesForSeason.
  ///
  /// In en, this message translates to:
  /// **'No episodes found for this season.'**
  String get noEpisodesForSeason;

  /// No description provided for @noOverviewAvailable.
  ///
  /// In en, this message translates to:
  /// **'No overview available.'**
  String get noOverviewAvailable;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @born.
  ///
  /// In en, this message translates to:
  /// **'Born'**
  String get born;

  /// No description provided for @placeOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Place of Birth'**
  String get placeOfBirth;

  /// No description provided for @died.
  ///
  /// In en, this message translates to:
  /// **'Died'**
  String get died;

  /// No description provided for @biography.
  ///
  /// In en, this message translates to:
  /// **'Biography'**
  String get biography;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show Less'**
  String get showLess;

  /// No description provided for @readMore.
  ///
  /// In en, this message translates to:
  /// **'Read More'**
  String get readMore;

  /// No description provided for @tabMovies.
  ///
  /// In en, this message translates to:
  /// **'Movies'**
  String get tabMovies;

  /// No description provided for @tabTvSeries.
  ///
  /// In en, this message translates to:
  /// **'TV Series'**
  String get tabTvSeries;

  /// No description provided for @noContentForCategory.
  ///
  /// In en, this message translates to:
  /// **'No content found for this category.'**
  String get noContentForCategory;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for a movie, TV show...'**
  String get searchHint;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found.'**
  String get noResultsFound;

  /// No description provided for @findNextFavorite.
  ///
  /// In en, this message translates to:
  /// **'Find your next favorite movie or show'**
  String get findNextFavorite;

  /// No description provided for @searchForMoviesOrShows.
  ///
  /// In en, this message translates to:
  /// **'Search for movies or TV shows'**
  String get searchForMoviesOrShows;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent Searches'**
  String get recentSearches;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// No description provided for @yourListIsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your list is empty'**
  String get yourListIsEmpty;

  /// No description provided for @addMoviesToFindLater.
  ///
  /// In en, this message translates to:
  /// **'Add movies and TV shows to easily find them later.'**
  String get addMoviesToFindLater;

  /// No description provided for @watchHistory.
  ///
  /// In en, this message translates to:
  /// **'Watch History'**
  String get watchHistory;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear History'**
  String get clearHistory;

  /// No description provided for @clearHistoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear your watch history?'**
  String get clearHistoryConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @watchHistoryCleared.
  ///
  /// In en, this message translates to:
  /// **'Watch history cleared'**
  String get watchHistoryCleared;

  /// No description provided for @noWatchHistory.
  ///
  /// In en, this message translates to:
  /// **'No watch history'**
  String get noWatchHistory;

  /// No description provided for @watchHistoryEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Movies and TV shows you watch will appear here.'**
  String get watchHistoryEmptyHint;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @userProfile.
  ///
  /// In en, this message translates to:
  /// **'User Profile'**
  String get userProfile;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettings;

  /// No description provided for @contentLanguage.
  ///
  /// In en, this message translates to:
  /// **'CONTENT LANGUAGE'**
  String get contentLanguage;

  /// No description provided for @contentLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Mirrors the app layout to right-to-left and requests Arabic titles/descriptions from TMDB where available.'**
  String get contentLanguageHint;

  /// No description provided for @productionStudios.
  ///
  /// In en, this message translates to:
  /// **'Production Studios'**
  String get productionStudios;

  /// No description provided for @noMoviesForPlatform.
  ///
  /// In en, this message translates to:
  /// **'No movies found for this platform.'**
  String get noMoviesForPlatform;

  /// No description provided for @youAreOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get youAreOffline;

  /// No description provided for @connectToInternetToWatch.
  ///
  /// In en, this message translates to:
  /// **'Please connect to the internet to watch this title.'**
  String get connectToInternetToWatch;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get goBack;

  /// No description provided for @selectStreamingServer.
  ///
  /// In en, this message translates to:
  /// **'Select Streaming Server'**
  String get selectStreamingServer;

  /// No description provided for @switchServer.
  ///
  /// In en, this message translates to:
  /// **'Switch Server'**
  String get switchServer;

  /// No description provided for @seasonEpisodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Season {season}, Episode {episode}'**
  String seasonEpisodeLabel(int season, int episode);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
