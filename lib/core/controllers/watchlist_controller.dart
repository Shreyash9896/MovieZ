import 'package:flutter/material.dart';
import 'package:moviez/models/movie_model.dart';
import 'package:moviez/services/storage_service.dart';

class WatchlistController extends ChangeNotifier {
  final StorageService _storage;
  List<Movie> _watchlist = [];
  bool _isLoaded = false;

  WatchlistController({StorageService? storage})
      : _storage = storage ?? StorageService() {
    _load();
  }

  List<Movie> get watchlist => List.unmodifiable(_watchlist);
  bool get isLoaded => _isLoaded;
  int get count => _watchlist.length;

  Future<void> _load() async {
    _watchlist = await _storage.getWatchlist();
    _isLoaded = true;
    notifyListeners();
  }

  bool isInWatchlist(String imdbId) =>
      _watchlist.any((m) => m.imdbId == imdbId);

  Future<bool> toggleWatchlist(Movie movie) async {
    final exists = isInWatchlist(movie.imdbId);
    if (exists) {
      _watchlist.removeWhere((m) => m.imdbId == movie.imdbId);
    } else {
      _watchlist.insert(0, movie);
    }
    notifyListeners();
    await _storage.saveWatchlist(_watchlist);
    return !exists;
  }

  Future<void> removeFromWatchlist(String imdbId) async {
    _watchlist.removeWhere((m) => m.imdbId == imdbId);
    notifyListeners();
    await _storage.saveWatchlist(_watchlist);
  }
}
