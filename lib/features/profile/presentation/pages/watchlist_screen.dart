import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mo_tv/core/base/base_state.dart';
import 'package:mo_tv/core/network/api_constants.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/core/presentation/widgets/shimmer_loading.dart';
import 'package:mo_tv/features/movies/presentation/pages/movie_details_screen.dart';
import 'package:mo_tv/features/profile/presentation/cubit/watchlist_cubit.dart';
import 'package:mo_tv/l10n/app_localizations.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (_) => sl<WatchlistCubit>()..loadWatchlist(),
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            l10n.myList,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ),
        body: BlocBuilder<WatchlistCubit, BaseState>(
          builder: (context, state) {
            if (state is LoadingState || state is BaseInitial) {
              return const GridShimmerLoading();
            } else if (state is SuccessState<List<MovieModel>>) {
              final watchlist = state.data;
              if (watchlist.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_to_queue_outlined,
                        color: Colors.grey[700],
                        size: 80,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.yourListIsEmpty,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.addMoviesToFindLater,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 2 / 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: watchlist.length,
                itemBuilder: (context, index) {
                  final movie = watchlist[index];
                  return Semantics(
                    label: movie.title,
                    button: true,
                    image: true,
                    child: GestureDetector(
                      onTap: () {
                        final cubit = context.read<WatchlistCubit>();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MovieDetailsScreen(movie: movie),
                          ),
                        ).then((_) {
                          cubit.loadWatchlist();
                        });
                      },
                      child: Hero(
                        tag: 'watchlist_hero_${movie.id}',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: movie.posterPath.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: ApiConstants.imageUrl(
                                    movie.posterPath,
                                  ),
                                  memCacheWidth: 300,
                                  fit: BoxFit.cover,
                                  errorWidget: (context, url, error) =>
                                      Container(
                                        color: Colors.grey[900],
                                        child: const Icon(
                                          Icons.error,
                                          color: Colors.white24,
                                        ),
                                      ),
                                )
                              : Container(
                                  color: Colors.grey[900],
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.all(8),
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
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
