import '../core/api/api_client.dart';
import '../core/api/api_parsing.dart';
import '../models/team_model.dart';

/// Teams (tim lomba) endpoints.
class TeamService {
  TeamService({required this.api});

  final ApiClient api;

  Future<List<TeamModel>> fetchAll({String? search, String? status, String? competitionId}) async {
    final response = await api.get('/teams', query: {
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (status != null && status != 'Semua') 'status': status,
      if (competitionId != null) 'competition_id': competitionId,
    });
    return parseDataList(response, TeamModel.fromApiJson);
  }

  Future<TeamModel> fetchOne(String teamId) async {
    final response = await api.get('/teams/$teamId');
    return parseDataItem(response, TeamModel.fromApiJson, notFoundMessage: 'Tim tidak ditemukan.');
  }

  Future<List<TeamModel>> fetchMine() async {
    final response = await api.get('/my-teams');
    return parseDataList(response, TeamModel.fromApiJson);
  }

  Future<TeamModel> create(TeamModel team) async {
    final response = await api.post('/teams', body: team.toApiPayload());
    return parseDataItem(response, TeamModel.fromApiJson);
  }

  Future<TeamModel> update(TeamModel team) async {
    final response = await api.put('/teams/${team.teamId}', body: team.toApiPayload());
    return parseDataItem(response, TeamModel.fromApiJson);
  }

  Future<TeamModel> updateStatus(String teamId, String status) async {
    final response = await api.put('/teams/$teamId', body: {'status': status});
    return parseDataItem(response, TeamModel.fromApiJson);
  }

  Future<void> delete(String teamId) async {
    await api.delete('/teams/$teamId');
  }

  Future<void> leave(String teamId) async {
    await api.post('/teams/$teamId/leave');
  }

  Future<void> removeMember(String teamId, String userId) async {
    await api.delete('/teams/$teamId/members/$userId');
  }
}
