import '../core/api/api_client.dart';
import '../core/api/api_parsing.dart';
import '../models/team_invitation_model.dart';
import '../models/team_request_model.dart';

/// Join requests (mahasiswa -> ketua) and invitations (ketua -> mahasiswa).
class RecruitmentService {
  RecruitmentService({required this.api});

  final ApiClient api;

  Future<void> sendJoinRequest({
    required String teamId,
    required String role,
    required String message,
  }) async {
    await api.post('/teams/$teamId/join-requests', body: {
      'role_applied': role,
      'message': message,
    });
  }

  Future<List<TeamRequestModel>> fetchTeamRequests(String teamId) async {
    final response = await api.get('/teams/$teamId/join-requests');
    return parseDataList(response, TeamRequestModel.fromApiJson);
  }

  /// Requests addressed to every team the current user leads.
  Future<List<TeamRequestModel>> fetchRequestsForMyTeams() async {
    final response = await api.get('/my/team-requests');
    return parseDataList(response, TeamRequestModel.fromApiJson);
  }

  Future<String> respondToRequest(String requestId, {required bool accept}) async {
    final response = await api.post('/join-requests/$requestId/respond', body: {
      'action': accept ? 'accept' : 'reject',
    });
    return response['message']?.toString() ?? '';
  }

  Future<String> inviteStudent({
    required String teamId,
    required String userId,
    required String role,
    required String message,
  }) async {
    final response = await api.post('/teams/$teamId/invitations', body: {
      'user_id': int.tryParse(userId) ?? userId,
      'role_offered': role,
      'message': message,
    });
    return response['message']?.toString() ?? '';
  }

  Future<List<TeamInvitationModel>> fetchMyInvitations() async {
    final response = await api.get('/my/invitations');
    return parseDataList(response, TeamInvitationModel.fromApiJson);
  }

  Future<String> respondToInvitation(String invitationId, {required bool accept}) async {
    final response = await api.post('/invitations/$invitationId/respond', body: {
      'action': accept ? 'accept' : 'reject',
    });
    return response['message']?.toString() ?? '';
  }
}
