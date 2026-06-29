import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerWrapper extends StatelessWidget {
  final Widget child;

  const ShimmerWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Shimmer.fromColors(
      baseColor: scheme.surfaceContainerHigh,
      highlightColor: scheme.surfaceContainerLowest,
      period: const Duration(milliseconds: 1400),
      child: child,
    );
  }
}

class SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const SkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class MovieCardSkeleton extends StatelessWidget {
  final double width;
  final double posterHeight;

  const MovieCardSkeleton({
    super.key,
    this.width = 140,
    this.posterHeight = 200,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerWrapper(
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: width, height: posterHeight, radius: 16),
            const SizedBox(height: 8),
            SkeletonBox(width: width * 0.8, height: 14),
            const SizedBox(height: 6),
            SkeletonBox(width: width * 0.5, height: 12),
          ],
        ),
      ),
    );
  }
}

class MovieRowSkeleton extends StatelessWidget {
  final int itemCount;

  const MovieRowSkeleton({super.key, this.itemCount = 4});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 270,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) => const MovieCardSkeleton(),
      ),
    );
  }
}

class MovieListItemSkeleton extends StatelessWidget {
  const MovieListItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerWrapper(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            const SkeletonBox(width: 80, height: 110, radius: 12),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: double.infinity, height: 16),
                  const SizedBox(height: 8),
                  SkeletonBox(width: 120, height: 12),
                  const SizedBox(height: 12),
                  SkeletonBox(width: 180, height: 12),
                  const SizedBox(height: 6),
                  SkeletonBox(width: 140, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
