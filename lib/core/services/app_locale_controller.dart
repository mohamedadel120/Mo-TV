import 'package:flutter/foundation.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';

/// Holds the app's current content-language preference ('en' or 'ar').
/// Drives RTL layout direction and the `language` param sent to TMDB.
class AppLocaleController extends ValueNotifier<String> {
  final LocalStorageService _storage;

  AppLocaleController(this._storage) : super(_storage.getAppLanguage());

  String get tmdbLanguageCode => value == 'ar' ? 'ar-SA' : 'en-US';

  bool get isRtl => value == 'ar';

  Future<void> setLanguage(String code) async {
    if (value == code) return;
    value = code;
    await _storage.setAppLanguage(code);
  }
}
