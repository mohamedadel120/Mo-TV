import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mo_tv/main.dart';
import 'package:mo_tv/core/base/base_state.dart';
import 'package:mo_tv/core/network/api_constants.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/core/services/local_storage_service.dart';
import 'package:mo_tv/core/services/app_locale_controller.dart';
import 'package:mo_tv/core/services/favorite_genres_controller.dart';
import 'package:mo_tv/core/services/kids_mode_controller.dart';
import 'package:mo_tv/core/presentation/widgets/shimmer_loading.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/video_player/presentation/pages/video_player_screen.dart';
import 'package:mo_tv/features/home/presentation/cubit/home_cubit.dart';
import 'package:mo_tv/features/home/presentation/widgets/hero_banner.dart';
import 'package:mo_tv/features/home/presentation/widgets/movie_carousel.dart';
import 'package:mo_tv/features/home/presentation/widgets/platforms_list.dart';
import 'package:mo_tv/l10n/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  List<MovieModel> _watchHistory = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
    sl<AppLocaleController>().addListener(_onHomeDependenciesChanged);
    sl<FavoriteGenresController>().addListener(_onHomeDependenciesChanged);
    sl<KidsModeController>().addListener(_onHomeDependenciesChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final modalRoute = ModalRoute.of(context);
    if (modalRoute != null) {
      routeObserver.subscribe(this, modalRoute);
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    sl<AppLocaleController>().removeListener(_onHomeDependenciesChanged);
    sl<FavoriteGenresController>().removeListener(_onHomeDependenciesChanged);
    sl<KidsModeController>().removeListener(_onHomeDependenciesChanged);
    super.dispose();
  }

  void _onHomeDependenciesChanged() {
    context.read<HomeCubit>().loadHomeData();
  }

  @override
  void didPopNext() {
    // Reload watch history when returning to this screen
    _loadHistory();
  }

  void _loadHistory() {
    setState(() {
      _watchHistory = sl<LocalStorageService>().getWatchHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: BlocBuilder<HomeCubit, BaseState>(
        builder: (context, state) {
          if (state is LoadingState || state is BaseInitial) {
            return const HomeShimmerLoading();
          } else if (state is ErrorState) {
            return RefreshIndicator(
              color: const Color(0xFFE50914),
              backgroundColor: Colors.black,
              onRefresh: () async {
                await context.read<HomeCubit>().loadHomeData();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Container(
                  height: MediaQuery.of(context).size.height,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 60,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        state.message,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () =>
                            context.read<HomeCubit>().loadHomeData(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE50914),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(AppLocalizations.of(context)!.retry),
                      ),
                    ],
                  ),
                ),
              ),
            );
          } else if (state is SuccessState<HomeData>) {
            final homeData = state.data;
            final featuredMovies = homeData.trending.take(5).toList();
            final l10n = AppLocalizations.of(context)!;

            final rails = <MovieCarousel>[
              MovieCarousel(
                  categoryId: 'newReleases',
                  title: l10n.railNewReleases,
                  movies: homeData.newReleases),
              if (homeData.becauseYouWatched.isNotEmpty)
                MovieCarousel(
                    categoryId: 'becauseYouWatched',
                    title: l10n.railBecauseYouWatched(homeData.becauseYouWatchedTitle),
                    movies: homeData.becauseYouWatched),
              if (homeData.forYou.isNotEmpty)
                MovieCarousel(
                    categoryId: 'forYou',
                    title: l10n.railForYou,
                    movies: homeData.forYou),
              MovieCarousel(
                  categoryId: 'trendingNow',
                  title: l10n.railTrendingNow,
                  movies: homeData.trending),
              MovieCarousel(
                  categoryId: 'popular',
                  title: l10n.railPopular,
                  movies: homeData.popular),
              MovieCarousel(
                  categoryId: 'topRated',
                  title: l10n.railTopRated,
                  movies: homeData.topRated),
              MovieCarousel(
                  categoryId: 'arabicMovies',
                  title: l10n.railArabicMovies,
                  movies: homeData.arabicMovies),
              MovieCarousel(
                  categoryId: 'arabicSeries',
                  title: l10n.railArabicSeries,
                  movies: homeData.arabicSeries),
              MovieCarousel(
                  categoryId: 'animationMovies',
                  title: l10n.railAnimationMovies,
                  movies: homeData.animationMovies),
              MovieCarousel(
                  categoryId: 'animationSeries',
                  title: l10n.railAnimationSeries,
                  movies: homeData.animationSeries),
              MovieCarousel(
                  categoryId: 'arabicAnimation',
                  title: l10n.railArabicAnimation,
                  movies: homeData.arabicAnimation),
            ];

            return RefreshIndicator(
              color: const Color(0xFFE50914),
              backgroundColor: Colors.black,
              onRefresh: () async {
                await context.read<HomeCubit>().loadHomeData();
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  if (featuredMovies.isNotEmpty)
                    SliverToBoxAdapter(
                      child: HeroBanner(featuredMovies: featuredMovies),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  if (_watchHistory.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildContinueWatchingSection(context),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => rails[index],
                      childCount: rails.length,
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 10)),
                  const SliverToBoxAdapter(child: PlatformsList()),
                  const SliverToBoxAdapter(child: SizedBox(height: 40)),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildContinueWatchingSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            AppLocalizations.of(context)!.continueWatching,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 160,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            scrollDirection: Axis.horizontal,
            itemCount: _watchHistory.length,
            itemBuilder: (context, index) {
              final movie = _watchHistory[index];
              
              // Load saved progress and TV episode info
              final lastEp = movie.mediaType == 'tv'
                  ? sl<LocalStorageService>().getLastTvWatchedEpisode(movie.id)
                  : {'season': 1, 'episode': 1};
              
              final double progress = movie.mediaType == 'tv'
                  ? sl<LocalStorageService>().getEpisodeProgress(movie.id, lastEp['season']!, lastEp['episode']!)
                  : sl<LocalStorageService>().getMovieProgress(movie.id);

              final displayProgress = progress > 0.0 ? progress : 0.05;

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => VideoPlayerScreen(
                        movie: movie,
                        season: lastEp['season'] ?? 1,
                        episode: lastEp['episode'] ?? 1,
                      ),
                    ),
                  ).then((_) => _loadHistory());
                },
                child: Container(
                  width: 110,
                  margin: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              movie.posterPath.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: ApiConstants.imageUrl(movie.posterPath),
                                      memCacheWidth: 220,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      color: Colors.grey[900],
                                      alignment: Alignment.center,
                                      child: Text(
                                        movie.title,
                                        style: const TextStyle(color: Colors.white),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                              // TV Episode Badge
                              if (movie.mediaType == 'tv')
                                Positioned(
                                  top: 6,
                                  left: 6,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE50914),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'S${lastEp['season']} E${lastEp['episode']}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              // Play overlay
                              Center(
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withAlpha(128),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 1.5),
                                  ),
                                  child: const Icon(
                                    Icons.play_arrow,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                              // Real Progress Bar
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Column(
                                  children: [
                                    Container(
                                      height: 3,
                                      color: Colors.grey[800],
                                      alignment: Alignment.centerLeft,
                                      child: FractionallySizedBox(
                                        widthFactor: displayProgress.clamp(0.0, 1.0),
                                        child: Container(
                                          color: const Color(0xFFE50914),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        movie.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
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
}
