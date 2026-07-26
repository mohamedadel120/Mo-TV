import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mo_tv/core/base/base_state.dart';
import 'package:mo_tv/core/network/api_constants.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/core/presentation/widgets/shimmer_loading.dart';
import 'package:mo_tv/features/movies/data/models/movie_model.dart';
import 'package:mo_tv/features/movies/presentation/cubit/actor_details_cubit.dart';
import 'package:mo_tv/features/movies/presentation/pages/movie_details_screen.dart';
import 'package:mo_tv/l10n/app_localizations.dart';

class ActorDetailsScreen extends StatelessWidget {
  final int actorId;
  final String actorName;
  final String profilePath;

  const ActorDetailsScreen({
    super.key,
    required this.actorId,
    required this.actorName,
    required this.profilePath,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (_) => sl<ActorDetailsCubit>()..loadActorCredits(actorId),
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(
            actorName,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: BlocBuilder<ActorDetailsCubit, BaseState>(
          builder: (context, state) {
            if (state is LoadingState || state is BaseInitial) {
              return const ActorDetailsShimmerLoading();
            } else if (state is SuccessState<ActorDetailsData>) {
              final data = state.data;
              return DefaultTabController(
                length: 2,
                child: NestedScrollView(
                  headerSliverBuilder: (context, innerBoxIsScrolled) {
                    return [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 8.0,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Profile Header Card
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: SizedBox(
                                      width: 100,
                                      height: 140,
                                      child: profilePath.isNotEmpty
                                          ? CachedNetworkImage(
                                              imageUrl: ApiConstants.imageUrl(
                                                profilePath,
                                              ),
                                              memCacheWidth: 200,
                                              fit: BoxFit.cover,
                                              placeholder: (context, url) =>
                                                  Container(
                                                    color: Colors.grey[950],
                                                  ),
                                              errorWidget:
                                                  (context, url, error) =>
                                                      Container(
                                                        color: Colors.grey[900],
                                                        child: const Icon(
                                                          Icons.person,
                                                          color: Colors.white24,
                                                          size: 40,
                                                        ),
                                                      ),
                                            )
                                          : Container(
                                              color: Colors.grey[900],
                                              child: const Icon(
                                                Icons.person,
                                                color: Colors.white24,
                                                size: 40,
                                              ),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          actorName,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        if (data.profile?.knownForDepartment !=
                                            null)
                                          _buildDetailRow(
                                            l10n.role,
                                            data.profile!.knownForDepartment!,
                                          ),
                                        if (data.profile?.birthday != null)
                                          _buildDetailRow(
                                            l10n.born,
                                            data.profile!.birthday!,
                                          ),
                                        if (data.profile?.placeOfBirth != null)
                                          _buildDetailRow(
                                            l10n.placeOfBirth,
                                            data.profile!.placeOfBirth!,
                                          ),
                                        if (data.profile?.deathday != null)
                                          _buildDetailRow(
                                            l10n.died,
                                            data.profile!.deathday!,
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              if (data.profile != null &&
                                  data.profile!.biography.isNotEmpty) ...[
                                Text(
                                  l10n.biography,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ExpandableBiography(
                                  biography: data.profile!.biography,
                                ),
                                const SizedBox(height: 20),
                              ],
                            ],
                          ),
                        ),
                      ),
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _SliverTabBarDelegate(
                          TabBar(
                            indicatorColor: const Color(0xFFE50914),
                            labelColor: Colors.white,
                            unselectedLabelColor: Colors.grey,
                            indicatorSize: TabBarIndicatorSize.tab,
                            tabs: [
                              Tab(text: l10n.tabMovies),
                              Tab(text: l10n.tabTvSeries),
                            ],
                          ),
                        ),
                      ),
                    ];
                  },
                  body: TabBarView(
                    children: [
                      _buildCreditsGrid(context, data.movies),
                      _buildCreditsGrid(context, data.tvShows),
                    ],
                  ),
                ),
              );
            } else if (state is ErrorState) {
              return Center(
                child: Text(
                  state.message,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 13, height: 1.3),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreditsGrid(BuildContext context, List<MovieModel> list) {
    if (list.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context)!.noContentForCategory,
          style: const TextStyle(color: Colors.grey, fontSize: 16),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 2 / 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        return Semantics(
          label: item.title,
          button: true,
          image: true,
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MovieDetailsScreen(movie: item),
                ),
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: item.posterPath.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: ApiConstants.imageUrl(item.posterPath),
                      memCacheWidth: 300,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          Container(color: Colors.grey[950]),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey[900],
                        child: const Icon(Icons.error, color: Colors.white24),
                      ),
                    )
                  : Container(
                      color: Colors.grey[900],
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        item.title,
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
    );
  }
}

class ExpandableBiography extends StatefulWidget {
  final String biography;
  const ExpandableBiography({super.key, required this.biography});

  @override
  State<ExpandableBiography> createState() => _ExpandableBiographyState();
}

class _ExpandableBiographyState extends State<ExpandableBiography> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final bool canExpand = widget.biography.length > 220;
    final textToShow = canExpand && !_isExpanded
        ? '${widget.biography.substring(0, 220)}...'
        : widget.biography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          textToShow,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            height: 1.4,
          ),
        ),
        if (canExpand)
          GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.only(top: 6.0),
              child: Text(
                _isExpanded
                    ? AppLocalizations.of(context)!.showLess
                    : AppLocalizations.of(context)!.readMore,
                style: const TextStyle(
                  color: Color(0xFFE50914),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _SliverTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: Colors.black, child: tabBar);
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) {
    return false;
  }
}
