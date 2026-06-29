
class ApiConfig {
  ApiConfig._();

  static const String apiKey = '465102a5';

  static const String baseUrl = 'https://www.omdbapi.com';

  static const String posterPlaceholder =
      'https://via.placeholder.com/300x445?text=No+Poster';
}

class AppConstants {
  AppConstants._();

  static const String appName = 'MovieZ';

  // Storage keys
  static const String favoritesKey = 'favorite_movies';
  static const String watchlistKey = 'watchlist_movies';
  static const String recentlyViewedKey = 'recently_viewed_movies';
  static const String themeModeKey = 'theme_mode';

  static const int maxRecentlyViewed = 15;

  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);

  // Spacing scale
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 16;
  static const double spaceLg = 24;
  static const double spaceXl = 32;

  static const double radiusSm = 8;
  static const double radiusMd = 14;
  static const double radiusLg = 20;

  static const List<String> nowPlayingSearches = [
    'Spider-Man', 'Avatar', 'Batman', 'Mission Impossible', 'Fast',
  ];
  static const List<String> popularSearches = [
    'Marvel', 'Action', 'Thriller', 'Comedy', 'Drama',
  ];
  static const List<String> topRatedSearches = [
    'Inception', 'Interstellar', 'Godfather', 'Shawshank', 'Pulp Fiction',
  ];
  static const List<String> upcomingSearches = [
    'Adventure', 'Sci-Fi', 'Horror', 'Romance', 'Animation',
  ];
}
