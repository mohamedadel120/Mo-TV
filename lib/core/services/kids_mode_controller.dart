import 'package:flutter/foundation.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';

/// Whether Kids Mode is enabled — restricts Home and category browsing to
/// family-friendly (G/PG) titles when on. Text search isn't affected: TMDB's
/// search endpoint doesn't support certification filtering.
class KidsModeController extends ValueNotifier<bool> {
  final LocalStorageService _storage;

  KidsModeController(this._storage) : super(_storage.getKidsMode());

  Future<void> setEnabled(bool enabled) async {
    value = enabled;
    await _storage.setKidsMode(enabled);
  }
}
