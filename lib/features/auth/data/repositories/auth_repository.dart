import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers/app_providers.dart';
import '../models/user_model.dart';

/// Thrown when an auth operation fails with a user-facing message.
class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Authenticates against the ShopBanHang backend (Express + MongoDB).
/// The JWT token is stored in SharedPreferences and attached to requests
/// by the Dio interceptor in app_providers.dart.
class AuthRepository {
  final SharedPreferences _prefs;
  final Dio _dio;

  AuthRepository(this._prefs, this._dio);

  bool get isLoggedIn => _prefs.getString(PrefKeys.authToken) != null;

  bool get hasSeenOnboarding =>
      _prefs.getBool(PrefKeys.onboardingSeen) ?? false;

  Future<void> markOnboardingSeen() async {
    await _prefs.setBool(PrefKeys.onboardingSeen, true);
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (e) {
      throw AuthException(friendlyDioMessage(e));
    }
  }

  Future<void> _saveToken(Response<dynamic> response) async {
    final token = response.data['data']['token'] as String;
    await _prefs.setString(PrefKeys.authToken, token);
  }

  Future<void> login({required String email, required String password}) {
    return _guard(() async {
      final response = await _dio.post(
        '/api/auth/login',
        data: {'email': email, 'password': password},
      );
      await _saveToken(response);
    });
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _guard(() async {
      final response = await _dio.post(
        '/api/auth/register',
        data: {'name': name, 'email': email, 'password': password},
      );
      await _saveToken(response);
    });
  }

  Future<void> sendResetEmail({required String email}) {
    return _guard(() async {
      await _dio.post('/api/auth/forgot-password', data: {'email': email});
    });
  }

  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) {
    return _guard(() async {
      await _dio.post(
        '/api/auth/reset-password',
        data: {'email': email, 'otp': otp, 'newPassword': newPassword},
      );
    });
  }

  /// Fetches the currently logged-in user's profile.
  Future<UserModel> getProfile() {
    return _guard(() async {
      final response = await _dio.get('/api/auth/me');
      return UserModel.fromJson(response.data['data'] as Map<String, dynamic>);
    });
  }

  Future<void> logout() async {
    await _prefs.remove(PrefKeys.authToken);
  }
}
