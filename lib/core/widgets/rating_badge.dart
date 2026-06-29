import 'package:flutter/material.dart';
import 'package:moviez/models/movie_model.dart';

Color _ratingColor(double? rating) {
  if (rating == null) return Colors.grey;
  if (rating >= 7) return const Color(0xFF21D07A);
  if (rating >= 5) return const Color(0xFFD2D531);
  return const Color(0xFFDB2360);
}

class RatingBadge extends StatelessWidget {
  final double? rating;  // IMDB rating 0–10, or null
  final double size;

  const RatingBadge({super.key, required this.rating, this.size = 1.0});

  @override
  Widget build(BuildContext context) {
    final color = _ratingColor(rating);
    final label = rating != null ? rating!.toStringAsFixed(1) : 'NR';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8 * size, vertical: 4 * size),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(20 * size),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, color: color, size: 14 * size),
          SizedBox(width: 4 * size),
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12 * size,
            ),
          ),
        ],
      ),
    );
  }
}

class RatingCircle extends StatelessWidget {
  final Movie movie;

  const RatingCircle({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rating = movie.imdbRating;
    final color = _ratingColor(rating);
    final percent = rating != null ? (rating / 10).clamp(0.0, 1.0) : 0.0;
    final scoreLabel = rating != null
        ? '${(rating * 10).round()}'
        : 'NR';
    final votesLabel = movie.imdbVotes != null
        ? '${_formatVotes(movie.imdbVotes!)} votes'
        : 'No votes';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 52,
          height: 52,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: percent,
                strokeWidth: 4,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
              Text(
                scoreLabel,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('IMDB Score', style: theme.textTheme.titleSmall),
            Text(
              votesLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatVotes(int votes) {
    if (votes >= 1000000) return '${(votes / 1000000).toStringAsFixed(1)}M';
    if (votes >= 1000) return '${(votes / 1000).toStringAsFixed(0)}K';
    return '$votes';
  }
}
