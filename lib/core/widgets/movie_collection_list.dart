import 'package:flutter/material.dart';
import 'package:moviez/core/widgets/state_message.dart';
import 'package:moviez/core/widgets/staggered_list.dart';
import 'package:moviez/models/movie_model.dart';
import 'package:moviez/widgets/movie_card.dart';

class MovieCollectionList extends StatelessWidget {
  final List<Movie> movies;
  final String heroTagPrefix;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;
  final void Function(Movie movie, String heroTag) onMovieTap;
  final void Function(Movie movie) onRemove;
  final IconData removeIcon;
  final String removeTooltip;

  const MovieCollectionList({
    super.key,
    required this.movies,
    required this.heroTagPrefix,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.onMovieTap,
    required this.onRemove,
    required this.removeIcon,
    required this.removeTooltip,
  });

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) {
      return StateMessage(
        icon: emptyIcon,
        title: emptyTitle,
        message: emptyMessage,
      );
    }

    return StaggeredList(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: movies.length,
      itemBuilder: (context, index) {
        final movie = movies[index];
        final heroTag = '$heroTagPrefix-${movie.imdbId}';
        return MovieListTile(
          movie: movie,
          heroTag: heroTag,
          onTap: () => onMovieTap(movie, heroTag),
          trailing: IconButton(
            tooltip: removeTooltip,
            icon: Icon(removeIcon),
            onPressed: () => onRemove(movie),
          ),
        );
      },
    );
  }
}
