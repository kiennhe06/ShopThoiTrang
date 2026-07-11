import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_constants.dart';
import '../constants/app_constants.dart';
import '../router/app_router.dart';

/// Overridden in main() with the real SharedPreferences instance.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Must be overridden in main()');
});

/// Single Dio instance; attaches the JWT token when logged in.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 8),
    ),
  );
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = ref
            .read(sharedPreferencesProvider)
            .getString(PrefKeys.authToken);
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        // Invalid/expired token (e.g. leftover from the old mock auth):
        // sign out and return to login. Auth endpoints are excluded —
        // a wrong password is also a 401 but must stay on the login screen.
        final isAuthCall = error.requestOptions.path.startsWith('/api/auth/');
        if (error.response?.statusCode == 401 && !isAuthCall) {
          ref.read(sharedPreferencesProvider).remove(PrefKeys.authToken);
          appRouter.go(AppRoutes.login);
        }
        handler.next(error);
      },
    ),
  );
  return dio;
});

/// Extracts a user-facing message from an API error response.
String friendlyDioMessage(DioException e) {
  final data = e.response?.data;
  if (data is Map && data['message'] is String) {
    return data['message'] as String;
  }
  return 'Không kết nối được máy chủ, vui lòng thử lại';
}
