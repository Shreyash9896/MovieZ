import 'package:flutter/material.dart';
import 'package:moviez/core/constants/app_constants.dart';
import 'package:moviez/models/movie_model.dart';
import 'package:moviez/services/storage_service.dart';

class RecentlyViewedController extends ChangeNotifier {
  final StorageService _storage;
  List<Movie> _recentlyViewed = [];
  bool _isLoaded = false;

  RecentlyViewedController({StorageService? storage})
      : _storage = storage ?? StorageService() {
    _load();
  }

  List<Movie> get recentlyViewed => List.unmodifiable(_recentlyViewed);
  bool get isLoaded => _isLoaded;

  Future<void> _load() async {
    _recentlyViewed = await _storage.getRecentlyViewed();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> addRecentlyViewed(Movie movie) async {
    _recentlyViewed.removeWhere((m) => m.imdbId == movie.imdbId);
    _recentlyViewed.insert(0, movie);
    if (_recentlyViewed.length > AppConstants.maxRecentlyViewed) {
      _recentlyViewed =
          _recentlyViewed.sublist(0, AppConstants.maxRecentlyViewed);
    }
    notifyListeners();
    await _storage.saveRecentlyViewed(_recentlyViewed);
  }

  Future<void> clear() async {
    _recentlyViewed = [];
    notifyListeners();
    await _storage.saveRecentlyViewed(_recentlyViewed);
  }
}
