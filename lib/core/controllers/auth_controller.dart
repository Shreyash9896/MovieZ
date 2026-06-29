import 'package:flutter/material.dart';
import 'package:moviez/services/auth_service.dart';

class AuthController extends ChangeNotifier {
  final AuthService _authService;

  AuthController({required AuthService authService})
      : _authService = authService;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<String?> signUp({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);

      await _authService.signUp(
        email: email,
        password: password,
      );

      return null; // success
    } catch (e) {
      return e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);

      await _authService.signIn(
        email: email,
        password: password,
      );

      return null; // success
    } catch (e) {
      return e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> signOut() async {
    try {
      _setLoading(true);

      await _authService.signOut();

      return null;
    } catch (e) {
      return e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> resetPassword(String email) async {
    try {
      _setLoading(true);

      await _authService.resetPassword(
        email: email,
      );

      return null;
    } catch (e) {
      return e.toString();
    } finally {
      _setLoading(false);
    }
  }
}