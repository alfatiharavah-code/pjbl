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

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;

    // Android emulator cannot reach the host machine through localhost.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.217.215.142:8000/api';
    }

    return 'http://localhost:8000/api';
  }
}
