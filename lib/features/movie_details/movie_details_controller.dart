import 'package:flutter/material.dart';
import 'package:moviez/models/movie_model.dart';
import 'package:moviez/services/api_service.dart';

class MovieDetailsController extends ChangeNotifier {
  final ApiService _api;
  final String imdbId;

  MovieDetailsController({required ApiService api, required this.imdbId})
      : _api = api {
    _load();
  }

  Movie? detail;
  List<Movie>? similar;
  String? error;
  bool isLoading = true;

  Future<void> _load() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final movie = await _api.getMovieDetail(imdbId);
      detail = movie;
      notifyListeners();

      final primaryGenre =
          movie.genreList.isNotEmpty ? movie.genreList.first : movie.title;
      final similarResults = await _api.searchMovies(primaryGenre);
      similar = similarResults.where((m) => m.imdbId != imdbId).toList();
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retry() => _load();
}
