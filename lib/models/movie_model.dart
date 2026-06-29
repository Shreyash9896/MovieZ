import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

/// A movie as returned by the OMDB API.
///
/// OMDB has two response shapes:
///   • Search results (`?s=`) return a lean `OmdbSearchResult` (imdbID, Title,
///     Year, Poster, Type).
///   • Detail responses (`?i=`) return a rich `OmdbDetail` object with plot,
///     rating, runtime, genres, etc.
///
/// This [Movie] class is a unified model that works for both. Fields missing
/// in search results are simply null until a detail fetch fills them in.
class Movie extends Equatable {
  final String imdbId;       // e.g. "tt0111161" — primary key
  final String title;
  final String? year;
  final String? posterUrl;   // direct URL from OMDB, already fully qualified
  final double? imdbRating;  // 0–10
  final int? imdbVotes;
  final String? plot;
  final String? genre;       // comma-separated string e.g. "Drama, Crime"
  final String? director;
  final String? actors;
  final String? runtime;     // e.g. "142 min"
  final String? rated;       // e.g. "PG-13"
  final String? released;    // e.g. "14 Oct 1994"
  final String? language;
  final String? country;
  final String? awards;
  final String? metascore;
  final String? type;        // "movie" | "series" | "episode"
  final List<Rating> ratings;

  const Movie({
    required this.imdbId,
    required this.title,
    this.year,
    this.posterUrl,
    this.imdbRating,
    this.imdbVotes,
    this.plot,
    this.genre,
    this.director,
    this.actors,
    this.runtime,
    this.rated,
    this.released,
    this.language,
    this.country,
    this.awards,
    this.metascore,
    this.type,
    this.ratings = const [],
  });

  // ── Factories ─────────────────────────────────────────────────────────

  /// Parse a lean search-result item (`?s=` response).
  factory Movie.fromSearchJson(Map<String, dynamic> json) {
    return Movie(
      imdbId: json['imdbID'] as String? ?? '',
      title: json['Title'] as String? ?? 'Untitled',
      year: json['Year'] as String?,
      posterUrl: _sanitizePoster(json['Poster'] as String?),
      type: json['Type'] as String?,
    );
  }

  /// Parse a full detail response (`?i=` response).
  factory Movie.fromDetailJson(Map<String, dynamic> json) {
    return Movie(
      imdbId: json['imdbID'] as String? ?? '',
      title: json['Title'] as String? ?? 'Untitled',
      year: json['Year'] as String?,
      posterUrl: _sanitizePoster(json['Poster'] as String?),
      imdbRating: _parseDouble(json['imdbRating']),
      imdbVotes: _parseInt(
        (json['imdbVotes'] as String?)?.replaceAll(',', ''),
      ),
      plot: _na(json['Plot']),
      genre: _na(json['Genre']),
      director: _na(json['Director']),
      actors: _na(json['Actors']),
      runtime: _na(json['Runtime']),
      rated: _na(json['Rated']),
      released: _na(json['Released']),
      language: _na(json['Language']),
      country: _na(json['Country']),
      awards: _na(json['Awards']),
      metascore: _na(json['Metascore']),
      type: json['Type'] as String?,
      ratings: (json['Ratings'] as List<dynamic>?)
              ?.map((e) => Rating.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'imdbID': imdbId,
        'Title': title,
        'Year': year,
        'Poster': posterUrl,
        'imdbRating': imdbRating?.toString(),
        'imdbVotes': imdbVotes?.toString(),
        'Plot': plot,
        'Genre': genre,
        'Director': director,
        'Actors': actors,
        'Runtime': runtime,
        'Rated': rated,
        'Released': released,
        'Language': language,
        'Country': country,
        'Awards': awards,
        'Metascore': metascore,
        'Type': type,
        'Ratings': ratings.map((r) => r.toJson()).toList(),
      };

  factory Movie.fromJson(Map<String, dynamic> json) {
    // Detect shape: detail responses have 'Plot'; search items don't.
    if (json.containsKey('Plot')) return Movie.fromDetailJson(json);
    return Movie.fromSearchJson(json);
  }

  // ── Computed helpers ──────────────────────────────────────────────────

  /// IMDB rating formatted as "8.5", or "N/A".
  String get formattedRating =>
      imdbRating != null ? imdbRating!.toStringAsFixed(1) : 'N/A';

  /// Release year (first 4 chars of [year]).
  String? get releaseYear {
    if (year == null || year!.isEmpty) return null;
    return year!.length >= 4 ? year!.substring(0, 4) : year;
  }

  /// Formatted release date using intl, e.g. "Oct 14, 1994".
  String? get formattedReleaseDate {
    if (released == null || released!.isEmpty) return null;
    final parsed = DateTime.tryParse(released!);
    if (parsed != null) return DateFormat.yMMMd().format(parsed);
    return released; // return raw string if unparseable (e.g. "14 Oct 1994")
  }

  /// Genre list split from the comma-separated [genre] string.
  List<String> get genreList {
    if (genre == null || genre!.isEmpty) return const [];
    return genre!.split(',').map((g) => g.trim()).toList();
  }

  // ── Privates ──────────────────────────────────────────────────────────

  static String? _sanitizePoster(String? url) {
    if (url == null || url == 'N/A' || url.isEmpty) return null;
    return url;
  }

  static String? _na(dynamic value) {
    if (value == null) return null;
    final s = value as String;
    return (s == 'N/A' || s.isEmpty) ? null : s;
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    final s = value as String;
    return (s == 'N/A') ? null : double.tryParse(s);
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    final s = value is String ? value : value.toString();
    return (s == 'N/A') ? null : int.tryParse(s);
  }

  Movie copyWith({
    String? imdbId,
    String? title,
    String? year,
    String? posterUrl,
    double? imdbRating,
    int? imdbVotes,
    String? plot,
    String? genre,
    String? director,
    String? actors,
    String? runtime,
    String? rated,
    String? released,
    String? language,
    String? country,
    String? awards,
    String? metascore,
    String? type,
    List<Rating>? ratings,
  }) =>
      Movie(
        imdbId: imdbId ?? this.imdbId,
        title: title ?? this.title,
        year: year ?? this.year,
        posterUrl: posterUrl ?? this.posterUrl,
        imdbRating: imdbRating ?? this.imdbRating,
        imdbVotes: imdbVotes ?? this.imdbVotes,
        plot: plot ?? this.plot,
        genre: genre ?? this.genre,
        director: director ?? this.director,
        actors: actors ?? this.actors,
        runtime: runtime ?? this.runtime,
        rated: rated ?? this.rated,
        released: released ?? this.released,
        language: language ?? this.language,
        country: country ?? this.country,
        awards: awards ?? this.awards,
        metascore: metascore ?? this.metascore,
        type: type ?? this.type,
        ratings: ratings ?? this.ratings,
      );

  @override
  List<Object?> get props => [imdbId];
}

/// A single rating entry, e.g. {Source: "Rotten Tomatoes", Value: "91%"}.
class Rating extends Equatable {
  final String source;
  final String value;

  const Rating({required this.source, required this.value});

  factory Rating.fromJson(Map<String, dynamic> json) => Rating(
        source: json['Source'] as String? ?? '',
        value: json['Value'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {'Source': source, 'Value': value};

  @override
  List<Object?> get props => [source];
}
