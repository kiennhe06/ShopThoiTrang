import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';

/// Thrown when an auth operation fails with a user-facing message.
class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Handles authentication against the backend.
///
/// Currently a mock implementation (simulated network delay, token stored
/// in SharedPreferences). Swap the method bodies with real API calls later.
class AuthRepository {
  final SharedPreferences _prefs;

  AuthRepository(this._prefs);

  bool get isLoggedIn => _prefs.getString(PrefKeys.authToken) != null;

  bool get hasSeenOnboarding =>
      _prefs.getBool(PrefKeys.onboardingSeen) ?? false;

  Future<void> markOnboardingSeen() async {
    await _prefs.setBool(PrefKeys.onboardingSeen, true);
  }

  Future<void> login({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    // Mock rule: any password shorter than 6 chars is rejected server-side too
    if (password.length < 6) {
      throw const AuthException('Email hoặc mật khẩu không đúng');
    }
    await _prefs.setString(PrefKeys.authToken, 'mock_token_$email');
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    await _prefs.setString(PrefKeys.authToken, 'mock_token_$email');
  }

  Future<void> sendResetEmail({required String email}) async {
    await Future<void>.delayed(const Duration(seconds: 1));
  }

  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    // Mock rule: OTP "000000" is invalid so the error path can be tested
    if (otp == '000000') {
      throw const AuthException('Mã OTP không hợp lệ');
    }
  }

  Future<void> logout() async {
    await _prefs.remove(PrefKeys.authToken);
  }
}
