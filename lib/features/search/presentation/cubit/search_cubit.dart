import 'package:mo_tv/core/base/base_cubit.dart';
import 'package:mo_tv/core/base/base_state.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/movies/data/repositories/movie_repository.dart';

class SearchCubit extends BaseCubit<List<MovieModel>> {
  final BaseMovieRepository movieRepository;

  List<MovieModel> _allResults = [];
  String _currentType = 'All';
  int? _currentGenreId;
  String _sortBy = 'Popularity';
  String _selectedYear = 'All';
  double _minRating = 0.0;
  String _selectedLanguage = 'All';
  String _lastQuery = '';

  SearchCubit(this.movieRepository);

  String get currentType => _currentType;
  int? get currentGenreId => _currentGenreId;
  String get sortBy => _sortBy;
  String get selectedYear => _selectedYear;
  double get minRating => _minRating;
  String get selectedLanguage => _selectedLanguage;

  Future<void> search(String query) async {
    _lastQuery = query;
    if (query.trim().isEmpty) {
      _allResults = [];
      emitInitial();
      return;
    }

    emitLoading();
    final result = await movieRepository.search(query);
    result.fold(
      (failure) => emitError('Failed to load search results: ${failure.message}'),
      (movies) {
        _allResults = movies;
        _applyFilters();
      },
    );
  }

  void setTypeFilter(String type) {
    _currentType = type;
    _applyFilters();
  }

  void setGenreFilter(int? genreId) {
    _currentGenreId = genreId;
    _applyFilters();
  }

  void setSortBy(String sortBy) {
    _sortBy = sortBy;
    _applyFilters();
  }

  void setYearFilter(String year) {
    _selectedYear = year;
    _applyFilters();
  }

  void setMinRatingFilter(double rating) {
    _minRating = rating;
    _applyFilters();
  }

  void setLanguageFilter(String langCode) {
    _selectedLanguage = langCode;
    _applyFilters();
  }

  void _applyFilters() {
    if (_allResults.isEmpty && _lastQuery.trim().isEmpty) {
      emitInitial();
      return;
    }

    List<MovieModel> filtered = List.from(_allResults);

    // 1. Filter by type
    if (_currentType == 'Movies') {
      filtered = filtered.where((item) => item.mediaType == 'movie').toList();
    } else if (_currentType == 'TV Shows') {
      filtered = filtered.where((item) => item.mediaType == 'tv').toList();
    }

    // 2. Filter by genre
    if (_currentGenreId != null) {
      filtered = filtered.where((item) => item.genreIds.contains(_currentGenreId)).toList();
    }

    // 3. Filter by release year
    if (_selectedYear != 'All') {
      filtered = filtered.where((item) {
        final dateStr = item.releaseDate;
        if (dateStr.isEmpty) return false;
        try {
          final year = int.parse(dateStr.split('-')[0]);
          if (_selectedYear == '2020s') {
            return year >= 2020 && year <= 2029;
          } else if (_selectedYear == '2010s') {
            return year >= 2010 && year <= 2019;
          } else if (_selectedYear == '2000s') {
            return year >= 2000 && year <= 2009;
          } else if (_selectedYear == 'Older') {
            return year < 2000;
          } else {
            return year == int.parse(_selectedYear);
          }
        } catch (_) {
          return false;
        }
      }).toList();
    }

    // 4. Filter by rating
    if (_minRating > 0.0) {
      filtered = filtered.where((item) => item.voteAverage >= _minRating).toList();
    }

    // 5. Filter by language
    if (_selectedLanguage != 'All') {
      filtered = filtered.where((item) => item.originalLanguage.toLowerCase() == _selectedLanguage.toLowerCase()).toList();
    }

    // 6. Sort
    if (_sortBy == 'Rating') {
      filtered.sort((a, b) => b.voteAverage.compareTo(a.voteAverage));
    } else if (_sortBy == 'Release Date') {
      filtered.sort((a, b) {
        if (a.releaseDate.isEmpty) return 1;
        if (b.releaseDate.isEmpty) return -1;
        return b.releaseDate.compareTo(a.releaseDate);
      });
    } else {
      // Default: Popularity
      filtered.sort((a, b) => b.popularity.compareTo(a.popularity));
    }

    emitSuccess(filtered);
  }

  void emitInitial() {
    emit(BaseInitial());
  }

  void clearSearch() {
    _allResults = [];
    _currentType = 'All';
    _currentGenreId = null;
    _sortBy = 'Popularity';
    _selectedYear = 'All';
    _minRating = 0.0;
    _selectedLanguage = 'All';
    _lastQuery = '';
    emitInitial();
  }
}
