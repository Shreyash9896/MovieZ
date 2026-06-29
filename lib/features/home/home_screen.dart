import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:moviez/core/constants/app_constants.dart';
import 'package:moviez/features/home/home_controller.dart';
import 'package:moviez/features/home/widgets/featured_movie_banner.dart';
import 'package:moviez/features/movie_details/movie_details_screen.dart';
import 'package:moviez/core/widgets/movie_carousel_section.dart';
import 'package:moviez/models/movie_model.dart';
import 'package:moviez/services/api_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<HomeController>(
      create: (ctx) => HomeController(api: ctx.read<ApiService>()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  void _openDetails(BuildContext context, Movie movie, String heroTag) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => MovieDetailsScreen(movie: movie, heroTag: heroTag),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<HomeController>();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: ctrl.refresh,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: Theme.of(context).colorScheme.surface,
              pinned: true,
              title: Row(
                children: [
                  Icon(Icons.local_movies_rounded,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  const Text(AppConstants.appName),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: Builder(builder: (context) {
                final featuredTag =
                    'home-featured-${ctrl.featured?.imdbId ?? '0'}';
                return FeaturedMovieBanner(
                  movie: ctrl.featured,
                  heroTag: featuredTag,
                  error: ctrl.featuredError,
                  onRetry: ctrl.retryNowPlaying,
                  onTap: ctrl.featured == null
                      ? null
                      : () => _openDetails(context, ctrl.featured!, featuredTag),
                );
              }),
            ),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const SizedBox(height: AppConstants.spaceSm),
                  MovieCarouselSection(
                    title: 'Now Playing',
                    movies: ctrl.nowPlaying,
                    errorMessage: ctrl.nowPlayingError,
                    onRetry: ctrl.retryNowPlaying,
                    heroTagPrefix: 'home-now-playing',
                    onMovieTap: (m, tag) => _openDetails(context, m, tag),
                  ),
                  MovieCarouselSection(
                    title: 'Popular',
                    movies: ctrl.popular,
                    errorMessage: ctrl.popularError,
                    onRetry: ctrl.retryPopular,
                    heroTagPrefix: 'home-popular',
                    onMovieTap: (m, tag) => _openDetails(context, m, tag),
                  ),
                  MovieCarouselSection(
                    title: 'Top Rated',
                    movies: ctrl.topRated,
                    errorMessage: ctrl.topRatedError,
                    onRetry: ctrl.retryTopRated,
                    heroTagPrefix: 'home-top-rated',
                    onMovieTap: (m, tag) => _openDetails(context, m, tag),
                  ),
                  MovieCarouselSection(
                    title: 'Upcoming',
                    movies: ctrl.upcoming,
                    errorMessage: ctrl.upcomingError,
                    onRetry: ctrl.retryUpcoming,
                    heroTagPrefix: 'home-upcoming',
                    onMovieTap: (m, tag) => _openDetails(context, m, tag),
                  ),
                  const SizedBox(height: AppConstants.spaceXl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
