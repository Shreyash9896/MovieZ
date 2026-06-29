import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:moviez/core/constants/app_constants.dart';
import 'package:moviez/core/controllers/favorites_controller.dart';
import 'package:moviez/core/controllers/recently_viewed_controller.dart';
import 'package:moviez/core/controllers/watchlist_controller.dart';
import 'package:moviez/core/widgets/animated_toggle_icon_button.dart';
import 'package:moviez/core/widgets/rating_badge.dart';
import 'package:moviez/core/widgets/skeletons.dart';
import 'package:moviez/core/widgets/staggered_list.dart';
import 'package:moviez/core/widgets/state_message.dart';
import 'package:moviez/features/movie_details/movie_details_controller.dart';
import 'package:moviez/models/movie_model.dart';
import 'package:moviez/services/api_service.dart';
import 'package:moviez/widgets/movie_card.dart';

class MovieDetailsScreen extends StatelessWidget {
  final Movie movie;
  final String heroTag;

  const MovieDetailsScreen({
    super.key,
    required this.movie,
    required this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    context.read<RecentlyViewedController>().addRecentlyViewed(movie);

    return ChangeNotifierProvider<MovieDetailsController>(
      create: (ctx) => MovieDetailsController(
        api: ctx.read<ApiService>(),
        imdbId: movie.imdbId,
      ),
      child: _MovieDetailsView(movie: movie, heroTag: heroTag),
    );
  }
}

class _MovieDetailsView extends StatelessWidget {
  final Movie movie;
  final String heroTag;

  const _MovieDetailsView({required this.movie, required this.heroTag});

  void _openSimilar(BuildContext context, Movie m, String tag) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => MovieDetailsScreen(movie: m, heroTag: tag),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ctrl = context.watch<MovieDetailsController>();
    final displayMovie = ctrl.detail ?? movie;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 420,
            pinned: true,
            backgroundColor: theme.colorScheme.surface,
            flexibleSpace: FlexibleSpaceBar(
              background: _buildPosterHeader(theme, displayMovie),
            ),
          ),
          SliverToBoxAdapter(
            child: _buildBody(context, theme, displayMovie, ctrl),
          ),
        ],
      ),
    );
  }

  Widget _buildPosterHeader(ThemeData theme, Movie m) {
    return Hero(
      tag: heroTag,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (m.posterUrl != null)
            CachedNetworkImage(
              imageUrl: m.posterUrl!,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              fadeInDuration: const Duration(milliseconds: 300),
              placeholder: (_, __) =>
                  ColoredBox(color: theme.colorScheme.surfaceContainerHigh),
              errorWidget: (_, __, ___) =>
                  ColoredBox(color: theme.colorScheme.surfaceContainerHigh),
            )
          else
            ColoredBox(color: theme.colorScheme.surfaceContainerHigh),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.3),
                  Colors.transparent,
                  theme.colorScheme.surface,
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, ThemeData theme, Movie m,
      MovieDetailsController ctrl) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spaceMd, AppConstants.spaceMd,
        AppConstants.spaceMd, AppConstants.spaceXl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + favorite/watchlist buttons
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                  child: Text(m.title, style: theme.textTheme.headlineSmall)),
              const SizedBox(width: 8),

              Consumer<FavoritesController>(
                builder: (context, favCtrl, _) {
                  final isFav = favCtrl.isFavorite(m.imdbId);
                  return AnimatedToggleIconButton(
                    isActive: isFav,
                    activeIcon: Icons.favorite_rounded,
                    inactiveIcon: Icons.favorite_border_rounded,
                    activeColor: theme.colorScheme.primary,
                    activeTooltip: 'Remove from favorites',
                    inactiveTooltip: 'Add to favorites',
                    onPressed: () async {
                      final added = await favCtrl.toggleFavorite(m);
                      _snack(context,
                          added ? 'Added to favorites' : 'Removed from favorites');
                    },
                  );
                },
              ),
              const SizedBox(width: 4),

              Consumer<WatchlistController>(
                builder: (context, wlCtrl, _) {
                  final isWL = wlCtrl.isInWatchlist(m.imdbId);
                  return AnimatedToggleIconButton(
                    isActive: isWL,
                    activeIcon: Icons.bookmark_rounded,
                    inactiveIcon: Icons.bookmark_border_rounded,
                    activeColor: theme.colorScheme.tertiary,
                    activeTooltip: 'Remove from watchlist',
                    inactiveTooltip: 'Add to watchlist',
                    onPressed: () async {
                      final added = await wlCtrl.toggleWatchlist(m);
                      _snack(context,
                          added ? 'Added to watchlist' : 'Removed from watchlist');
                    },
                  );
                },
              ),
            ],
          ),

          // Rated + year + runtime
          if (m.rated != null || m.releaseYear != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  if (m.rated != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: theme.colorScheme.outline, width: 1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(m.rated!, style: theme.textTheme.labelSmall),
                    ),
                  if (m.releaseYear != null) ...[
                    const SizedBox(width: 8),
                    Text(m.releaseYear!,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ],
                  if (m.runtime != null) ...[
                    const SizedBox(width: 8),
                    Text('·',
                        style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant)),
                    const SizedBox(width: 8),
                    Text(m.runtime!,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ],
              ),
            ),
          const SizedBox(height: AppConstants.spaceMd),

          RatingCircle(movie: m),
          const SizedBox(height: AppConstants.spaceLg),

          if (m.ratings.isNotEmpty) ...[
            _RatingsRow(ratings: m.ratings),
            const SizedBox(height: AppConstants.spaceLg),
          ],

          if (m.genreList.isNotEmpty) ...[
            Wrap(
              spacing: 8, runSpacing: 8,
              children: m.genreList.map((g) => Chip(label: Text(g))).toList(),
            ),
            const SizedBox(height: AppConstants.spaceLg),
          ],

          Text('Plot', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            m.plot ?? 'No plot summary available.',
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppConstants.spaceLg),

          if (m.director != null) ...[
            _InfoRow(label: 'Director', value: m.director!),
            const SizedBox(height: 8),
          ],
          if (m.actors != null) ...[
            _InfoRow(label: 'Cast', value: m.actors!),
            const SizedBox(height: 8),
          ],
          if (m.awards != null) _InfoRow(label: 'Awards', value: m.awards!),
          const SizedBox(height: AppConstants.spaceLg),

          if (ctrl.isLoading) _buildLoadingSkeleton(),
          if (ctrl.error != null)
            StateMessage.error(
                message: ctrl.error!, onRetry: ctrl.retry),

          if (ctrl.similar != null && ctrl.similar!.isNotEmpty) ...[
            Text('More Like This', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            SizedBox(
              height: 280,
              child: StaggeredList(
                scrollDirection: Axis.horizontal,
                itemCount: ctrl.similar!.length,
                itemBuilder: (context, index) {
                  final sim = ctrl.similar![index];
                  final tag = 'similar-${m.imdbId}-${sim.imdbId}';
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: MoviePosterCard(
                      movie: sim,
                      heroTag: tag,
                      onTap: () => _openSimilar(context, sim, tag),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadingSkeleton() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          ShimmerWrapper(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 150, height: 22),
                SizedBox(height: 12),
                SkeletonBox(width: double.infinity, height: 14),
                SizedBox(height: 8),
                SkeletonBox(width: double.infinity, height: 14),
                SizedBox(height: 8),
                SkeletonBox(width: 200, height: 14),
              ],
            ),
          ),
          SizedBox(height: AppConstants.spaceLg),
        ],
      );

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RichText(
      text: TextSpan(
        style: theme.textTheme.bodyMedium,
        children: [
          TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          TextSpan(
              text: value,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _RatingsRow extends StatelessWidget {
  final List<Rating> ratings;
  const _RatingsRow({required this.ratings});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: ratings.map((r) {
        final icon = r.source.contains('Rotten')
            ? Icons.local_pizza_rounded
            : r.source.contains('Metacritic')
                ? Icons.grade_rounded
                : Icons.star_rounded;
        return Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Column(
            children: [
              Icon(icon, color: theme.colorScheme.tertiary, size: 22),
              const SizedBox(height: 4),
              Text(r.value,
                  style: theme.textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              Text(
                r.source.replaceAll('Internet Movie Database', 'IMDB'),
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
