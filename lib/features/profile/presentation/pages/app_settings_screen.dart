import 'package:flutter/material.dart';
import 'package:mo_tv/core/services/app_locale_controller.dart';
import 'package:mo_tv/core/services/favorite_genres_controller.dart';
import 'package:mo_tv/core/services/kids_mode_controller.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/features/movies/data/repositories/movie_repository.dart';
import 'package:mo_tv/l10n/app_localizations.dart';

class AppSettingsScreen extends StatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  late String _selectedLanguage;
  late String _subtitlePref;
  Map<int, String> _genreNames = {};
  bool _isLoadingGenres = true;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = sl<AppLocaleController>().value;
    _subtitlePref = sl<LocalStorageService>().getSubtitleLanguagePref();
    _loadGenres();
  }

  Future<void> _loadGenres() async {
    final result = await sl<BaseMovieRepository>().getGenres(
      'movie',
      language: sl<AppLocaleController>().tmdbLanguageCode,
    );
    result.fold(
      (_) => setState(() => _isLoadingGenres = false),
      (genres) => setState(() {
        _genreNames = genres;
        _isLoadingGenres = false;
      }),
    );
  }

  Future<void> _selectLanguage(String code) async {
    await sl<AppLocaleController>().setLanguage(code);
    setState(() {
      _selectedLanguage = code;
      _isLoadingGenres = true;
    });
    await _loadGenres();
  }

  Future<void> _selectSubtitlePref(String pref) async {
    await sl<LocalStorageService>().setSubtitleLanguagePref(pref);
    setState(() => _subtitlePref = pref);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          l10n.appSettings,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
            child: Text(
              l10n.contentLanguage,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              l10n.contentLanguageHint,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          RadioGroup<String>(
            groupValue: _selectedLanguage,
            onChanged: (value) => _selectLanguage(value!),
            child: const Column(
              children: [
                RadioListTile<String>(
                  value: 'en',
                  activeColor: Color(0xFFE50914),
                  title: Text('English', style: TextStyle(color: Colors.white)),
                ),
                RadioListTile<String>(
                  value: 'ar',
                  activeColor: Color(0xFFE50914),
                  title: Text('العربية (Arabic)', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white12, height: 32),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(
              l10n.favoriteGenres,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              l10n.favoriteGenresHint,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          if (_isLoadingGenres)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: CircularProgressIndicator(color: Color(0xFFE50914))),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: ValueListenableBuilder<List<int>>(
                valueListenable: sl<FavoriteGenresController>(),
                builder: (context, favoriteGenreIds, _) {
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _genreNames.entries.map((entry) {
                      final isSelected = favoriteGenreIds.contains(entry.key);
                      return FilterChip(
                        label: Text(entry.value),
                        selected: isSelected,
                        onSelected: (_) => sl<FavoriteGenresController>().toggle(entry.key),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey[300],
                        ),
                        backgroundColor: Colors.grey[900],
                        selectedColor: const Color(0xFFE50914),
                        checkmarkColor: Colors.white,
                        side: BorderSide(
                          color: isSelected ? const Color(0xFFE50914) : Colors.white24,
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ),
          const Divider(color: Colors.white12, height: 32),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text(
              l10n.subtitleLanguage,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              l10n.subtitleLanguageHint,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          RadioGroup<String>(
            groupValue: _subtitlePref,
            onChanged: (value) => _selectSubtitlePref(value!),
            child: Column(
              children: [
                RadioListTile<String>(
                  value: 'auto',
                  activeColor: const Color(0xFFE50914),
                  title: Text(l10n.subtitleAuto, style: const TextStyle(color: Colors.white)),
                ),
                RadioListTile<String>(
                  value: 'ar',
                  activeColor: const Color(0xFFE50914),
                  title: Text(l10n.subtitleArabic, style: const TextStyle(color: Colors.white)),
                ),
                RadioListTile<String>(
                  value: 'off',
                  activeColor: const Color(0xFFE50914),
                  title: Text(l10n.subtitleOff, style: const TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white12, height: 32),
          ValueListenableBuilder<bool>(
            valueListenable: sl<KidsModeController>(),
            builder: (context, kidsModeEnabled, _) {
              return SwitchListTile(
                value: kidsModeEnabled,
                onChanged: (enabled) => sl<KidsModeController>().setEnabled(enabled),
                activeThumbColor: const Color(0xFFE50914),
                title: Text(
                  l10n.kidsMode,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    l10n.kidsModeHint,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
