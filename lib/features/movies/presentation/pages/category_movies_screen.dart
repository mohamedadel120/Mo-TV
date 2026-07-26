import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mo_tv/core/base/base_state.dart';
import 'package:mo_tv/core/network/api_constants.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/movies/presentation/cubit/category_movies_cubit.dart';
import 'package:mo_tv/core/presentation/widgets/shimmer_loading.dart';
import 'package:mo_tv/features/movies/presentation/pages/movie_details_screen.dart';

class CategoryMoviesScreen extends StatefulWidget {
  final String categoryId;
  final String title;
  final List<MovieModel> initialMovies;

  const CategoryMoviesScreen({
    super.key,
    required this.categoryId,
    required this.title,
    required this.initialMovies,
  });

  @override
  State<CategoryMoviesScreen> createState() => _CategoryMoviesScreenState();
}

class _CategoryMoviesScreenState extends State<CategoryMoviesScreen> {
  final ScrollController _scrollController = ScrollController();
  late CategoryMoviesCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = sl<CategoryMoviesCubit>(param1: widget.categoryId);
    _cubit.loadInitialMovies();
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
      _cubit.loadMoreMovies();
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
            widget.title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.black,
          elevation: 0,
        ),
        body: BlocBuilder<CategoryMoviesCubit, BaseState>(
          builder: (context, state) {
            final isLoading = state is LoadingState || state is BaseInitial;
            final isError = state is ErrorState;
            final successData = state is SuccessState<CategoryMoviesStateData>
                ? state.data
                : null;

            final displayMovies = successData == null && isLoading
                ? widget.initialMovies
                : (successData?.movies ?? []);

            if (isLoading && displayMovies.isEmpty) {
              return const GridShimmerLoading();
            }

            if (isError && displayMovies.isEmpty) {
              return Center(
                child: Text(
                  state.message,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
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
                    itemCount: displayMovies.length,
                    itemBuilder: (context, index) {
                      final movie = displayMovies[index];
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
                if (successData?.isMoreLoading ?? false)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    child: Center(
                      child: ShimmerBlock(
                        width: 40,
                        height: 40,
                        borderRadius: 20,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
