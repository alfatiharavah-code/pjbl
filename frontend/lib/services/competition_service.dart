import '../core/api/api_client.dart';
import '../core/api/api_exception.dart';
import '../models/competition_model.dart';
import 'session_store.dart';

/// Data access for the competition (lomba) domain.
///
/// Creating and editing competitions is done by admins in the web portal.
class CompetitionService {
  CompetitionService({required this.api, required this.session});

  final ApiClient api;
  final SessionStore session;

  Future<List<CompetitionModel>> fetchAll({
    String? search,
    String? category,
    String? level,
    String? status,
  }) async {
    final query = <String, dynamic>{};

    if (search != null && search.trim().isNotEmpty) query['search'] = search.trim();
    if (category != null && category != 'Semua') query['category'] = category;
    if (level != null && level != 'Semua') query['level'] = level;
    if (status != null && status != 'Semua') query['status'] = status;

    final response = await api.get('/competitions', query: query);
    return _parseList(response);
  }

  Future<CompetitionModel> fetchOne(String competitionId) async {
    final response = await api.get('/competitions/$competitionId');
    return _parseItem(response);
  }

  /// Category names managed by admins (`GET /categories`), in display order.
  Future<List<String>> fetchCategories() async {
    final response = await api.get('/categories');
    final data = response['data'];
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((c) => c['name']?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .toList();
  }

  Future<List<CompetitionModel>> fetchBookmarks() async {
    final response = await api.get('/user/bookmarks');
    return _parseList(response);
  }

  /// Toggles the bookmark and keeps the local session user in sync.
  Future<bool> toggleBookmark(String competitionId) async {
    final response = await api.post('/competitions/$competitionId/bookmark');

    final rawIds = response['bookmarked_ids'];
    if (rawIds is List) {
      final user = session.currentUser;
      if (user != null) {
        session.setCurrentUser(user.copyWith(
          bookmarkedCompetitionIds: rawIds.map((id) => id.toString()).toList(),
        ));
      }
    }

    return response['is_bookmarked'] == true;
  }

  List<CompetitionModel> _parseList(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is! List) return const [];

    return data
        .whereType<Map>()
        .map((item) => CompetitionModel.fromApiJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  CompetitionModel _parseItem(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is! Map) {
      throw ApiException('Data kompetisi tidak ditemukan pada respons server.');
    }

    return CompetitionModel.fromApiJson(Map<String, dynamic>.from(data));
  }
}
