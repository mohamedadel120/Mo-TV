import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerPlaceholder extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;
  final BoxShape shape;

  const ShimmerPlaceholder({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8.0,
    this.shape = BoxShape.rectangle,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.white.withValues(alpha: 0.04),
      highlightColor: Colors.white.withValues(alpha: 0.12),
      period: const Duration(milliseconds: 1500),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: shape,
          borderRadius: shape == BoxShape.rectangle
              ? BorderRadius.circular(borderRadius)
              : null,
        ),
      ),
    );
  }

  // Preset 1: Grid Shimmer (for posters)
  static Widget grid({
    int itemCount = 6,
    double aspectRatio = 2 / 3,
    int crossAxisCount = 3,
    double spacing = 12.0,
  }) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.all(spacing),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: aspectRatio,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) => const ShimmerPlaceholder(
        width: double.infinity,
        height: double.infinity,
        borderRadius: 8,
      ),
    );
  }

  // Preset 2: Horizontal Row/List Shimmer (for posters)
  static Widget horizontalRow({
    double height = 160.0,
    double width = 110.0,
    int itemCount = 5,
  }) {
    return SizedBox(
      height: height,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: itemCount,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(right: 12.0),
          child: ShimmerPlaceholder(
            width: width,
            height: height,
            borderRadius: 8,
          ),
        ),
      ),
    );
  }

  // Preset 3: List/Search Shimmer (ListTile layout)
  static Widget list({int itemCount = 5}) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: itemCount,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Thumbnail
            const ShimmerPlaceholder(width: 100, height: 60, borderRadius: 6),
            const SizedBox(width: 16),
            // Text info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ShimmerPlaceholder(width: double.infinity, height: 16),
                  const SizedBox(height: 8),
                  ShimmerPlaceholder(
                    width: MediaQuery.of(context).size.width * 0.4,
                    height: 12,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Preset 4: Detailed Page Shimmer
  static Widget detailScreen() {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner area
          const ShimmerPlaceholder(
            width: double.infinity,
            height: 280,
            borderRadius: 0,
          ),
          const SizedBox(height: 16),
          // Title & Metadata
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerPlaceholder(width: 200, height: 24),
                const SizedBox(height: 12),
                Row(
                  children: const [
                    ShimmerPlaceholder(width: 80, height: 16),
                    SizedBox(width: 8),
                    ShimmerPlaceholder(width: 60, height: 16),
                    SizedBox(width: 8),
                    ShimmerPlaceholder(width: 60, height: 16),
                  ],
                ),
                const SizedBox(height: 24),
                // Play Button
                const ShimmerPlaceholder(
                  width: double.infinity,
                  height: 48,
                  borderRadius: 6,
                ),
                const SizedBox(height: 24),
                // Description
                const ShimmerPlaceholder(width: double.infinity, height: 16),
                const SizedBox(height: 8),
                const ShimmerPlaceholder(width: double.infinity, height: 16),
                const SizedBox(height: 8),
                ShimmerPlaceholder(
                  width: double.infinity,
                  height: 16,
                  borderRadius: 8,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
