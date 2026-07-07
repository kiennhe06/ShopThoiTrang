import 'dart:io';

/// Backend API configuration.
class ApiConstants {
  ApiConstants._();

  /// Android emulator reaches the host machine via 10.0.2.2.
  /// Real device: replace with the computer's LAN IP (e.g. http://192.168.1.x:3000).
  static final String baseUrl = Platform.isAndroid
      ? 'http://10.0.2.2:3000'
      : 'http://localhost:3000';

  /// Backend returns uploaded images as relative paths (/uploads/...).
  static String resolveImageUrl(String url) =>
      url.startsWith('http') ? url : '$baseUrl$url';
}
