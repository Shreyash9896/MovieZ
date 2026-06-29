import 'package:flutter/material.dart';
import 'package:moviez/models/movie_model.dart';
import 'package:moviez/services/storage_service.dart';

class FavoritesController extends ChangeNotifier {
  final StorageService _storage;
  List<Movie> _favorites = [];
  bool _isLoaded = false;

  FavoritesController({StorageService? storage})
      : _storage = storage ?? StorageService() {
    _load();
  }

  List<Movie> get favorites => List.unmodifiable(_favorites);
  bool get isLoaded => _isLoaded;
  int get count => _favorites.length;

  Future<void> _load() async {
    _favorites = await _storage.getFavorites();
    _isLoaded = true;
    notifyListeners();
  }

  bool isFavorite(String imdbId) =>
      _favorites.any((m) => m.imdbId == imdbId);

  Future<bool> toggleFavorite(Movie movie) async {
    final exists = isFavorite(movie.imdbId);
    if (exists) {
      _favorites.removeWhere((m) => m.imdbId == movie.imdbId);
    } else {
      _favorites.insert(0, movie);
    }
    notifyListeners();
    await _storage.saveFavorites(_favorites);
    return !exists;
  }

  Future<void> removeFavorite(String imdbId) async {
    _favorites.removeWhere((m) => m.imdbId == imdbId);
    notifyListeners();
    await _storage.saveFavorites(_favorites);
  }
}
