import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:moviez/core/controllers/watchlist_controller.dart';
import 'package:moviez/core/widgets/movie_collection_list.dart';
import 'package:moviez/features/movie_details/movie_details_screen.dart';
import 'package:moviez/models/movie_model.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  void _openDetails(BuildContext context, Movie movie, String heroTag) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => MovieDetailsScreen(movie: movie, heroTag: heroTag),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Watchlist'),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: Consumer<WatchlistController>(
        builder: (context, wlCtrl, _) {
          return MovieCollectionList(
            movies: wlCtrl.watchlist,
            heroTagPrefix: 'watchlist',
            emptyIcon: Icons.bookmark_border_rounded,
            emptyTitle: 'Your watchlist is empty',
            emptyMessage:
                'Save movies you want to watch later and they\'ll show up here.',
            onMovieTap: (movie, heroTag) => _openDetails(context, movie, heroTag),
            onRemove: (movie) => wlCtrl.removeFromWatchlist(movie.imdbId),
            removeIcon: Icons.bookmark_rounded,
            removeTooltip: 'Remove from watchlist',
          );
        },
      ),
    );
  }
}
