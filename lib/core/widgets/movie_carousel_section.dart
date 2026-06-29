import 'package:flutter/material.dart';
import 'package:moviez/core/widgets/skeletons.dart';
import 'package:moviez/core/widgets/staggered_list.dart';
import 'package:moviez/core/widgets/state_message.dart';
import 'package:moviez/models/movie_model.dart';
import 'package:moviez/widgets/movie_card.dart';

class MovieCarouselSection extends StatelessWidget {
  final String title;
  final List<Movie>? movies;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final String heroTagPrefix;
  final void Function(Movie movie, String heroTag) onMovieTap;
  final VoidCallback? onSeeAll;

  const MovieCarouselSection({
    super.key,
    required this.title,
    required this.movies,
    required this.heroTagPrefix,
    required this.onMovieTap,
    this.errorMessage,
    this.onRetry,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: theme.textTheme.titleLarge),
              if (onSeeAll != null && movies != null && movies!.isNotEmpty)
                TextButton(
                  onPressed: onSeeAll,
                  child: const Text('See all'),
                ),
            ],
          ),
        ),
        _buildContent(),
      ],
    );
  }

  Widget _buildContent() {
    if (errorMessage != null) {
      return SizedBox(
        height: 240,
        child: ClipRect(
          child: StateMessage.error(
            message: errorMessage!,
            onRetry: onRetry,
          ),
        ),
      );
    }

    if (movies == null) {
      return const MovieRowSkeleton();
    }

    if (movies!.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 280,
      child: StaggeredList(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: movies!.length,
        itemBuilder: (context, index) {
          final movie = movies![index];
          final heroTag = '$heroTagPrefix-${movie.imdbId}';
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: MoviePosterCard(
              movie: movie,
              heroTag: heroTag,
              onTap: () => onMovieTap(movie, heroTag),
            ),
          );
        },
      ),
    );
  }
}
