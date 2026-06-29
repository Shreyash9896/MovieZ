import 'package:flutter/material.dart';
import 'package:moviez/core/constants/app_constants.dart';
import 'package:moviez/models/movie_model.dart';
import 'package:moviez/services/api_service.dart';

class HomeController extends ChangeNotifier {
  final ApiService _api;

  HomeController({required ApiService api}) : _api = api {
    loadAll();
  }

  Movie? featured;
  String? featuredError;

  List<Movie>? nowPlaying;
  List<Movie>? popular;
  List<Movie>? topRated;
  List<Movie>? upcoming;

  String? nowPlayingError;
  String? popularError;
  String? topRatedError;
  String? upcomingError;

  bool _isRefreshing = false;
  bool get isRefreshing => _isRefreshing;

  Future<void> loadAll() async {
    await Future.wait([
      _loadSection(
        queries: AppConstants.nowPlayingSearches,
        onSuccess: (movies) {
          nowPlaying = movies;
          nowPlayingError = null;
          if (featured == null && movies.isNotEmpty) {
            featured = movies.first;
            featuredError = null;
          }
        },
        onError: (e) {
          nowPlayingError = e;
          if (featured == null) featuredError = e;
        },
      ),
      _loadSection(
        queries: AppConstants.popularSearches,
        onSuccess: (movies) { popular = movies; popularError = null; },
        onError: (e) { popularError = e; },
      ),
      _loadSection(
        queries: AppConstants.topRatedSearches,
        onSuccess: (movies) { topRated = movies; topRatedError = null; },
        onError: (e) { topRatedError = e; },
      ),
      _loadSection(
        queries: AppConstants.upcomingSearches,
        onSuccess: (movies) { upcoming = movies; upcomingError = null; },
        onError: (e) { upcomingError = e; },
      ),
    ]);
  }

  Future<void> refresh() async {
    _isRefreshing = true;
    notifyListeners();
    await loadAll();
    _isRefreshing = false;
    notifyListeners();
  }

  Future<void> _loadSection({
    required List<String> queries,
    required void Function(List<Movie>) onSuccess,
    required void Function(String) onError,
  }) async {
    try {
      final movies = await _api.getCuratedSection(queries);
      onSuccess(movies);
    } catch (e) {
      onError(e.toString());
    }
    notifyListeners();
  }

  Future<void> retryNowPlaying() async {
    nowPlaying = null;
    nowPlayingError = null;
    notifyListeners();
    await _loadSection(
      queries: AppConstants.nowPlayingSearches,
      onSuccess: (movies) {
        nowPlaying = movies;
        if (featured == null && movies.isNotEmpty) {
          featured = movies.first;
          featuredError = null;
        }
      },
      onError: (e) {
        nowPlayingError = e;
        if (featured == null) featuredError = e;
      },
    );
  }

  Future<void> retryPopular() async {
    popular = null; popularError = null; notifyListeners();
    await _loadSection(
      queries: AppConstants.popularSearches,
      onSuccess: (m) { popular = m; popularError = null; },
      onError: (e) { popularError = e; },
    );
  }

  Future<void> retryTopRated() async {
    topRated = null; topRatedError = null; notifyListeners();
    await _loadSection(
      queries: AppConstants.topRatedSearches,
      onSuccess: (m) { topRated = m; topRatedError = null; },
      onError: (e) { topRatedError = e; },
    );
  }

  Future<void> retryUpcoming() async {
    upcoming = null; upcomingError = null; notifyListeners();
    await _loadSection(
      queries: AppConstants.upcomingSearches,
      onSuccess: (m) { upcoming = m; upcomingError = null; },
      onError: (e) { upcomingError = e; },
    );
  }
}
