import 'package:flutter/material.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/features/movies/data/repositories/movie_repository.dart';
import 'package:mo_tv/features/movies/presentation/pages/all_platforms_screen.dart';
import 'package:mo_tv/core/presentation/widgets/shimmer_loading.dart';
import 'package:mo_tv/features/home/presentation/widgets/platform_item.dart';
import 'package:mo_tv/features/home/presentation/widgets/platform_card.dart';
import 'package:mo_tv/l10n/app_localizations.dart';

class PlatformsList extends StatefulWidget {
  const PlatformsList({super.key});

  @override
  State<PlatformsList> createState() => _PlatformsListState();
}

class _PlatformsListState extends State<PlatformsList> {
  late Future<List<PlatformItem>> _platformsFuture;

  static const List<int> _companyIds = [
    178464, // Netflix
    420,    // Marvel Studios
    2,      // Walt Disney Pictures
    174,    // Warner Bros.
    3268,   // HBO
    194232, // Apple Studios
    3,      // Pixar
    4,      // Paramount
    33,     // Universal
    5,      // Columbia Pictures
    127928, // 20th Century Studios
    7,      // DreamWorks
  ];

  static const Map<int, Color> _blendColors = {
    3268: Colors.white,
    194232: Colors.white,
    3: Colors.white,
    7: Colors.white,
    4: Colors.white,
    33: Colors.white,
    5: Colors.white,
    127928: Colors.white,
  };

  @override
  void initState() {
    super.initState();
    _platformsFuture = _loadPlatforms();
  }

  Future<List<PlatformItem>> _loadPlatforms() async {
    try {
      final repository = sl<BaseMovieRepository>();
      final companyFutures = _companyIds.map(
        (id) => repository.getCompanyDetails(id),
      );
      final companies = await Future.wait(companyFutures);

      final List<PlatformItem> items = [];
      for (var i = 0; i < companies.length; i++) {
        final either = companies[i];
        final id = _companyIds[i];
        either.fold(
          (failure) {
            final fallbacks = _getLocalFallbackPlatforms();
            final fallbackItem = fallbacks.firstWhere(
              (item) => item.companyId == id,
              orElse: () => PlatformItem(name: 'Studio', companyId: id, logoUrl: ''),
            );
            items.add(fallbackItem);
          },
          (c) {
            final logoUrl = c.logoPath.isNotEmpty
                ? 'https://image.tmdb.org/t/p/w200${c.logoPath}'
                : '';
            items.add(PlatformItem(
              name: c.name,
              companyId: c.id,
              logoUrl: logoUrl,
              blendColor: _blendColors[c.id],
            ));
          },
        );
      }
      return items;
    } catch (e, stackTrace) {
      debugPrint('Error loading platforms from TMDB API: $e\n$stackTrace');
      return _getLocalFallbackPlatforms();
    }
  }

  List<PlatformItem> _getLocalFallbackPlatforms() {
    return const [
      PlatformItem(
        name: 'Netflix',
        companyId: 178464,
        logoUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/0/0c/Netflix_2015_N_logo.svg/200px-Netflix_2015_N_logo.png',
      ),
      PlatformItem(
        name: 'Marvel',
        companyId: 420,
        logoUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/b/b9/Marvel_Logo.svg/250px-Marvel_Logo.svg.png',
      ),
      PlatformItem(
        name: 'Walt Disney',
        companyId: 2,
        logoUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/3/3e/Disney%2B_logo.svg/250px-Disney%2B_logo.svg.png',
      ),
      PlatformItem(
        name: 'Warner Bros',
        companyId: 174,
        logoUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/6/64/Warner_Bros_logo.svg/200px-Warner_Bros_logo.svg.png',
      ),
      PlatformItem(
        name: 'HBO',
        companyId: 3268,
        logoUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/d/d1/HBO_logo.svg/250px-HBO_logo.svg.png',
        blendColor: Colors.white,
      ),
      PlatformItem(
        name: 'Apple TV+',
        companyId: 194232,
        logoUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/2/28/Apple_TV_Plus_Logo.svg/250px-Apple_TV_Plus_Logo.svg.png',
        blendColor: Colors.white,
      ),
      PlatformItem(
        name: 'Pixar',
        companyId: 3,
        logoUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/2/23/Pixar_Animation_Studios_logo.svg/250px-Pixar_Animation_Studios_logo.svg.png',
        blendColor: Colors.white,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.productionStudios,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AllPlatformsScreen(),
                    ),
                  );
                },
                child: Text(
                  AppLocalizations.of(context)!.viewAll,
                  style: const TextStyle(
                    color: Color(0xFFE50914),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 85,
          child: FutureBuilder<List<PlatformItem>>(
            future: _platformsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  itemCount: _companyIds.length,
                  itemBuilder: (context, index) {
                    return Container(
                      width: 110,
                      height: 60,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 8.0,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF333333),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withAlpha(20),
                          width: 1.2,
                        ),
                      ),
                      child: const ShimmerBlock(
                        width: double.infinity,
                        height: double.infinity,
                        borderRadius: 12,
                      ),
                    );
                  },
                );
              }

              final list = snapshot.data ?? _getLocalFallbackPlatforms();
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                itemCount: list.length,
                itemBuilder: (context, index) {
                  return PlatformCard(platform: list[index]);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
