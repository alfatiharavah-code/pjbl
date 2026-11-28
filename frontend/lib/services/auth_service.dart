import 'dart:async';

import '../core/api/api_client.dart';
import '../core/api/api_exception.dart';
import '../core/api/token_storage.dart';
import '../models/user_model.dart';
import 'session_store.dart';

/// Result of matching an NPM against the official TRPL student master data.
class StudentVerification {
  final String npm;
  final String nama;
  final String angkatan;
  final String kelas;
  final String status;

  StudentVerification({
    required this.npm,
    required this.nama,
    required this.angkatan,
    required this.kelas,
    required this.status,
  });

  factory StudentVerification.fromJson(Map<String, dynamic> json) {
    return StudentVerification(
      npm: json['npm']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      angkatan: json['angkatan']?.toString() ?? '',
      kelas: json['kelas']?.toString() ?? '',
      status: json['status']?.toString() ?? 'active',
    );
  }
}

/// Bridges the Flutter app with the Laravel authentication endpoints and
/// keeps the in-app [SessionStore] in sync.
///
/// The mobile app is for students only; admin accounts must use the
/// Laravel web portal.
class AuthService {
  AuthService({
    required this.session,
    required this.api,
    required this.storage,
  });

  static const String adminRejectedMessage =
      'Akun admin tidak dapat digunakan di aplikasi mahasiswa. Silakan masuk melalui portal web admin.';

  final SessionStore session;
  final ApiClient api;
  final TokenStorage storage;

  /// Tries to restore a session using the stored Sanctum token.
  ///
  /// Returns `null` when there is no token, the token is invalid, or the
  /// server cannot be reached (the app then falls back to onboarding).
  Future<UserModel?> restoreSession() async {
    final token = await storage.read();
    if (token == null || token.isEmpty) return null;

    api.token = token;
    try {
      final response = await api.get('/auth/me');
      final user = _extractUser(response);
      if (user.isAdmin) {
        logout();
        return null;
      }
      session.setCurrentUser(user);
      return user;
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await storage.clear();
        api.token = null;
      }
      return null;
    }
  }

  Future<StudentVerification> verifyNpm(String npm) async {
    final response = await api.post('/auth/verify-npm', body: {'npm': npm.trim()});
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException('Data mahasiswa tidak ditemukan.');
    }
    return StudentVerification.fromJson(data);
  }

  Future<UserModel> register({
    required String npm,
    required String nama,
    required String email,
    required String password,
    required String angkatan,
    required String kelas,
  }) async {
    final response = await api.post('/auth/register', body: {
      'npm': npm.trim(),
      'name': nama.trim(),
      'email': email.trim(),
      'password': password,
      'angkatan': angkatan,
      'kelas': kelas,
    });

    return _persistSession(response);
  }

  Future<UserModel> login(String emailOrNpm, String password) async {
    final response = await api.post('/auth/login', body: {
      'login': emailOrNpm.trim(),
      'password': password,
    });

    return _persistSession(response);
  }

  Future<void> forgotPassword(String email) async {
    await api.post('/auth/forgot-password', body: {'email': email.trim()});
  }

  /// Clears the local session immediately and revokes the token in background.
  void logout() {
    final hadToken = api.token != null && api.token!.isNotEmpty;

    // Fire the revoke request first: the async call captures the bearer
    // header synchronously before we clear the in-memory token.
    if (hadToken) {
      unawaited(
        api.post('/auth/logout').catchError((_) => <String, dynamic>{}),
      );
    }

    api.token = null;
    session.setCurrentUser(null);
    unawaited(storage.clear());
  }

  UserModel _persistSession(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException('Respons autentikasi tidak valid.');
    }

    final token = data['token']?.toString();
    if (token == null || token.isEmpty) {
      throw ApiException('Token autentikasi tidak ditemukan pada respons server.');
    }

    final user = _extractUser(response);

    api.token = token;

    if (user.isAdmin) {
      // Revoke the freshly issued token and refuse the session.
      logout();
      throw ApiException(adminRejectedMessage, statusCode: 403);
    }

    unawaited(storage.write(token));
    session.setCurrentUser(user);

    return user;
  }

  UserModel _extractUser(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException('Data pengguna tidak ditemukan pada respons server.');
    }

    final rawUser = data['user'];
    if (rawUser is! Map<String, dynamic>) {
      throw ApiException('Data pengguna tidak ditemukan pada respons server.');
    }

    return UserModel.fromApiJson(rawUser);
  }
}
