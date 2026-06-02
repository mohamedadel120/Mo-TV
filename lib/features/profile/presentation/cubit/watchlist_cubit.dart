import 'package:mo_tv/core/base/base_cubit.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';

class WatchlistCubit extends BaseCubit<List<MovieModel>> {
  final LocalStorageService _storageService;

  WatchlistCubit(this._storageService);

  void loadWatchlist() {
    emitLoading();
    try {
      final list = _storageService.getWatchlist();
      emitSuccess(list);
    } catch (e) {
      emitError('Failed to load watchlist');
    }
  }

  Future<void> toggleWatchlist(MovieModel movie) async {
    try {
      final isFav = _storageService.isInWatchlist(movie.id);
      if (isFav) {
        await _storageService.removeFromWatchlist(movie.id);
      } else {
        await _storageService.addToWatchlist(movie);
      }
      loadWatchlist();
    } catch (e) {
      emitError('Failed to update watchlist');
    }
  }

  bool isFavorite(int id) {
    return _storageService.isInWatchlist(id);
  }
}
