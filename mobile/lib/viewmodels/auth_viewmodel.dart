import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../models.dart';
import '../services/api_service.dart';

/// Everything about the logged-in user: login, register, profile, logout.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this.api);
  final ApiService api;

  User? user;
  bool isLoading = false;
  String? error;

  /// Splash screen: true → go to Home, false → go to Login.
  Future<bool> checkSession() async {
    if (!await api.hasToken()) return false;
    try {
      user = await api.getMe();
      notifyListeners();
      return true;
    } on DioException catch (e) {
      // 401 = token expired. Any other error (e.g. no internet): let them in anyway.
      return e.response?.statusCode != 401;
    }
  }

  Future<bool> login(String email, String password) {
    return _run(() async {
      await api.login(email.trim(), password);
      user = await api.getMe();
    });
  }

  Future<bool> register(String name, String email, String password) {
    return _run(() async {
      await api.register(name.trim(), email.trim(), password);
      user = await api.getMe();
    });
  }

  Future<bool> uploadProfilePic(String filePath) {
    return _run(() async {
      user = await api.uploadProfilePic(filePath);
    });
  }

  Future<bool> deleteAccount() {
    return _run(() async {
      await api.deleteAccount();
      user = null;
    });
  }

  Future<void> refreshUser() async {
    try {
      user = await api.getMe();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> logout() async {
    await api.logout();
    user = null;
    notifyListeners();
  }

  /// Shows a spinner while [action] runs and saves a friendly error if it fails.
  /// Returns true if it worked.
  Future<bool> _run(Future<void> Function() action) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (e) {
      error = errorMessage(e);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
