import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:skull_link/core/api/api_client.dart';
import 'package:skull_link/core/widgets/live_sync.dart';
import 'package:skull_link/models/user_model.dart';
import 'package:skull_link/providers/app_providers.dart';

void main() {
  testWidgets('LiveSync reloads only the data whose fingerprint changed', (tester) async {
    var notificationsVersion = 'n1';
    final hits = <String, int>{};

    final api = ApiClient(
      baseUrl: 'http://test/api',
      httpClient: MockClient((request) async {
        final path = request.url.path.replaceFirst('/api', '');
        hits[path] = (hits[path] ?? 0) + 1;

        if (path == '/sync') {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {'notifications': notificationsVersion, 'teams': 't1', 'competitions': 'c1'},
            }),
            200,
          );
        }
        return http.Response(jsonEncode({'success': true, 'data': []}), 200);
      }),
    );

    final container = ProviderContainer(overrides: [apiClientProvider.overrideWithValue(api)]);
    addTearDown(container.dispose);
    container.read(currentUserProvider.notifier).setCurrentUser(
          UserModel(uid: '1', npm: '1', nama: 'Budi', email: 'b@x.id', angkatan: '2022', kelas: 'A', createdAt: DateTime(2026)),
        );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: LiveSync(
            interval: const Duration(seconds: 1),
            child: Consumer(
              builder: (context, ref, _) {
                ref.watch(allNotificationsProvider);
                ref.watch(allTeamsProvider);
                return const SizedBox();
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // Initial load + first sync records the baseline.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    final notifLoads = hits['/notifications'] ?? 0;
    final teamLoads = hits['/teams'] ?? 0;
    expect(notifLoads, 1);
    expect(teamLoads, 1);

    // Nothing changed: no reload.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(hits['/notifications'], notifLoads);

    // A new notification arrives on the server.
    notificationsVersion = 'n2';
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    await tester.pump();

    expect(hits['/notifications'], notifLoads + 1, reason: 'notifications should reload');
    expect(hits['/teams'], teamLoads, reason: 'teams did not change');
    expect(hits['/sync']! >= 3, isTrue);

    await tester.pumpWidget(const SizedBox());
  });
}
