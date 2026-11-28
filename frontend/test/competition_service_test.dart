import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:skull_link/core/api/api_client.dart';
import 'package:skull_link/models/competition_model.dart';
import 'package:skull_link/models/user_model.dart';
import 'package:skull_link/services/competition_service.dart';
import 'package:skull_link/services/session_store.dart';

void main() {
  final apiCompetition = {
    'id': 7,
    'title': 'GEMASTIK 2026',
    'organizer': 'Kemendikbudristek',
    'description': 'Kompetisi software development nasional.',
    'category': 'Software Development',
    'level': 'Nasional',
    'start_date': '2026-11-01T00:00:00.000000Z',
    'deadline': '2026-12-30T00:00:00.000000Z',
    'event_date': '2027-01-15T00:00:00.000000Z',
    'prize': 'Rp 75.000.000',
    'requirements': 'Mahasiswa aktif TRPL.',
    'registration_url': 'https://gemastik.kemdikbud.go.id',
    'poster_url': null,
    'status': 'Pendaftaran dibuka',
    'created_by': 1,
    'created_at': '2026-11-20T10:00:00.000000Z',
  };

  group('CompetitionModel.fromApiJson', () {
    test('maps Laravel fields to the Flutter model', () {
      final model = CompetitionModel.fromApiJson(apiCompetition);

      expect(model.competitionId, '7');
      expect(model.nama, 'GEMASTIK 2026');
      expect(model.penyelenggara, 'Kemendikbudristek');
      expect(model.kategori, 'Software Development');
      expect(model.tingkat, 'Nasional');
      expect(model.deadline, DateTime.parse('2026-12-30T00:00:00.000000Z'));
      expect(model.hadiah, 'Rp 75.000.000');
      expect(model.linkPendaftaran, 'https://gemastik.kemdikbud.go.id');
      expect(model.status, 'Pendaftaran dibuka');
    });

    test('falls back to safe defaults for missing optional fields', () {
      final model = CompetitionModel.fromApiJson({
        'id': 9,
        'title': 'Lomba Minimal',
        'organizer': 'TRPL',
        'description': 'Deskripsi',
        'category': 'Web Development',
        'level': 'Regional',
        'deadline': '2027-01-01T00:00:00.000000Z',
      });

      expect(model.hadiah, '');
      expect(model.persyaratan, '');
      expect(model.linkPendaftaran, '');
      expect(model.status, 'Pendaftaran dibuka');
      expect(model.posterUrl, isNull);
    });

    test('serializes payload with date-only values', () {
      final model = CompetitionModel.fromApiJson(apiCompetition);
      final payload = model.toApiPayload();

      expect(payload['title'], 'GEMASTIK 2026');
      expect(payload['level'], 'Nasional');
      expect(payload['start_date'], '2026-11-01');
      expect(payload['deadline'], '2026-12-30');
      expect(payload['event_date'], '2027-01-15');
      expect(payload.containsKey('created_by'), isFalse);
    });
  });

  group('CompetitionService', () {
    late InMemorySessionStore db;

    setUp(() {
      db = InMemorySessionStore();
      db.setCurrentUser(UserModel(
        uid: '1',
        npm: '2215061001',
        nama: 'Budi Santoso',
        email: 'budi@example.com',
        angkatan: '2022',
        kelas: 'TRPL-A',
        role: 'user',
        isVerified: true,
        createdAt: DateTime(2026),
      ));
    });

    test('fetchAll parses the API list envelope', () async {
      final api = ApiClient(
        baseUrl: 'http://test/api',
        httpClient: MockClient((request) async {
          expect(request.url.path, '/api/competitions');
          expect(request.headers['Accept'], 'application/json');
          return http.Response(
            jsonEncode({'success': true, 'data': [apiCompetition]}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      final service = CompetitionService(api: api, session: db);
      final competitions = await service.fetchAll();

      expect(competitions, hasLength(1));
      expect(competitions.first.nama, 'GEMASTIK 2026');
    });

    test('fetchAll forwards filters as query parameters', () async {
      final api = ApiClient(
        baseUrl: 'http://test/api',
        httpClient: MockClient((request) async {
          expect(request.url.queryParameters['category'], 'Software Development');
          expect(request.url.queryParameters['level'], 'Nasional');
          expect(request.url.queryParameters.containsKey('search'), isFalse);
          return http.Response(
            jsonEncode({'success': true, 'data': []}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      final service = CompetitionService(api: api, session: db);
      await service.fetchAll(category: 'Software Development', level: 'Nasional', search: '   ');
    });

    test('toggleBookmark updates the local user bookmarks', () async {
      final api = ApiClient(
        baseUrl: 'http://test/api',
        httpClient: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/api/competitions/7/bookmark');
          return http.Response(
            jsonEncode({
              'success': true,
              'is_bookmarked': true,
              'bookmarked_ids': [7, 8],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      final service = CompetitionService(api: api, session: db);
      final bookmarked = await service.toggleBookmark('7');

      expect(bookmarked, isTrue);
      expect(db.currentUser!.bookmarkedCompetitionIds, ['7', '8']);
    });

    test('throws ApiException with server message on failure', () async {
      final api = ApiClient(
        baseUrl: 'http://test/api',
        httpClient: MockClient((request) async {
          return http.Response(
            jsonEncode({'success': false, 'message': 'Akses ditolak.'}),
            403,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      final service = CompetitionService(api: api, session: db);

      await expectLater(
        service.fetchOne('7'),
        throwsA(predicate((e) => e.toString().contains('Akses ditolak'))),
      );
    });
  
    test('fetchCategories returns names in server order', () async {
      final api = ApiClient(
        baseUrl: 'http://test/api',
        httpClient: MockClient((request) async {
          expect(request.url.path, '/api/categories');
          return http.Response(
            jsonEncode({'success': true, 'data': [{'id': 2, 'name': 'Mobile Apps'}, {'id': 1, 'name': 'Game Dev'}]}),
            200,
          );
        }),
      );

      expect(await CompetitionService(api: api, session: db).fetchCategories(), ['Mobile Apps', 'Game Dev']);
    });
  });
}
