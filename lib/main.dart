import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:moviez/services/auth_service.dart';
import 'package:provider/provider.dart';
import 'package:moviez/core/constants/app_constants.dart';
import 'package:moviez/core/controllers/favorites_controller.dart';
import 'package:moviez/core/controllers/recently_viewed_controller.dart';
import 'package:moviez/core/controllers/theme_controller.dart';
import 'package:moviez/core/controllers/watchlist_controller.dart';
import 'package:moviez/core/theme/app_theme.dart';
import 'package:moviez/core/widgets/root_shell.dart';
import 'package:moviez/services/api_service.dart';
import 'package:moviez/services/storage_service.dart';
import 'core/constants/auth_gate.dart';
import 'core/controllers/auth_controller.dart';
import 'firebase_options.dart';

void main() async {
  // Required for async operations before runApp
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase using the generated options
  await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MovieApp());
}

class MovieApp extends StatelessWidget {
  const MovieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(
          create: (_) => AuthService(),
        ),
        ChangeNotifierProvider(
          create: (context) => AuthController(
            authService: context.read<AuthService>(),
          ),
        ),
        Provider<StorageService>(
          create: (_) => StorageService(),
        ),
        Provider<ApiService>(
          create: (_) => ApiService(),
          dispose: (_, service) => service.dispose(),
        ),
        ChangeNotifierProxyProvider<StorageService, ThemeController>(
          create: (ctx) => ThemeController(
            storage: ctx.read<StorageService>(),
          ),
          update: (ctx, storage, previous) => previous ?? ThemeController(
            storage: storage,
          ),
        ),

        ChangeNotifierProxyProvider<StorageService, FavoritesController>(
          create: (ctx) => FavoritesController(
            storage: ctx.read<StorageService>(),
          ),
          update: (ctx, storage, previous) => previous ?? FavoritesController(
            storage: storage,
          ),
        ),

        ChangeNotifierProxyProvider<StorageService, WatchlistController>(
          create: (ctx) => WatchlistController(
            storage: ctx.read<StorageService>(),
          ),
          update: (ctx, storage, previous) => previous ?? WatchlistController(
            storage: storage,
          ),
        ),

        ChangeNotifierProxyProvider<StorageService, RecentlyViewedController>(
          create: (ctx) => RecentlyViewedController(
            storage: ctx.read<StorageService>(),
          ),
          update: (ctx, storage, previous) =>
              previous ?? RecentlyViewedController(storage: storage),
        ),
      ],

      child: Consumer<ThemeController>(
        builder: (context, themeController, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeController.themeMode,
            themeAnimationDuration: AppConstants.mediumAnimation,
            themeAnimationCurve: Curves.easeInOut,
            home: const AuthGate(),          );
        },
      ),
    );
  }
}
