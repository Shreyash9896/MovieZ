import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:moviez/core/constants/app_constants.dart';
import 'package:moviez/core/widgets/rating_badge.dart';
import 'package:moviez/core/widgets/skeletons.dart';
import 'package:moviez/models/movie_model.dart';

class FeaturedMovieBanner extends StatelessWidget {
  final Movie? movie;
  final String heroTag;
  final String? error;
  final VoidCallback? onTap;
  final VoidCallback? onRetry;

  const FeaturedMovieBanner({
    super.key,
    required this.movie,
    required this.heroTag,
    this.error,
    this.onTap,
    this.onRetry,
  });

  static const double _height = 440;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Loading
    if (movie == null && error == null) {
      return const ShimmerWrapper(
        child: SkeletonBox(width: double.infinity, height: _height, radius: 0),
      );
    }

    // Error
    if (movie == null && error != null) {
      return SizedBox(
        height: _height,
        width: double.infinity,
        child: ColoredBox(
          color: theme.colorScheme.surfaceContainerLow,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_off_rounded,
                  size: 48, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(height: 16),
              Text('Couldn\'t load movies',
                  style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                'Check your OMDB API key or connection',
                style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    // Success — OMDB only has poster images, no backdrop
    final posterUrl = movie!.posterUrl;

    return GestureDetector(
      onTap: onTap,
      child: Hero(
        tag: heroTag,
        child: SizedBox(
          height: _height,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Poster image (fills the banner, cropped to fit)
              if (posterUrl != null)
                CachedNetworkImage(
                  imageUrl: posterUrl,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  fadeInDuration: const Duration(milliseconds: 300),
                  placeholder: (_, __) => ColoredBox(
                      color: theme.colorScheme.surfaceContainerHigh),
                  errorWidget: (_, __, ___) => ColoredBox(
                      color: theme.colorScheme.surfaceContainerHigh),
                )
              else
                ColoredBox(color: theme.colorScheme.surfaceContainerHigh),

              // Gradient overlay
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.25),
                      theme.colorScheme.surface.withValues(alpha: 0.95),
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
              ),

              // Text content
              Positioned(
                left: AppConstants.spaceMd,
                right: AppConstants.spaceMd,
                bottom: AppConstants.spaceLg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'FEATURED',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      movie!.title,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        shadows: const [
                          Shadow(color: Colors.black54, blurRadius: 12)
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        RatingBadge(rating: movie!.imdbRating, size: 1.1),
                        if (movie!.releaseYear != null) ...[
                          const SizedBox(width: 10),
                          Text(
                            movie!.releaseYear!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white,
                              shadows: const [
                                Shadow(color: Colors.black54, blurRadius: 8)
                              ],
                            ),
                          ),
                        ],
                        if (movie!.genre != null) ...[
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              movie!.genreList.take(2).join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white70,
                                shadows: const [
                                  Shadow(color: Colors.black54, blurRadius: 8)
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
