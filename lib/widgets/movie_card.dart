import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:moviez/core/constants/app_constants.dart';
import 'package:moviez/core/widgets/rating_badge.dart';
import 'package:moviez/models/movie_model.dart';

/// Vertical poster card used in horizontal carousels.
class MoviePosterCard extends StatelessWidget {
  final Movie movie;
  final String heroTag;
  final VoidCallback onTap;
  final double width;
  final double height;

  const MoviePosterCard({
    super.key,
    required this.movie,
    required this.heroTag,
    required this.onTap,
    this.width = 140,
    this.height = 210,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppConstants.radiusLg),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: heroTag,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                  child: Stack(
                    children: [
                      _Poster(movie: movie, width: width, height: height),
                      Positioned(
                        bottom: 6,
                        left: 6,
                        child: RatingBadge(rating: movie.imdbRating),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                movie.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              if (movie.releaseYear != null)
                Text(
                  movie.releaseYear!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizontal list tile used in search results, favorites, and watchlist.
class MovieListTile extends StatelessWidget {
  final Movie movie;
  final String heroTag;
  final VoidCallback onTap;
  final Widget? trailing;

  const MovieListTile({
    super.key,
    required this.movie,
    required this.heroTag,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppConstants.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: heroTag,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                  child: _Poster(movie: movie, width: 80, height: 112),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (movie.releaseYear != null) ...[
                          Text(
                            movie.releaseYear!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text('•',
                              style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant)),
                          const SizedBox(width: 6),
                        ],
                        Icon(Icons.star_rounded,
                            size: 15, color: theme.colorScheme.tertiary),
                        const SizedBox(width: 2),
                        Text(
                          movie.formattedRating,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    if (movie.plot != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        movie.plot!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Poster extends StatelessWidget {
  final Movie movie;
  final double width;
  final double height;
  const _Poster({required this.movie, required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final url = movie.posterUrl;

    if (url == null) {
      return _PosterFallback(movie: movie, width: width, height: height);
    }

    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      fadeInDuration: const Duration(milliseconds: 250),
      placeholder: (_, __) => Container(
        width: width,
        height: height,
        color: theme.colorScheme.surfaceContainerHigh,
      ),
      errorWidget: (_, __, ___) =>
          _PosterFallback(movie: movie, width: width, height: height),
    );
  }
}

class _PosterFallback extends StatelessWidget {
  final Movie movie;
  final double width;
  final double height;
  const _PosterFallback(
      {required this.movie, required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: width,
      height: height,
      color: theme.colorScheme.surfaceContainerHigh,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.movie_creation_outlined,
              color: theme.colorScheme.onSurfaceVariant, size: 28),
          const SizedBox(height: 6),
          Text(
            movie.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
