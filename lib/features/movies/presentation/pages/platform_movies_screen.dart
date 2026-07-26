import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mo_tv/core/base/base_state.dart';
import 'package:mo_tv/core/network/api_constants.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/core/presentation/widgets/shimmer_placeholder.dart';
import 'package:mo_tv/features/movies/presentation/cubit/platform_movies_cubit.dart';
import 'package:mo_tv/features/movies/presentation/pages/movie_details_screen.dart';
import 'package:mo_tv/l10n/app_localizations.dart';

class PlatformMoviesScreen extends StatefulWidget {
  final String platformName;
  final int companyId;

  const PlatformMoviesScreen({
    super.key,
    required this.platformName,
    required this.companyId,
  });

  @override
  State<PlatformMoviesScreen> createState() => _PlatformMoviesScreenState();
}

class _PlatformMoviesScreenState extends State<PlatformMoviesScreen> {
  final ScrollController _scrollController = ScrollController();
  late PlatformMoviesCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = sl<PlatformMoviesCubit>();
    _cubit.loadInitialMovies(widget.companyId);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _cubit.close();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _cubit.loadMoreMovies(widget.companyId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: Text(
            widget.platformName,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          backgroundColor: Colors.black,
          elevation: 0,
        ),
        body: BlocBuilder<PlatformMoviesCubit, BaseState>(
          builder: (context, state) {
            if (state is LoadingState || state is BaseInitial) {
              return ShimmerPlaceholder.grid(
                itemCount: 12,
                aspectRatio: 0.7,
                spacing: 10,
              );
            }

            if (state is ErrorState) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    state.message,
                    style: const TextStyle(color: Colors.red, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            if (state is SuccessState<PlatformMoviesStateData>) {
              final data = state.data;
              final movies = data.movies;
              if (movies.isEmpty) {
                return Center(
                  child: Text(
                    AppLocalizations.of(context)!.noMoviesForPlatform,
                    style: const TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                );
              }

              return Column(
                children: [
                  Expanded(
                    child: GridView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(12),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: 0.7,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                      itemCount: movies.length,
                      itemBuilder: (context, index) {
                        final movie = movies[index];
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
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                color: Colors.grey[900],
                                child: movie.posterPath.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: ApiConstants.imageUrl(
                                          movie.posterPath,
                                        ),
                                        memCacheWidth: 300,
                                        fit: BoxFit.cover,
                                        errorWidget: (context, url, error) =>
                                            const Icon(Icons.error),
                                        placeholder: (context, url) =>
                                            const ShimmerPlaceholder(
                                              width: double.infinity,
                                              height: double.infinity,
                                            ),
                                      )
                                    : const Center(
                                        child: Icon(
                                          Icons.movie,
                                          color: Colors.grey,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if (data.isMoreLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.0),
                      child: Center(
                        child: ShimmerPlaceholder(
                          width: 40,
                          height: 40,
                          borderRadius: 20,
                        ),
                      ),
                    ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
