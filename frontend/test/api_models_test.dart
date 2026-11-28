import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skull_link/core/api/api_client.dart';
import 'package:skull_link/core/api/token_storage.dart';
import 'package:skull_link/core/constants/app_constants.dart';
import 'package:skull_link/models/notification_model.dart';
import 'package:skull_link/models/team_invitation_model.dart';
import 'package:skull_link/models/team_model.dart';
import 'package:skull_link/models/team_request_model.dart';
import 'package:skull_link/services/auth_service.dart';
import 'package:skull_link/services/session_store.dart';
import 'package:skull_link/services/team_service.dart';

void main() {
  final apiTeam = {
    'id': 3,
    'leader_id': 1,
    'competition_id': 7,
    'competition_name': null,
    'category': 'Software Development',
    'name': 'Garuda Dev TRPL',
    'description': 'Deteksi hama padi.',
    'target_goal': 'Juara 1',
    'project_concept': 'Computer vision',
    'max_members': 3,
    'roles_needed': ['UI/UX Designer'],
    'skills_needed': ['Figma'],
    'registration_deadline': '2026-12-20T00:00:00.000000Z',
    'status': 'Mencari anggota',
    'created_at': '2026-11-20T10:00:00.000000Z',
    'leader': {'id': 1, 'name': 'Budi Santoso'},
    'competition': {'id': 7, 'title': 'GEMASTIK 2026', 'category': 'Software Development'},
    'members': [
      {'user_id': 1, 'role': 'Ketua Tim', 'user': {'id': 1, 'name': 'Budi Santoso', 'npm': '2215061001'}},
      {'user_id': 4, 'role': 'Backend Developer', 'user': {'id': 4, 'name': 'Fajar', 'npm': '2215061003'}},
    ],
  };

  group('TeamModel.fromApiJson', () {
    test('maps members, leader and competition', () {
      final team = TeamModel.fromApiJson(apiTeam);

      expect(team.teamId, '3');
      expect(team.namaTim, 'Garuda Dev TRPL');
      expect(team.namaLomba, 'GEMASTIK 2026');
      expect(team.ownerId, '1');
      expect(team.ownerName, 'Budi Santoso');
      expect(team.memberIds, ['1', '4']);
      expect(team.isMember('4'), isTrue);
      expect(team.roleOf('4'), 'Backend Developer');
      expect(team.neededMembersCount, 1);
      expect(team.isRecruiting, isTrue);
    });

    test('toApiPayload sends numeric competition id and date-only deadline', () {
      final payload = TeamModel.fromApiJson(apiTeam).toApiPayload();

      expect(payload['competition_id'], 7);
      expect(payload['registration_deadline'], '2026-12-20');
      expect(payload['category'], 'Software Development');
    });

    test('closed teams are not recruiting', () {
      final team = TeamModel.fromApiJson({...apiTeam, 'status': 'Tidak menerima anggota lagi'});
      expect(team.isRecruiting, isFalse);
    });
  });

  test('NotificationModel maps Laravel types and related ids', () {
    final notif = NotificationModel.fromApiJson({
      'id': 10,
      'user_id': 1,
      'title': 'Pengajuan Bergabung Baru',
      'body': '...',
      'type': 'team_request',
      'is_read': false,
      'data': {'team_id': 3, 'request_id': 5},
      'created_at': '2026-11-20T10:00:00.000000Z',
    });

    expect(notif.type, AppConstants.notifJoinRequest);
    expect(notif.relatedId, '3');
    expect(notif.isRead, isFalse);

    final broadcast = NotificationModel.fromApiJson({'id': 1, 'type': 'broadcast', 'data': null});
    expect(broadcast.type, AppConstants.notifAdminAnnouncement);
    expect(broadcast.relatedId, isNull);
  });

  test('TeamRequestModel and TeamInvitationModel read nested relations', () {
    final request = TeamRequestModel.fromApiJson({
      'id': 5,
      'team_id': 3,
      'user_id': 9,
      'role_applied': 'Backend Developer',
      'message': 'Saya siap',
      'status': 'pending',
      'created_at': '2026-11-20T10:00:00.000000Z',
      'user': {'id': 9, 'name': 'Siti', 'npm': '2215061002', 'angkatan': '2022'},
      'team': {'id': 3, 'name': 'Garuda', 'leader_id': 1},
    });

    expect(request.userName, 'Siti');
    expect(request.teamName, 'Garuda');
    expect(request.ownerId, '1');
    expect(request.applicant?.npm, '2215061002');
    expect(request.isPending, isTrue);

    final invitation = TeamInvitationModel.fromApiJson({
      'id': 2,
      'team_id': 3,
      'user_id': 9,
      'invited_by': 1,
      'role_offered': 'UI/UX Designer',
      'status': 'pending',
      'team': apiTeam,
      'inviter': {'id': 1, 'name': 'Budi Santoso'},
    });

    expect(invitation.teamName, 'Garuda Dev TRPL');
    expect(invitation.senderName, 'Budi Santoso');
    expect(invitation.team?.memberIds, ['1', '4']);
  });

  test('TeamService.fetchMine parses the team list', () async {
    final api = ApiClient(
      baseUrl: 'http://test/api',
      httpClient: MockClient((request) async {
        expect(request.url.path, '/api/my-teams');
        return http.Response(jsonEncode({'success': true, 'data': [apiTeam]}), 200);
      }),
    );

    final teams = await TeamService(api: api).fetchMine();
    expect(teams.single.namaTim, 'Garuda Dev TRPL');
  });

  group('AuthService', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('rejects admin accounts in the student app and revokes the token', () async {
      final calls = <String>[];
      final api = ApiClient(
        baseUrl: 'http://test/api',
        httpClient: MockClient((request) async {
          calls.add('${request.method} ${request.url.path}');
          if (request.url.path.endsWith('/auth/logout')) {
            return http.Response(jsonEncode({'success': true}), 200);
          }
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'token': 'abc',
                'user': {'id': 1, 'name': 'Admin', 'email': 'admin@trpl.ac.id', 'role': 'admin'},
              },
            }),
            200,
          );
        }),
      );
      final session = InMemorySessionStore();
      final auth = AuthService(session: session, api: api, storage: TokenStorage());

      await expectLater(
        auth.login('admin@trpl.ac.id', 'password123'),
        throwsA(predicate((e) => e.toString().contains('portal web admin'))),
      );
      await Future<void>.delayed(Duration.zero);

      expect(session.currentUser, isNull);
      expect(api.token, isNull);
      expect(calls, contains('POST /api/auth/logout'));
    });

    test('stores the student session after login', () async {
      final api = ApiClient(
        baseUrl: 'http://test/api',
        httpClient: MockClient((request) async => http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'token': 'tok',
                  'user': {'id': 2, 'name': 'Budi', 'email': 'budi@x.id', 'role': 'user', 'is_verified': true},
                },
              }),
              200,
            )),
      );
      final session = InMemorySessionStore();
      final user = await AuthService(session: session, api: api, storage: TokenStorage()).login('budi@x.id', 'pw');

      expect(user.nama, 'Budi');
      expect(session.currentUser?.uid, '2');
      expect(api.token, 'tok');
    });
  });
}
