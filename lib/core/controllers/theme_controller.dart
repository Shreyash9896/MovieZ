import 'package:flutter/material.dart';
import 'package:moviez/services/storage_service.dart';

/// Manages the app's theme mode (light / dark / system) and persists the
/// user's choice using [StorageService].
class ThemeController extends ChangeNotifier {
  final StorageService _storage;

  ThemeMode _themeMode = ThemeMode.system;
  bool _isLoaded = false;

  ThemeController({StorageService? storage})
      : _storage = storage ?? StorageService() {
    _load();
  }

  ThemeMode get themeMode => _themeMode;
  bool get isLoaded => _isLoaded;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> _load() async {
    final saved = await _storage.getThemeMode();
    _themeMode = _modeFromString(saved);
    _isLoaded = true;
    notifyListeners();
  }

  /// Cycles between light, dark, and system theme modes.
  Future<void> toggleTheme() async {
    switch (_themeMode) {
      case ThemeMode.system:
        _themeMode = ThemeMode.light;
        break;
      case ThemeMode.light:
        _themeMode = ThemeMode.dark;
        break;
      case ThemeMode.dark:
        _themeMode = ThemeMode.system;
        break;
    }
    notifyListeners();
    await _storage.saveThemeMode(_modeToString(_themeMode));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _storage.saveThemeMode(_modeToString(mode));
  }

  ThemeMode _modeFromString(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String _modeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}
