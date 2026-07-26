import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';

class LocalStorageService {
  static const String _watchlistKey = 'my_list_watchlist';
  static const String _watchHistoryKey = 'my_list_watch_history';
  static const String _searchHistoryKey = 'my_list_search_history';
  static const String _appLanguageKey = 'app_language';
  static const String _homeDataCacheKey = 'home_data_cache';
  static const String _onboardingSeenKey = 'onboarding_seen';
  static const String _favoriteGenresKey = 'favorite_genres';
  static const String _subtitleLanguageKey = 'subtitle_language_pref';
  static const String _kidsModeKey = 'kids_mode';

  final SharedPreferences _prefs;

  LocalStorageService(this._prefs);

  // --- Watchlist (My List) ---

  List<MovieModel> getWatchlist() {
    final listString = _prefs.getStringList(_watchlistKey) ?? [];
    return listString.map((item) {
      return MovieModel.fromJson(jsonDecode(item) as Map<String, dynamic>);
    }).toList();
  }

  Future<void> addToWatchlist(MovieModel movie) async {
    final watchlist = getWatchlist();
    if (!watchlist.any((item) => item.id == movie.id)) {
      watchlist.insert(0, movie); // Add to the top of the list
      final listString = watchlist.map((item) => jsonEncode(item.toJson())).toList();
      await _prefs.setStringList(_watchlistKey, listString);
    }
  }

  Future<void> removeFromWatchlist(int movieId) async {
    final watchlist = getWatchlist();
    watchlist.removeWhere((item) => item.id == movieId);
    final listString = watchlist.map((item) => jsonEncode(item.toJson())).toList();
    await _prefs.setStringList(_watchlistKey, listString);
  }

  bool isInWatchlist(int movieId) {
    final watchlist = getWatchlist();
    return watchlist.any((item) => item.id == movieId);
  }

  // --- Watch History (Continue Watching) ---

  List<MovieModel> getWatchHistory() {
    final listString = _prefs.getStringList(_watchHistoryKey) ?? [];
    return listString.map((item) {
      return MovieModel.fromJson(jsonDecode(item) as Map<String, dynamic>);
    }).toList();
  }

  Future<void> addToWatchHistory(MovieModel movie) async {
    final history = getWatchHistory();
    // Remove if already exists so we can move it to the top/recent
    history.removeWhere((item) => item.id == movie.id);
    history.insert(0, movie);
    
    // Limit history size to 15 items for performance
    if (history.length > 15) {
      history.removeLast();
    }
    
    final listString = history.map((item) => jsonEncode(item.toJson())).toList();
    await _prefs.setStringList(_watchHistoryKey, listString);
  }

  Future<void> removeFromWatchHistory(int movieId) async {
    final history = getWatchHistory();
    history.removeWhere((item) => item.id == movieId);
    final listString = history.map((item) => jsonEncode(item.toJson())).toList();
    await _prefs.setStringList(_watchHistoryKey, listString);
  }

  Future<void> clearWatchHistory() async {
    await _prefs.remove(_watchHistoryKey);
  }

  // --- Episode Watching Progress ---

  static String _episodeProgressKey(int tvId, int seasonNumber, int episodeNumber) {
    return 'episode_progress_${tvId}_${seasonNumber}_$episodeNumber';
  }

  double getEpisodeProgress(int tvId, int seasonNumber, int episodeNumber) {
    return _prefs.getDouble(_episodeProgressKey(tvId, seasonNumber, episodeNumber)) ?? 0.0;
  }

  Future<void> saveEpisodeProgress(int tvId, int seasonNumber, int episodeNumber, double progress) async {
    await _prefs.setDouble(_episodeProgressKey(tvId, seasonNumber, episodeNumber), progress);
  }

  // --- Movie and TV Show Last Position Progress ---

  double getMovieProgress(int movieId) {
    return _prefs.getDouble('movie_progress_$movieId') ?? 0.0;
  }

  Future<void> saveMovieProgress(int movieId, double progress) async {
    await _prefs.setDouble('movie_progress_$movieId', progress);
  }

  Map<String, int> getLastTvWatchedEpisode(int tvId) {
    final season = _prefs.getInt('tv_last_season_$tvId') ?? 1;
    final episode = _prefs.getInt('tv_last_episode_$tvId') ?? 1;
    return {'season': season, 'episode': episode};
  }

  Future<void> saveLastTvWatchedEpisode(int tvId, int season, int episode) async {
    await _prefs.setInt('tv_last_season_$tvId', season);
    await _prefs.setInt('tv_last_episode_$tvId', episode);
  }


  // --- Search History ---

  List<String> getRecentSearches() {
    return _prefs.getStringList(_searchHistoryKey) ?? [];
  }

  Future<void> addRecentSearch(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return;
    
    final list = getRecentSearches();
    list.removeWhere((item) => item.toLowerCase() == cleanQuery.toLowerCase());
    list.insert(0, cleanQuery);

    if (list.length > 10) {
      list.removeLast();
    }
    await _prefs.setStringList(_searchHistoryKey, list);
  }

  Future<void> removeRecentSearch(String query) async {
    final list = getRecentSearches();
    list.removeWhere((item) => item.toLowerCase() == query.toLowerCase());
    await _prefs.setStringList(_searchHistoryKey, list);
  }

  Future<void> clearRecentSearches() async {
    await _prefs.remove(_searchHistoryKey);
  }

  // --- App Language ---

  String getAppLanguage() {
    return _prefs.getString(_appLanguageKey) ?? 'en';
  }

  Future<void> setAppLanguage(String code) async {
    await _prefs.setString(_appLanguageKey, code);
  }

  // --- Home data cache (stale-while-revalidate) ---

  String? getCachedHomeDataJson() {
    return _prefs.getString(_homeDataCacheKey);
  }

  Future<void> setCachedHomeDataJson(String json) async {
    await _prefs.setString(_homeDataCacheKey, json);
  }

  // --- Onboarding ---

  bool hasSeenOnboarding() {
    return _prefs.getBool(_onboardingSeenKey) ?? false;
  }

  Future<void> setOnboardingSeen() async {
    await _prefs.setBool(_onboardingSeenKey, true);
  }

  // --- Favorite Genres (drives "For You") ---

  List<int> getFavoriteGenres() {
    final stored = _prefs.getStringList(_favoriteGenresKey) ?? [];
    return stored.map(int.parse).toList();
  }

  Future<void> setFavoriteGenres(List<int> genreIds) async {
    await _prefs.setStringList(_favoriteGenresKey, genreIds.map((id) => id.toString()).toList());
  }

  // --- Subtitle Language (video player) ---

  /// 'auto' (default) matches the app's content language, 'off' requests no
  /// subtitles, or an explicit ISO639 code (e.g. 'ar') to always force it.
  String getSubtitleLanguagePref() {
    return _prefs.getString(_subtitleLanguageKey) ?? 'auto';
  }

  Future<void> setSubtitleLanguagePref(String pref) async {
    await _prefs.setString(_subtitleLanguageKey, pref);
  }

  // --- Kids Mode ---

  bool getKidsMode() {
    return _prefs.getBool(_kidsModeKey) ?? false;
  }

  Future<void> setKidsMode(bool enabled) async {
    await _prefs.setBool(_kidsModeKey, enabled);
  }
}
