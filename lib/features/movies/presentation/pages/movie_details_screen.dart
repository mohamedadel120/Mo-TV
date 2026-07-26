import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mo_tv/core/base/base_state.dart';
import 'package:mo_tv/core/network/api_constants.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/core/presentation/widgets/shimmer_loading.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/movies/presentation/cubit/movie_details_cubit.dart';
import 'package:mo_tv/features/movies/presentation/pages/actor_details_screen.dart';
import 'package:mo_tv/features/video_player/presentation/pages/video_player_screen.dart';
import 'package:mo_tv/features/profile/presentation/cubit/watchlist_cubit.dart';
import 'package:mo_tv/l10n/app_localizations.dart';

class MovieDetailsScreen extends StatefulWidget {
  final MovieModel movie;

  const MovieDetailsScreen({super.key, required this.movie});

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (_) =>
          sl<MovieDetailsCubit>()..loadDetails(movie.id, movie.mediaType),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: BlocBuilder<MovieDetailsCubit, BaseState>(
          builder: (context, state) {
            final data = state is SuccessState<MovieDetailsStateData>
                ? state.data
                : MovieDetailsStateData(
                    isLoadingCast: true,
                    isLoadingSeasons: movie.mediaType == 'tv',
                    isLoadingRecommendations: true,
                  );

            return RefreshIndicator(
              color: const Color(0xFFE50914),
              backgroundColor: Colors.black,
              onRefresh: () async {
                await context.read<MovieDetailsCubit>().loadDetails(
                  movie.id,
                  movie.mediaType,
                );
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverAppBar(
                    expandedHeight: 300,
                    pinned: true,
                    backgroundColor: Colors.transparent,
                    flexibleSpace: FlexibleSpaceBar(
                      background: Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedNetworkImage(
                            imageUrl: ApiConstants.originalImageUrl(
                              movie.backdropPath.isNotEmpty
                                  ? movie.backdropPath
                                  : movie.posterPath,
                            ),
                            memCacheWidth: 800,
                            fit: BoxFit.cover,
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error),
                          ),
                          Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.transparent, Colors.black],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: [0.5, 1.0],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    leading: IconButton(
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 30,
                      ),
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            movie.title,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                movie.releaseDate.isNotEmpty
                                    ? movie.releaseDate.substring(0, 4)
                                    : 'N/A',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey[800],
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  movie.voteAverage.toStringAsFixed(1),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                movie.mediaType.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16,
                                ),
                              ),
                              if (movie.mediaType == 'tv' &&
                                  (data.tvStatus == 'Ended' ||
                                      data.tvStatus == 'Canceled')) ...[
                                const SizedBox(width: 16),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE50914),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    l10n.endedBadge,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (movie.genreIds.isNotEmpty &&
                              data.genreNames.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: movie.genreIds
                                  .where(
                                    (id) => data.genreNames.containsKey(id),
                                  )
                                  .map(
                                    (id) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[850],
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: Colors.white24,
                                        ),
                                      ),
                                      child: Text(
                                        data.genreNames[id]!,
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => VideoPlayerScreen(
                                      movie: movie,
                                      season: movie.mediaType == 'tv'
                                          ? data.selectedSeasonNumber
                                          : 1,
                                      episode: 1,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.play_arrow, size: 28),
                              label: Text(
                                movie.mediaType == 'tv'
                                    ? l10n.playEpisode(
                                        data.selectedSeasonNumber,
                                        1,
                                      )
                                    : l10n.play,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                          if (data.trailerKey != null) ...[
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () => launchUrl(
                                  Uri.parse(
                                    'https://www.youtube.com/watch?v=${data.trailerKey}',
                                  ),
                                  mode: LaunchMode.externalApplication,
                                ),
                                icon: const Icon(
                                  Icons.smart_display_outlined,
                                  color: Colors.white,
                                ),
                                label: Text(
                                  l10n.watchTrailer,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  side: const BorderSide(color: Colors.white24),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 20),
                          BlocProvider(
                            create: (_) =>
                                sl<WatchlistCubit>()..loadWatchlist(),
                            child: BlocBuilder<WatchlistCubit, BaseState>(
                              builder: (context, watchlistState) {
                                final watchlistCubit = context
                                    .read<WatchlistCubit>();
                                final isFav = watchlistCubit.isFavorite(
                                  movie.id,
                                );

                                return Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    // My List Button
                                    InkWell(
                                      onTap: () {
                                        watchlistCubit.toggleWatchlist(movie);
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              isFav
                                                  ? l10n.removedFromMyList
                                                  : l10n.addedToMyList,
                                            ),
                                            duration: const Duration(
                                              seconds: 2,
                                            ),
                                            backgroundColor: const Color(
                                              0xFFE50914,
                                            ),
                                          ),
                                        );
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16.0,
                                          vertical: 8.0,
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              isFav ? Icons.check : Icons.add,
                                              color: Colors.white,
                                              size: 26,
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              l10n.myList,
                                              style: const TextStyle(
                                                color: Colors.grey,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    // Rate Button
                                    InkWell(
                                      onTap: () {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(l10n.thanksForRating),
                                            duration: const Duration(
                                              seconds: 2,
                                            ),
                                          ),
                                        );
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16.0,
                                          vertical: 8.0,
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.thumb_up_alt_outlined,
                                              color: Colors.white,
                                              size: 26,
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              l10n.rate,
                                              style: const TextStyle(
                                                color: Colors.grey,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    // Share Button
                                    InkWell(
                                      onTap: () {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(l10n.linkCopied),
                                            duration: const Duration(
                                              seconds: 2,
                                            ),
                                          ),
                                        );
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16.0,
                                          vertical: 8.0,
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.share_outlined,
                                              color: Colors.white,
                                              size: 26,
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              l10n.share,
                                              style: const TextStyle(
                                                color: Colors.grey,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            l10n.overview,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            movie.overview,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _buildCastSection(data),
                          const SizedBox(height: 24),
                          if (movie.mediaType == 'tv')
                            _buildTvShowSection(context, data),
                          const SizedBox(height: 24),
                          _buildRecommendationsSection(data),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCastSection(MovieDetailsStateData state) {
    if (state.isLoadingCast) {
      return SizedBox(
        height: 110,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 5,
          itemBuilder: (context, index) {
            return const Padding(
              padding: EdgeInsets.only(right: 16.0),
              child: Column(
                children: [
                  ShimmerBlock(width: 70, height: 70, borderRadius: 35),
                  SizedBox(height: 8),
                  ShimmerBlock(width: 60, height: 12),
                ],
              ),
            );
          },
        ),
      );
    }
    if (state.cast.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.castAndCrew,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: state.cast.length,
            itemBuilder: (context, index) {
              final actor = state.cast[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ActorDetailsScreen(
                        actorId: actor.id,
                        actorName: actor.name,
                        profilePath: actor.profilePath,
                      ),
                    ),
                  );
                },
                child: Container(
                  width: 90,
                  margin: const EdgeInsets.only(right: 12),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 35,
                        backgroundColor: Colors.grey[900],
                        backgroundImage: actor.profilePath.isNotEmpty
                            ? CachedNetworkImageProvider(
                                ApiConstants.imageUrl(actor.profilePath),
                                maxWidth: 140,
                              )
                            : null,
                        child: actor.profilePath.isEmpty
                            ? const Icon(
                                Icons.person,
                                color: Colors.white54,
                                size: 30,
                              )
                            : null,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        actor.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        actor.character,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTvShowSection(
    BuildContext context,
    MovieDetailsStateData state,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final movie = widget.movie;
    final displaySeasons = state.seasons;

    if (state.isLoadingSeasons && displaySeasons.isEmpty) {
      return const ShimmerBlock(width: double.infinity, height: 40);
    }
    if (displaySeasons.isEmpty) {
      return const SizedBox.shrink();
    }

    final int activeSeasonNumber =
        displaySeasons.any((s) => s.seasonNumber == state.selectedSeasonNumber)
        ? state.selectedSeasonNumber
        : (displaySeasons.isNotEmpty ? displaySeasons.first.seasonNumber : 1);

    final displayEpisodes = state.episodes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.episodes,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            if (displaySeasons.isNotEmpty)
              DropdownButton<int>(
                value: activeSeasonNumber,
                dropdownColor: Colors.grey[900],
                icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                underline: const SizedBox.shrink(),
                onChanged: (int? newValue) {
                  if (newValue != null) {
                    context.read<MovieDetailsCubit>().loadSeasonEpisodes(
                      movie.id,
                      newValue,
                    );
                  }
                },
                items: displaySeasons.map<DropdownMenuItem<int>>((season) {
                  return DropdownMenuItem<int>(
                    value: season.seasonNumber,
                    child: Text(season.name),
                  );
                }).toList(),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (state.isLoadingEpisodes && displayEpisodes.isEmpty)
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 3,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    const ShimmerBlock(width: 120, height: 70),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const ShimmerBlock(width: 100, height: 16),
                          const SizedBox(height: 8),
                          const ShimmerBlock(width: 150, height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          )
        else if (displayEpisodes.isEmpty)
          Text(
            l10n.noEpisodesForSeason,
            style: const TextStyle(color: Colors.grey),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayEpisodes.length,
            itemBuilder: (context, index) {
              final episode = displayEpisodes[index];
              final progress = sl<LocalStorageService>().getEpisodeProgress(
                movie.id,
                activeSeasonNumber,
                episode.episodeNumber,
              );
              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => VideoPlayerScreen(
                        movie: movie,
                        season: activeSeasonNumber,
                        episode: episode.episodeNumber,
                      ),
                    ),
                  ).then((_) {
                    setState(() {});
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: SizedBox(
                              width: 120,
                              height: 75,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  episode.stillPath.isNotEmpty
                                      ? CachedNetworkImage(
                                          imageUrl: ApiConstants.imageUrl(
                                            episode.stillPath,
                                          ),
                                          memCacheWidth: 240,
                                          fit: BoxFit.cover,
                                          errorWidget: (context, url, error) =>
                                              Container(
                                                color: Colors.grey[800],
                                                child: const Icon(
                                                  Icons.movie,
                                                  color: Colors.white24,
                                                ),
                                              ),
                                        )
                                      : Container(
                                          color: Colors.grey[800],
                                          child: const Icon(
                                            Icons.movie,
                                            color: Colors.white24,
                                          ),
                                        ),
                                  if (progress > 0.0)
                                    Positioned(
                                      bottom: 0,
                                      left: 0,
                                      right: 0,
                                      child: Container(
                                        height: 4,
                                        color: Colors.grey[800],
                                        alignment: Alignment.centerLeft,
                                        child: FractionallySizedBox(
                                          widthFactor: progress,
                                          child: Container(
                                            color: const Color(0xFFE50914),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black54,
                            ),
                            child: const Icon(
                              Icons.play_arrow,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${episode.episodeNumber}. ${episode.name}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              episode.overview.isNotEmpty
                                  ? episode.overview
                                  : l10n.noOverviewAvailable,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (episode.airDate.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: Text(
                                  episode.airDate,
                                  style: const TextStyle(
                                    color: Color(0xFFE50914),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildRecommendationsSection(MovieDetailsStateData state) {
    if (state.isLoadingRecommendations) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerBlock(width: 150, height: 20),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.7,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: 6,
            itemBuilder: (context, index) {
              return const ShimmerBlock(
                width: double.infinity,
                height: double.infinity,
              );
            },
          ),
        ],
      );
    }
    if (state.recommendations.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.moreLikeThis,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 2 / 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
          ),
          itemCount: state.recommendations.length > 9
              ? 9
              : state.recommendations.length,
          itemBuilder: (context, index) {
            final rec = state.recommendations[index];
            return Semantics(
              label: rec.title,
              button: true,
              image: true,
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MovieDetailsScreen(movie: rec),
                    ),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: rec.posterPath.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: ApiConstants.imageUrl(rec.posterPath),
                          memCacheWidth: 300,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) => Container(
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
                            rec.title,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
