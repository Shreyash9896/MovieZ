import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:moviez/core/constants/app_constants.dart';
import 'package:moviez/models/movie_model.dart';


class StorageService {
  static const _empty = '[]';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  // Generic list helpers

  Future<List<Movie>> _getMovieList(String key) async {
    final prefs = await _prefs;
    final raw = prefs.getString(key) ?? _empty;
    final list = json.decode(raw) as List<dynamic>;
    return list
        .map((e) => Movie.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveMovieList(String key, List<Movie> movies) async {
    final prefs = await _prefs;
    final raw = json.encode(movies.map((m) => m.toJson()).toList());
    await prefs.setString(key, raw);
  }

  // Favorites

  Future<List<Movie>> getFavorites() => _getMovieList(AppConstants.favoritesKey);

  Future<void> saveFavorites(List<Movie> movies) =>
      _saveMovieList(AppConstants.favoritesKey, movies);

  // Watchlist

  Future<List<Movie>> getWatchlist() => _getMovieList(AppConstants.watchlistKey);

  Future<void> saveWatchlist(List<Movie> movies) =>
      _saveMovieList(AppConstants.watchlistKey, movies);

  // Recently viewed

  Future<List<Movie>> getRecentlyViewed() =>
      _getMovieList(AppConstants.recentlyViewedKey);

  Future<void> saveRecentlyViewed(List<Movie> movies) =>
      _saveMovieList(AppConstants.recentlyViewedKey, movies);

  // Theme

  /// Returns the saved theme preference: 'light', 'dark', or 'system'.
  Future<String> getThemeMode() async {
    final prefs = await _prefs;
    return prefs.getString(AppConstants.themeModeKey) ?? 'system';
  }

  Future<void> saveThemeMode(String mode) async {
    final prefs = await _prefs;
    await prefs.setString(AppConstants.themeModeKey, mode);
  }
}
