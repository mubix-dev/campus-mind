import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models.dart';
import '../routes.dart';

/// Backend address: the live server on Render.
/// To use the backend on your laptop: run ./usb_reverse.sh, then
/// flutter run --dart-define=API_BASE_URL=http://localhost:8000/api/v1
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://campus-mind-u5cg.onrender.com/api/v1',
);

/// The ONLY class that talks to the backend. It also keeps the login token.
class ApiService {
  final _storage = const FlutterSecureStorage(); // encrypted storage on the phone
  final _dio = Dio(BaseOptions(
    baseUrl: apiBaseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 90), // Render's free server needs ~1 min to wake up
  ));

  ApiService() {
    _dio.interceptors.add(InterceptorsWrapper(
      // Runs before every request: attach the token.
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'token');
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
      // Runs on every error: if the token expired, go back to Login.
      // (A wrong password on /login is also a 401, so skip that one.)
      onError: (error, handler) async {
        if (error.response?.statusCode == 401 && !error.requestOptions.path.contains('login')) {
          await _storage.delete(key: 'token');
          navigatorKey.currentState?.pushNamedAndRemoveUntil(Routes.login, (route) => false);
        }
        handler.next(error);
      },
    ));
  }

  // ---------------- Users ----------------

  Future<bool> hasToken() async => await _storage.read(key: 'token') != null;

  Future<void> login(String email, String password) async {
    final res = await _dio.post('/users/login', data: {'email': email, 'password': password});
    await _storage.write(key: 'token', value: res.data['token']);
  }

  Future<void> register(String name, String email, String password) async {
    await _dio.post('/users/register', data: {'name': name, 'email': email, 'password': password});
    await login(email, password); // log in straight away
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

  /// The backend saves the photo to Cloudinary and returns the updated user.
  Future<User> uploadProfilePic(String filePath) async {
    // The backend only accepts image types, so tell it which one this is.
    final ext = filePath.split('.').last.toLowerCase();
    final type = ext == 'png' ? 'png' : (ext == 'webp' ? 'webp' : 'jpeg');

    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, contentType: DioMediaType('image', type)),
    });
    final res = await _dio.put('/users/me/profile-pic', data: form);
    return User.fromJson(res.data);
  }

  // ---------------- Assessments (check-ins) ----------------

  /// Sends the 12 answers; the backend's ML model returns the score.
  Future<Assessment> createAssessment(Map<String, dynamic> answers) async {
    final res = await _dio.post('/assessments/predict', data: answers);
    return Assessment.fromJson(res.data);
  }

  /// All check-ins, newest first.
  Future<List<Assessment>> getAssessments() async {
    final res = await _dio.get('/assessments/list');
    return (res.data as List).map((json) => Assessment.fromJson(json)).toList();
  }

  Future<Assessment> getAssessment(int id) async {
    final res = await _dio.get('/assessments/$id');
    return Assessment.fromJson(res.data);
  }

  /// Asks the backend's AI for an insight (saved by the backend after the first time).
  Future<Assessment> analyzeAssessment(int id) async {
    final res = await _dio.post('/assessments/$id/analyze');
    return Assessment.fromJson(res.data);
  }
}

/// Turns any error into a short message a student can understand.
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

  // FastAPI errors look like {"detail": "message"} or {"detail": [{"msg": "message"}]}
  final data = error.response?.data;
  if (data is Map && data['detail'] is String) return data['detail'];
  if (data is Map && data['detail'] is List) return data['detail'][0]['msg'];
  return 'Something went wrong. Please try again.';
}
