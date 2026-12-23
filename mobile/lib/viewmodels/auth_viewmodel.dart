import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../models.dart';
import '../services/api_service.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this.api);
  final ApiService api;

  User? user;
  bool isLoading = false;
  String? error;
  String? unverifiedEmail;

  Future<bool> checkSession() async {
    if (!await api.hasToken()) return false;
    try {
      user = await api.getMe();
      notifyListeners();
      return true;
    } on DioException catch (e) {
      return e.response?.statusCode != 401;
    }
  }

  Future<bool> login(String email, String password) {
    unverifiedEmail = null;
    return _run(() async {
      try {
        await api.login(email.trim(), password);
      } on DioException catch (e) {
        if (e.response?.statusCode == 403) unverifiedEmail = email.trim();
        rethrow;
      }
      user = await api.getMe();
    });
  }

  Future<bool> register(String name, String email, String password) {
    return _run(() => api.register(name.trim(), email.trim(), password));
  }

  Future<bool> verifyEmail(String email, String code) {
    return _run(() async {
      await api.verifyEmail(email, code.trim());
      user = await api.getMe();
    });
  }

  Future<bool> resendCode(String email) => _run(() => api.resendCode(email));

  Future<bool> forgotPassword(String email) => _run(() => api.forgotPassword(email.trim()));

  Future<bool> resetPassword(String email, String code, String password) {
    return _run(() => api.resetPassword(email.trim(), code.trim(), password));
  }

  Future<bool> uploadProfilePic(String filePath) {
    return _run(() async {
      user = await api.uploadProfilePic(filePath);
    });
  }

  Future<bool> updateDetails(PersonalDetails details) {
    return _run(() async {
      user = await api.updateProfile(details, user?.goals ?? {});
    });
  }

  Future<bool> updateGoals(Map<String, num> goals) {
    return _run(() async {
      user = await api.updateProfile(PersonalDetails(user), goals);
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
