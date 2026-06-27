import 'package:flutter/material.dart';
import 'package:mo_tv/core/services/service_locator.dart';
import 'package:mo_tv/features/movies/data/repositories/movie_repository.dart';
import 'package:mo_tv/core/presentation/widgets/shimmer_loading.dart';
import 'package:mo_tv/features/home/presentation/widgets/platform_item.dart';
import 'package:mo_tv/features/home/presentation/widgets/platform_card.dart';
import 'package:mo_tv/l10n/app_localizations.dart';

class AllPlatformsScreen extends StatefulWidget {
  const AllPlatformsScreen({super.key});

  @override
  State<AllPlatformsScreen> createState() => _AllPlatformsScreenState();
}

class _AllPlatformsScreenState extends State<AllPlatformsScreen> {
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
    1632,   // Lionsgate
    41077,  // A24
    21,     // MGM
    12,     // New Line Cinema
    10342,  // Studio Ghibli
    3172,   // Blumhouse
    14,     // Miramax
    127929, // Searchlight Pictures
    1,      // Lucasfilm
    559,    // TriStar Pictures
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
    1632: Colors.white,
    41077: Colors.white,
    21: Colors.white,
    12: Colors.white,
    10342: Colors.white,
    3172: Colors.white,
    14: Colors.white,
    127929: Colors.white,
    1: Colors.white,
    559: Colors.white,
  };

  @override
  void initState() {
    super.initState();
    _platformsFuture = _loadPlatforms();
  }

  Future<List<PlatformItem>> _loadPlatforms() async {
    try {
      final repository = sl<BaseMovieRepository>();
      final companyFutures = _companyIds.map((id) => repository.getCompanyDetails(id));
      final companies = await Future.wait(companyFutures);
      
      final List<PlatformItem> items = [];
      for (var i = 0; i < companies.length; i++) {
        final either = companies[i];
        final id = _companyIds[i];
        either.fold(
          (failure) {
            items.add(PlatformItem(
              name: _getFallbackName(id),
              companyId: id,
              logoUrl: '',
            ));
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
      debugPrint('Error loading all platforms from TMDB API: $e\n$stackTrace');
      return _getLocalFallbackPlatforms();
    }
  }

  List<PlatformItem> _getLocalFallbackPlatforms() {
    return _companyIds.map((id) {
      return PlatformItem(
        name: _getFallbackName(id),
        companyId: id,
        logoUrl: '',
      );
    }).toList();
  }

  String _getFallbackName(int id) {
    switch (id) {
      case 178464: return 'Netflix';
      case 420: return 'Marvel';
      case 2: return 'Disney';
      case 174: return 'Warner Bros';
      case 3268: return 'HBO';
      case 194232: return 'Apple TV+';
      case 3: return 'Pixar';
      case 4: return 'Paramount';
      case 33: return 'Universal';
      case 5: return 'Columbia';
      case 127928: return '20th Century';
      case 7: return 'DreamWorks';
      case 1632: return 'Lionsgate';
      case 41077: return 'A24';
      case 21: return 'MGM';
      case 12: return 'New Line Cinema';
      case 10342: return 'Studio Ghibli';
      case 3172: return 'Blumhouse';
      case 14: return 'Miramax';
      case 127929: return 'Searchlight';
      case 1: return 'Lucasfilm';
      case 559: return 'TriStar';
      default: return 'Studio';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Text(
          AppLocalizations.of(context)!.productionStudios,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<List<PlatformItem>>(
        future: _platformsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return GridView.builder(
              padding: const EdgeInsets.all(16.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 12.0,
                crossAxisSpacing: 12.0,
                childAspectRatio: 1.6,
              ),
              itemCount: _companyIds.length,
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF616060),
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
          return GridView.builder(
            padding: const EdgeInsets.all(16.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 12.0,
              crossAxisSpacing: 12.0,
              childAspectRatio: 1.6,
            ),
            itemCount: list.length,
            itemBuilder: (context, index) {
              return PlatformCard(platform: list[index]);
            },
          );
        },
      ),
    );
  }
}
