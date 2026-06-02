import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerContainer extends StatelessWidget {
  final Widget child;

  const ShimmerContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[900]!,
      highlightColor: Colors.grey[800]!,
      child: child,
    );
  }
}

class ShimmerBlock extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerBlock({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerContainer(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class HomeShimmerLoading extends StatelessWidget {
  const HomeShimmerLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero Banner Shimmer
          const ShimmerBlock(width: double.infinity, height: 400, borderRadius: 0),
          const SizedBox(height: 24),
          // Continue Watching Shimmer
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBlock(width: 150, height: 20),
                const SizedBox(height: 12),
                SizedBox(
                  height: 160,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 4,
                    itemBuilder: (context, index) {
                      return const Padding(
                        padding: EdgeInsets.only(right: 12.0),
                        child: ShimmerBlock(width: 110, height: 160),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Platforms List Shimmer
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBlock(width: 120, height: 20),
                const SizedBox(height: 12),
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 5,
                    itemBuilder: (context, index) {
                      return const Padding(
                        padding: EdgeInsets.only(right: 12.0),
                        child: ShimmerBlock(width: 100, height: 40, borderRadius: 20),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class MovieDetailsShimmerLoading extends StatelessWidget {
  const MovieDetailsShimmerLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Backdrop placeholder
          const ShimmerBlock(width: double.infinity, height: 280, borderRadius: 0),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                const ShimmerBlock(width: 250, height: 28),
                const SizedBox(height: 8),
                // Meta
                const Row(
                  children: [
                    ShimmerBlock(width: 60, height: 16),
                    SizedBox(width: 12),
                    ShimmerBlock(width: 40, height: 16),
                    SizedBox(width: 12),
                    ShimmerBlock(width: 80, height: 16),
                  ],
                ),
                const SizedBox(height: 20),
                // Action buttons row
                const Row(
                  children: [
                    Expanded(child: ShimmerBlock(width: double.infinity, height: 45)),
                    SizedBox(width: 12),
                    ShimmerBlock(width: 50, height: 45),
                  ],
                ),
                const SizedBox(height: 24),
                // Overview
                const ShimmerBlock(width: double.infinity, height: 14),
                const SizedBox(height: 8),
                const ShimmerBlock(width: double.infinity, height: 14),
                const SizedBox(height: 8),
                const ShimmerBlock(width: 180, height: 14),
                const SizedBox(height: 24),
                // Cast
                const ShimmerBlock(width: 100, height: 20),
                const SizedBox(height: 12),
                SizedBox(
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

class ActorDetailsShimmerLoading extends StatelessWidget {
  const ActorDetailsShimmerLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header metadata
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBlock(width: 110, height: 150, borderRadius: 8),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ShimmerBlock(width: 150, height: 24),
                      const SizedBox(height: 12),
                      const ShimmerBlock(width: 120, height: 14),
                      const SizedBox(height: 8),
                      const ShimmerBlock(width: 100, height: 14),
                      const SizedBox(height: 8),
                      const ShimmerBlock(width: 80, height: 14),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Biography
            const ShimmerBlock(width: 100, height: 20),
            const SizedBox(height: 12),
            const ShimmerBlock(width: double.infinity, height: 14),
            const SizedBox(height: 8),
            const ShimmerBlock(width: double.infinity, height: 14),
            const SizedBox(height: 8),
            const ShimmerBlock(width: 200, height: 14),
            const SizedBox(height: 24),
            // Tabs
            const ShimmerBlock(width: double.infinity, height: 40),
            const SizedBox(height: 16),
            // Grid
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
                return const ShimmerBlock(width: double.infinity, height: double.infinity);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class GridShimmerLoading extends StatelessWidget {
  const GridShimmerLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.7,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 12,
      itemBuilder: (context, index) {
        return const ShimmerBlock(width: double.infinity, height: double.infinity);
      },
    );
  }
}
