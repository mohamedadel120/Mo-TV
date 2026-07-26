import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mo_tv/core/base/base_state.dart';
import 'package:mo_tv/core/network/api_constants.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';
import 'package:mo_tv/core/presentation/widgets/shimmer_loading.dart';
import 'package:mo_tv/features/movies/presentation/pages/movie_details_screen.dart';
import 'package:mo_tv/features/search/presentation/cubit/search_cubit.dart';
import 'package:mo_tv/l10n/app_localizations.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {});
    });
  }

  void _onSearchChanged(String query, BuildContext context) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      context.read<SearchCubit>().search(query);
      if (query.trim().isNotEmpty) {
        sl<LocalStorageService>().addRecentSearch(query.trim());
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SearchCubit>(),
      child: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              backgroundColor: Colors.black,
              title: Text(
                l10n.searchTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              elevation: 0,
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (query) => _onSearchChanged(query, context),
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[900],
                      hintText: l10n.searchHint,
                      hintStyle: const TextStyle(color: Colors.grey),
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                                context.read<SearchCubit>().clearSearch();
                                setState(() {});
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                _buildFilters(context, context.read<SearchCubit>()),
                Expanded(
                  child: BlocBuilder<SearchCubit, BaseState>(
                    builder: (context, state) {
                      if (state is BaseInitial ||
                          _searchController.text.trim().isEmpty) {
                        return _buildRecentSearchesSection(context);
                      }
                      if (state is LoadingState) {
                        return const GridShimmerLoading();
                      } else if (state is SuccessState) {
                        final results = state.data;
                        if (results.isEmpty) {
                          return Center(
                            child: Text(
                              l10n.noResultsFound,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                          );
                        }
                        return GridView.builder(
                          padding: const EdgeInsets.all(16.0),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                childAspectRatio: 2 / 3,
                                mainAxisSpacing: 10,
                                crossAxisSpacing: 10,
                              ),
                          itemCount: results.length,
                          itemBuilder: (context, index) {
                            final movie = results[index];
                            return Semantics(
                              label: movie.title,
                              button: true,
                              image: true,
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          MovieDetailsScreen(movie: movie),
                                    ),
                                  );
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: Container(
                                    color: Colors.grey[900],
                                    child: movie.posterPath.isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl: ApiConstants.imageUrl(
                                              movie.posterPath,
                                            ),
                                            memCacheWidth: 300,
                                            fit: BoxFit.cover,
                                            errorWidget:
                                                (context, url, error) =>
                                                    const Icon(Icons.error),
                                          )
                                        : Center(
                                            child: Text(
                                              movie.title,
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 12,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      } else if (state is ErrorState) {
                        return Center(
                          child: Text(
                            state.message,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 16,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        );
                      }

                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.movie_creation_outlined,
                              size: 80,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              l10n.findNextFavorite,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilters(BuildContext context, SearchCubit cubit) {
    final typeFilters = ['All', 'Movies', 'TV Shows'];
    final genreFilters = [
      {'name': 'All Genres', 'id': null},
      {'name': 'Action', 'id': 28},
      {'name': 'Comedy', 'id': 35},
      {'name': 'Drama', 'id': 18},
      {'name': 'Sci-Fi', 'id': 878},
      {'name': 'Horror', 'id': 27},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Type filters
        SizedBox(
          height: 38,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            itemCount: typeFilters.length,
            itemBuilder: (context, index) {
              final type = typeFilters[index];
              final isSelected = cubit.currentType == type;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(
                    type,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (_) {
                    cubit.setTypeFilter(type);
                    setState(() {});
                  },
                  selectedColor: const Color(0xFFE50914),
                  backgroundColor: Colors.grey[950],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: isSelected
                          ? const Color(0xFFE50914)
                          : Colors.white10,
                      width: 1.0,
                    ),
                  ),
                  showCheckmark: false,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        // Genre filters
        SizedBox(
          height: 38,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            itemCount: genreFilters.length,
            itemBuilder: (context, index) {
              final genre = genreFilters[index];
              final isSelected = cubit.currentGenreId == genre['id'];
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(
                    genre['name'] as String,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (_) {
                    cubit.setGenreFilter(genre['id'] as int?);
                    setState(() {});
                  },
                  selectedColor: const Color(0xFFE50914),
                  backgroundColor: Colors.grey[950],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: isSelected
                          ? const Color(0xFFE50914)
                          : Colors.white10,
                      width: 1.0,
                    ),
                  ),
                  showCheckmark: false,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        // Advanced Filters Row
        SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            children: [
              // Sort By
              _buildFilterSelector(
                context: context,
                label: 'Sort: ${cubit.sortBy}',
                icon: Icons.sort,
                isActive: cubit.sortBy != 'Popularity',
                onTap: () {
                  _showFilterBottomSheet(
                    context: context,
                    title: 'Sort By',
                    options: [
                      {'name': 'Popularity', 'value': 'Popularity'},
                      {'name': 'Highest Rating', 'value': 'Rating'},
                      {'name': 'Release Date', 'value': 'Release Date'},
                    ],
                    currentValue: cubit.sortBy,
                    onSelected: (val) {
                      cubit.setSortBy(val);
                      setState(() {});
                    },
                  );
                },
              ),
              const SizedBox(width: 8),
              // Year Filter
              _buildFilterSelector(
                context: context,
                label: cubit.selectedYear == 'All'
                    ? 'Year'
                    : 'Year: ${cubit.selectedYear}',
                icon: Icons.calendar_today,
                isActive: cubit.selectedYear != 'All',
                onTap: () {
                  _showFilterBottomSheet(
                    context: context,
                    title: 'Release Year',
                    options: [
                      {'name': 'All Years', 'value': 'All'},
                      {'name': '2026', 'value': '2026'},
                      {'name': '2025', 'value': '2025'},
                      {'name': '2024', 'value': '2024'},
                      {'name': '2023', 'value': '2023'},
                      {'name': '2022', 'value': '2022'},
                      {'name': '2020s', 'value': '2020s'},
                      {'name': '2010s', 'value': '2010s'},
                      {'name': '2000s', 'value': '2000s'},
                      {'name': 'Older than 2000', 'value': 'Older'},
                    ],
                    currentValue: cubit.selectedYear,
                    onSelected: (val) {
                      cubit.setYearFilter(val);
                      setState(() {});
                    },
                  );
                },
              ),
              const SizedBox(width: 8),
              // Rating Filter
              _buildFilterSelector(
                context: context,
                label: cubit.minRating == 0.0
                    ? 'Rating'
                    : 'Rating: ${cubit.minRating}+',
                icon: Icons.star,
                isActive: cubit.minRating != 0.0,
                onTap: () {
                  _showFilterBottomSheet(
                    context: context,
                    title: 'Minimum Rating',
                    options: [
                      {'name': 'All Ratings', 'value': '0.0'},
                      {'name': '8.5+ Stars', 'value': '8.5'},
                      {'name': '8.0+ Stars', 'value': '8.0'},
                      {'name': '7.0+ Stars', 'value': '7.0'},
                      {'name': '6.0+ Stars', 'value': '6.0'},
                      {'name': '5.0+ Stars', 'value': '5.0'},
                    ],
                    currentValue: cubit.minRating.toString(),
                    onSelected: (val) {
                      cubit.setMinRatingFilter(double.parse(val));
                      setState(() {});
                    },
                  );
                },
              ),
              const SizedBox(width: 8),
              // Language Filter
              _buildFilterSelector(
                context: context,
                label: cubit.selectedLanguage == 'All'
                    ? 'Language'
                    : 'Language: ${cubit.selectedLanguage.toUpperCase()}',
                icon: Icons.language,
                isActive: cubit.selectedLanguage != 'All',
                onTap: () {
                  _showFilterBottomSheet(
                    context: context,
                    title: 'Original Language',
                    options: [
                      {'name': 'All Languages', 'value': 'All'},
                      {'name': 'English', 'value': 'en'},
                      {'name': 'Arabic', 'value': 'ar'},
                      {'name': 'Spanish', 'value': 'es'},
                      {'name': 'French', 'value': 'fr'},
                      {'name': 'Japanese', 'value': 'ja'},
                      {'name': 'Korean', 'value': 'ko'},
                    ],
                    currentValue: cubit.selectedLanguage,
                    onSelected: (val) {
                      cubit.setLanguageFilter(val);
                      setState(() {});
                    },
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildFilterSelector({
    required BuildContext context,
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InputChip(
      avatar: Icon(
        icon,
        size: 14,
        color: isActive ? Colors.white : Colors.grey,
      ),
      label: Text(
        label,
        style: TextStyle(
          color: isActive ? Colors.white : Colors.grey,
          fontSize: 12,
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isActive,
      selectedColor: const Color(0xFFE50914),
      backgroundColor: Colors.grey[950],
      showCheckmark: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isActive ? const Color(0xFFE50914) : Colors.white10,
          width: 1.0,
        ),
      ),
      onPressed: onTap,
    );
  }

  void _showFilterBottomSheet({
    required BuildContext context,
    required String title,
    required List<Map<String, String>> options,
    required String currentValue,
    required Function(String) onSelected,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[950],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Divider(color: Colors.white12),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final option = options[index];
                    final isSelected = option['value'] == currentValue;
                    return ListTile(
                      title: Text(
                        option['name']!,
                        style: TextStyle(
                          color: isSelected
                              ? const Color(0xFFE50914)
                              : Colors.white,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check, color: Color(0xFFE50914))
                          : null,
                      onTap: () {
                        onSelected(option['value']!);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecentSearchesSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final recent = sl<LocalStorageService>().getRecentSearches();
    if (recent.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search, size: 64, color: Colors.white24),
            const SizedBox(height: 16),
            Text(
              l10n.searchForMoviesOrShows,
              style: const TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.recentSearches,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              TextButton(
                onPressed: () {
                  sl<LocalStorageService>().clearRecentSearches();
                  setState(() {});
                },
                child: Text(
                  l10n.clearAll,
                  style: const TextStyle(
                    color: Color(0xFFE50914),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: recent.length,
              itemBuilder: (context, index) {
                final query = recent[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history, color: Colors.grey),
                  title: Text(
                    query,
                    style: const TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey, size: 18),
                    onPressed: () {
                      sl<LocalStorageService>().removeRecentSearch(query);
                      setState(() {});
                    },
                  ),
                  onTap: () {
                    _searchController.text = query;
                    context.read<SearchCubit>().search(query);
                    sl<LocalStorageService>().addRecentSearch(query);
                    setState(() {});
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
