import 'package:flutter/foundation.dart';

/// Central configuration for the Laravel API.
///
/// Override the base URL at build/run time with:
/// `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api`
class ApiConfig {
  ApiConfig._();

  static const String _override = String.fromEnvironment('API_BASE_URL');

  /// Requests that get no answer within this time fail with a clear message
  /// instead of leaving a loading spinner forever.
  static const Duration timeout = Duration(seconds: 15);

  /// File uploads (certificates) can take longer on slow connections.
  static const Duration uploadTimeout = Duration(seconds: 60);

  /// Server produksi, dipakai otomatis oleh build release (`flutter build apk`).
  static const String productionUrl = 'https://skilllink.biz.id/api';

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;

    if (kReleaseMode) return productionUrl;

    // Android emulator cannot reach the host machine through localhost.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://192.168.18.65:8000/api';
    }

    return 'http://localhost:8000/api';
  }

  /// Turns a root-relative path from the backend (e.g. `/storage/avatars/x.jpg`)
  /// into a full URL on the same host as the API. Absolute URLs pass through.
  static String? resolveUrl(String? url) {
    if (url == null || url.trim().isEmpty) return null;
    final value = url.trim();
    if (value.startsWith('http://') || value.startsWith('https://')) return value;

    final api = Uri.parse(baseUrl);
    final origin = '${api.scheme}://${api.authority}';
    return value.startsWith('/') ? '$origin$value' : '$origin/$value';
  }
}
