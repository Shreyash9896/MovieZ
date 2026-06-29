import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:moviez/core/controllers/favorites_controller.dart';
import 'package:moviez/core/widgets/movie_collection_list.dart';
import 'package:moviez/features/movie_details/movie_details_screen.dart';
import 'package:moviez/models/movie_model.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  void _openDetails(BuildContext context, Movie movie, String heroTag) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => MovieDetailsScreen(movie: movie, heroTag: heroTag),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      // Consumer<FavoritesController> rebuilds ONLY the list body
      // whenever favorites change. The AppBar above stays untouched.
      body: Consumer<FavoritesController>(
        builder: (context, favCtrl, _) {
          return MovieCollectionList(
            movies: favCtrl.favorites,
            heroTagPrefix: 'favorites',
            emptyIcon: Icons.favorite_border_rounded,
            emptyTitle: 'No favorites yet',
            emptyMessage:
                'Movies you mark as favorites will appear here for quick access.',
            onMovieTap: (movie, heroTag) => _openDetails(context, movie, heroTag),
            onRemove: (movie) => favCtrl.removeFavorite(movie.imdbId),
            removeIcon: Icons.favorite_rounded,
            removeTooltip: 'Remove from favorites',
          );
        },
      ),
    );
  }
}
