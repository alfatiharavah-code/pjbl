import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'api_exception.dart';

/// Thin JSON client for the Laravel API.
///
/// All API responses follow the shape `{ success, message?, data? }`.
class ApiClient {
  ApiClient({String? baseUrl, http.Client? httpClient})
      : baseUrl = baseUrl ?? ApiConfig.baseUrl,
        _http = httpClient ?? http.Client();

  final String baseUrl;
  final http.Client _http;

  /// Sanctum bearer token attached to every authenticated request.
  String? token;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
  }) =>
      _send('GET', path, query: query);

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('POST', path, body: body);

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('PUT', path, body: body);

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('PATCH', path, body: body);

  Future<Map<String, dynamic>> delete(String path) => _send('DELETE', path);

  /// POST a multipart/form-data body (text fields plus files).
  ///
  /// Laravel cannot read multipart bodies on PUT, so updates with files are
  /// sent as POST to routes that accept it.
  Future<Map<String, dynamic>> multipart(
    String path, {
    Map<String, String> fields = const {},
    List<UploadFile> files = const [],
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl$path'))
      ..headers.addAll({
        'Accept': 'application/json',
        if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
      })
      ..fields.addAll(fields)
      ..files.addAll(files.map(
        (f) => http.MultipartFile.fromBytes(f.field, f.bytes, filename: f.filename),
      ));

    // Uploads get more time than regular JSON calls.
    final response = await _guard(() async {
      final streamed = await _http.send(request).timeout(ApiConfig.uploadTimeout);
      return http.Response.fromStream(streamed);
    }, ApiConfig.uploadTimeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(
      queryParameters: query?.map((key, value) => MapEntry(key, '$value')),
    );

    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final response = await _guard(() {
      final request = switch (method) {
        'GET' => _http.get(uri, headers: headers),
        'POST' => _http.post(uri, headers: headers, body: jsonEncode(body ?? {})),
        'PUT' => _http.put(uri, headers: headers, body: jsonEncode(body ?? {})),
        'PATCH' => _http.patch(uri, headers: headers, body: jsonEncode(body ?? {})),
        'DELETE' => _http.delete(uri, headers: headers),
        _ => throw ApiException('Metode HTTP tidak didukung: $method'),
      };
      return request.timeout(ApiConfig.timeout);
    }, ApiConfig.timeout);

    return _decode(response);
  }

  /// Runs a request and turns network failures into readable [ApiException]s.
  Future<http.Response> _guard(Future<http.Response> Function() run, Duration timeout) async {
    try {
      return await run();
    } on TimeoutException {
      throw ApiException(
        'Server tidak merespons dalam ${timeout.inSeconds} detik ($baseUrl). '
        'Pastikan backend Laravel berjalan dan bisa dijangkau dari perangkat ini.',
      );
    } on SocketException {
      throw ApiException(
        'Tidak dapat terhubung ke server ($baseUrl). Pastikan backend Laravel berjalan dan bisa dijangkau dari perangkat ini.',
      );
    } on HttpException {
      throw ApiException('Koneksi ke server terputus. Silakan coba lagi.');
    } on http.ClientException catch (e) {
      throw ApiException('Gagal menghubungi server ($baseUrl): ${e.message}');
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> decoded = const {};
    if (response.body.isNotEmpty) {
      try {
        final json = jsonDecode(response.body);
        if (json is Map<String, dynamic>) decoded = json;
      } on FormatException {
        throw ApiException(
          'Respons server tidak valid (HTTP ${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    throw ApiException(
      decoded['message']?.toString() ?? 'Permintaan gagal (HTTP ${response.statusCode}).',
      statusCode: response.statusCode,
      errors: decoded['errors'] is Map<String, dynamic>
          ? decoded['errors'] as Map<String, dynamic>
          : null,
    );
  }
}

/// A file to send with [ApiClient.multipart].
class UploadFile {
  const UploadFile({required this.field, required this.bytes, required this.filename});

  final String field;
  final List<int> bytes;
  final String filename;
}
