import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skull_link/features/teams/create_team_screen.dart';
import 'package:skull_link/models/competition_model.dart';
import 'package:skull_link/providers/app_providers.dart';

void main() {
  Widget app() => ProviderScope(
        overrides: [
          categoriesProvider.overrideWith((ref) async => ['Software Development', 'Mobile Apps']),
          allCompetitionsProvider.overrideWith((ref) async => const <CompetitionModel>[]),
        ],
        child: const MaterialApp(home: CreateTeamScreen()),
      );

  testWidgets('choosing "Lain-lain" reveals a field for a custom category', (tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(find.text('Tulis kategori lomba'), findsNothing);

    await tester.tap(find.text('Software Development').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lain-lain').last);
    await tester.pumpAndSettle();

    expect(find.text('Tulis kategori lomba'), findsOneWidget);

    // Switching back to a listed category hides the field again.
    await tester.tap(find.text('Lain-lain').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mobile Apps').last);
    await tester.pumpAndSettle();

    expect(find.text('Tulis kategori lomba'), findsNothing);
  });
}
