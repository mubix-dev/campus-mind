import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models.dart';
import '../routes.dart';

const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'https://campus-mind-u5cg.onrender.com/api/v1');

class ApiService {
  final _storage = const FlutterSecureStorage();
  final _dio = Dio(
    BaseOptions(
      baseUrl: apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 90),
    ),
  );

  ApiService() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: 'token');
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401 && !error.requestOptions.path.contains('login')) {
            await _storage.delete(key: 'token');
            navigatorKey.currentState?.pushNamedAndRemoveUntil(Routes.login, (route) => false);
          }
          handler.next(error);
        },
      ),
    );
  }

  Future<bool> hasToken() async => await _storage.read(key: 'token') != null;

  Future<void> login(String email, String password) async {
    final res = await _dio.post('/users/login', data: {'email': email, 'password': password});
    await _storage.write(key: 'token', value: res.data['token']);
  }

  Future<void> register(String name, String email, String password) async {
    await _dio.post('/users/register', data: {'name': name, 'email': email, 'password': password});
  }

  Future<void> verifyEmail(String email, String code) async {
    final res = await _dio.post('/users/verify-email', data: {'email': email, 'code': code});
    await _storage.write(key: 'token', value: res.data['token']);
  }

  Future<void> resendCode(String email) => _dio.post('/users/resend-code', data: {'email': email});

  Future<void> forgotPassword(String email) => _dio.post('/users/forgot-password', data: {'email': email});

  Future<void> resetPassword(String email, String code, String password) {
    return _dio.post('/users/reset-password', data: {'email': email, 'code': code, 'password': password});
  }

  Future<User> getMe() async {
    final res = await _dio.get('/users/me');
    return User.fromJson(res.data);
  }

  Future<void> logout() => _storage.delete(key: 'token');

  Future<void> deleteAccount() async {
    await _dio.delete('/users/me');
    await logout();
  }

  Future<User> uploadProfilePic(String filePath) async {
    final ext = filePath.split('.').last.toLowerCase();
    final type = ext == 'png' ? 'png' : (ext == 'webp' ? 'webp' : 'jpeg');

    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, contentType: DioMediaType('image', type)),
    });
    final res = await _dio.put('/users/me/profile-pic', data: form);
    return User.fromJson(res.data);
  }

  Future<User> updateProfile(PersonalDetails details, Map<String, dynamic> goals) async {
    final res = await _dio.put(
      '/users/me',
      data: {'age': details.age, 'gender': details.gender, 'country': details.country, 'goals': goals},
    );
    return User.fromJson(res.data);
  }

  Future<DailyLog> saveDailyLog(Map<String, dynamic> data) async {
    final res = await _dio.post('/daily-logs', data: data);
    final newToken = res.headers.value('x-new-token');
    if (newToken != null) await _storage.write(key: 'token', value: newToken);
    return DailyLog.fromJson(res.data);
  }

  Future<DailyLog> getCoach(int id) async {
    final res = await _dio.post('/daily-logs/$id/coach');
    return DailyLog.fromJson(res.data);
  }

  Future<Map<String, dynamic>> getAdminStats() async {
    final res = await _dio.get('/admin/stats');
    return res.data;
  }

  Future<List<DailyLog>> getDailyLogs() async {
    final res = await _dio.get('/daily-logs', queryParameters: {'days': 365});
    return (res.data as List).map((json) => DailyLog.fromJson(json)).toList();
  }
}

String errorMessage(Object error) {
  if (error is! DioException) return 'Something went wrong. Please try again.';

  if (error.type == DioExceptionType.connectionError || error.type == DioExceptionType.connectionTimeout) {
    return "Can't reach the server. Check your internet connection.";
  }
  if (error.type == DioExceptionType.receiveTimeout) {
    return 'The server is taking too long. Please try again.';
  }
  if (error.response?.statusCode == 429) {
    return 'Too many attempts. Please wait a minute and try again.';
  }

  final data = error.response?.data;
  if (data is Map && data['detail'] is String) return data['detail'];
  if (data is Map && data['detail'] is List) return data['detail'][0]['msg'];
  return 'Something went wrong. Please try again.';
}
