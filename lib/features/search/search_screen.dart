import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:moviez/core/constants/app_constants.dart';
import 'package:moviez/core/widgets/skeletons.dart';
import 'package:moviez/core/widgets/staggered_list.dart';
import 'package:moviez/core/widgets/state_message.dart';
import 'package:moviez/features/movie_details/movie_details_screen.dart';
import 'package:moviez/features/search/search_controller.dart';
import 'package:moviez/models/movie_model.dart';
import 'package:moviez/services/api_service.dart';
import 'package:moviez/widgets/movie_card.dart';

/// Search tab.
///
/// MovieSearchController is per-screen, created with a local
/// ChangeNotifierProvider. The TextField still needs a TextEditingController
/// and FocusNode, which require a StatefulWidget — so we keep that thin
/// layer here and let the Provider handle the search logic controller.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MovieSearchController>(
      create: (ctx) => MovieSearchController(api: ctx.read<ApiService>()),
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();
  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _openDetails(Movie movie, String heroTag) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => MovieDetailsScreen(movie: movie, heroTag: heroTag),
    ));
  }

  @override
  Widget build(BuildContext context) {
    // context.watch rebuilds the whole _SearchView on every search update.
    // For a more granular rebuild you could use Consumer<MovieSearchController>
    // around just the results list — but for a search screen that's fine.
    final ctrl = context.watch<MovieSearchController>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        backgroundColor: theme.colorScheme.surface,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.spaceMd, AppConstants.spaceSm,
              AppConstants.spaceMd, AppConstants.spaceSm,
            ),
            child: TextField(
              controller: _textController,
              focusNode: _focusNode,
              textInputAction: TextInputAction.search,
              // context.read<T>() reads without subscribing — safe to use
              // in callbacks because we don't need a rebuild here, just
              // to call a method.
              onChanged: context.read<MovieSearchController>().onQueryChanged,
              decoration: InputDecoration(
                hintText: 'Search for movies...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _textController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _textController.clear();
                          context.read<MovieSearchController>().clear();
                          _focusNode.unfocus();
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(child: _buildBody(context, ctrl, theme)),
        ],
      ),
    );
  }

  Widget _buildBody(
      BuildContext context, MovieSearchController ctrl, ThemeData theme) {
    switch (ctrl.status) {
      case SearchStatus.idle:
        return _buildIdleState(theme);
      case SearchStatus.loading:
        return ListView.builder(
          itemCount: 6,
          itemBuilder: (_, __) => const MovieListItemSkeleton(),
        );
      case SearchStatus.empty:
        return StateMessage.noResults(ctrl.query);
      case SearchStatus.error:
        return StateMessage.error(
          message: ctrl.errorMessage ?? 'Something went wrong.',
          onRetry: ctrl.retry,
        );
      case SearchStatus.success:
        return StaggeredList(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: ctrl.results.length,
          itemBuilder: (context, index) {
            final movie = ctrl.results[index];
            final heroTag = 'search-${movie.imdbId}';
            return MovieListTile(
              movie: movie,
              heroTag: heroTag,
              onTap: () => _openDetails(movie, heroTag),
            );
          },
        );
    }
  }

  Widget _buildIdleState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.movie_filter_rounded,
                  size: 48, color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            Text('Find your next favorite movie',
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              'Search by title to explore details, ratings, and similar films.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
