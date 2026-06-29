import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:moviez/core/constants/app_constants.dart';
import 'package:moviez/core/controllers/recently_viewed_controller.dart';
import 'package:moviez/core/controllers/theme_controller.dart';
import 'package:moviez/core/widgets/staggered_list.dart';
import 'package:moviez/core/widgets/state_message.dart';
import 'package:moviez/features/movie_details/movie_details_screen.dart';
import 'package:moviez/models/movie_model.dart';
import 'package:moviez/widgets/movie_card.dart';

import '../../core/controllers/auth_controller.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _openDetails(BuildContext context, Movie movie, String heroTag) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => MovieDetailsScreen(movie: movie, heroTag: heroTag),
    ));
  }

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light: return 'Light';
      case ThemeMode.dark: return 'Dark';
      case ThemeMode.system: return 'System default';
    }
  }

  IconData _themeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light: return Icons.light_mode_rounded;
      case ThemeMode.dark: return Icons.dark_mode_rounded;
      case ThemeMode.system: return Icons.brightness_auto_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('You'),
        backgroundColor: theme.colorScheme.surface,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // Consumer rebuilds only the ListTile when ThemeController changes.
          Consumer<ThemeController>(
            builder: (context, themeCtrl, _) {
              final mode = themeCtrl.themeMode;
              return ListTile(
                leading: AnimatedSwitcher(
                  duration: AppConstants.shortAnimation,
                  transitionBuilder: (child, anim) => RotationTransition(
                    turns: anim,
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: Icon(_themeIcon(mode), key: ValueKey(mode)),
                ),
                title: const Text('Theme'),
                subtitle: Text(_themeLabel(mode)),
                trailing: const Icon(Icons.chevron_right_rounded),
                // context.read in a callback — correct. We don't need to
                // listen here, we just call a method.
                onTap: () => context.read<ThemeController>().toggleTheme(),
              );
            },
          ),
          const Divider(),
          
          ElevatedButton(onPressed: () async {
            await context.read<AuthController>().signOut();
          }, child: Text("Signout")),

          const Divider(),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Recently Viewed', style: theme.textTheme.titleLarge),
          ),

          Consumer<RecentlyViewedController>(
            builder: (context, recentCtrl, _) {
              final recents = recentCtrl.recentlyViewed;
              if (recents.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: StateMessage(
                    icon: Icons.history_rounded,
                    title: 'Nothing here yet',
                    message:
                        'Movies you open will show up here so you can find them again easily.',
                  ),
                );
              }
              return SizedBox(
                height: 280,
                child: StaggeredList(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: recents.length,
                  itemBuilder: (context, index) {
                    final movie = recents[index];
                    final heroTag = 'recent-${movie.imdbId}';
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: MoviePosterCard(
                        movie: movie,
                        heroTag: heroTag,
                        onTap: () => _openDetails(context, movie, heroTag),
                      ),
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: AppConstants.spaceLg),
        ],
      ),
    );
  }
}
