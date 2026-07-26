import 'package:flutter/foundation.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';

/// Holds the user's explicitly chosen favorite genre ids, used to drive the
/// "For You" home rail. Falls back to inferring from watch history when
/// empty (see HomeCubit).
class FavoriteGenresController extends ValueNotifier<List<int>> {
  final LocalStorageService _storage;

  FavoriteGenresController(this._storage) : super(_storage.getFavoriteGenres());

  Future<void> toggle(int genreId) async {
    final updated = List<int>.from(value);
    if (updated.contains(genreId)) {
      updated.remove(genreId);
    } else {
      updated.add(genreId);
    }
    value = updated;
    await _storage.setFavoriteGenres(updated);
  }
}
