import 'dart:async';
import 'package:flutter/material.dart';
import 'package:moviez/models/movie_model.dart';
import 'package:moviez/services/api_service.dart';

enum SearchStatus { idle, loading, success, error, empty }

/// Debounced movie search backed by the OMDB search endpoint.
class MovieSearchController extends ChangeNotifier {
  final ApiService _api;
  Timer? _debounce;

  MovieSearchController({required ApiService api}) : _api = api;

  String query = '';
  List<Movie> results = [];
  SearchStatus status = SearchStatus.idle;
  String? errorMessage;

  void onQueryChanged(String value) {
    query = value;
    _debounce?.cancel();

    if (value.trim().isEmpty) {
      status = SearchStatus.idle;
      results = [];
      notifyListeners();
      return;
    }

    status = SearchStatus.loading;
    notifyListeners();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      _performSearch(value);
    });
  }

  Future<void> _performSearch(String value) async {
    try {
      final movies = await _api.searchMovies(value);
      if (value != query) return;
      results = movies;
      status = movies.isEmpty ? SearchStatus.empty : SearchStatus.success;
      errorMessage = null;
    } catch (e) {
      if (value != query) return;
      // OMDB returns "Movie not found!" as a 200 with Response:False —
      // treat that specifically as empty rather than an error.
      final msg = e.toString();
      if (msg.contains('not found') || msg.contains('too many')) {
        results = [];
        status = SearchStatus.empty;
        errorMessage = null;
      } else {
        status = SearchStatus.error;
        errorMessage = msg;
      }
    }
    notifyListeners();
  }

  void retry() {
    if (query.trim().isEmpty) return;
    status = SearchStatus.loading;
    notifyListeners();
    _performSearch(query);
  }

  void clear() {
    _debounce?.cancel();
    query = '';
    results = [];
    status = SearchStatus.idle;
    errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
