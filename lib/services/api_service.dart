import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:moviez/core/constants/app_constants.dart';
import 'package:moviez/models/movie_model.dart';

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);
  @override
  String toString() => message;
}

class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<Map<String, dynamic>> _get(Map<String, String> params) async {
    final uri = Uri.parse(ApiConfig.baseUrl).replace(queryParameters: {
      'apikey': ApiConfig.apiKey,
      ...params,
    });

    try {
      final response =
          await _client.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw ApiException(
          'Server error (${response.statusCode}). Please try again.',
        );
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;

      // OMDB signals errors via {"Response":"False","Error":"..."}
      if (json['Response'] == 'False') {
        final error = json['Error'] as String? ?? 'Unknown error';
        if (error.contains('Invalid API key')) {
          throw const ApiException(
            'Invalid API key. Add your OMDB key in '
            'lib/core/constants/app_constants.dart.',
          );
        }
        throw ApiException(error);
      }

      return json;
    } on http.ClientException {
      throw const ApiException(
        'No connection. Check your internet and try again.',
      );
    } on FormatException {
      throw const ApiException('Unexpected response. Please try again.');
    }
  }

  // ── Search ──────────────────────────────────────────────────────────

  Future<List<Movie>> searchMovies(String query, {int page = 1}) async {
    if (query.trim().isEmpty) return [];
    final json = await _get({
      's': query.trim(),
      'type': 'movie',
      'page': '$page',
    });
    final results = json['Search'] as List<dynamic>? ?? [];
    return results
        .map((e) => Movie.fromSearchJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Detail ──────────────────────────────────────────────────────────

  Future<Movie> getMovieDetail(String imdbId) async {
    final json = await _get({'i': imdbId, 'plot': 'full'});
    return Movie.fromDetailJson(json);
  }

  // ── Curated home sections ───────────────────────────────────────────

  Future<List<Movie>> _safeSearch(String query) async {
    try {
      return await searchMovies(query);
    } catch (_) {
      return [];
    }
  }

  Future<List<Movie>> getCuratedSection(List<String> queries) async {
    final results = await Future.wait(queries.map(_safeSearch));
    final seen = <String>{};
    final merged = <Movie>[];
    for (final list in results) {
      for (final movie in list) {
        if (seen.add(movie.imdbId)) merged.add(movie);
      }
    }
    return merged;
  }

  void dispose() => _client.close();
}
