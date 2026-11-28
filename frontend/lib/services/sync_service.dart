import '../core/api/api_client.dart';

/// Reads the per-dataset change fingerprints from `GET /sync`.
class SyncService {
  SyncService({required this.api});

  final ApiClient api;

  Future<Map<String, String>> fetchVersions() async {
    final response = await api.get('/sync');
    final data = response['data'];
    if (data is! Map) return const {};
    return data.map((key, value) => MapEntry(key.toString(), value.toString()));
  }
}
