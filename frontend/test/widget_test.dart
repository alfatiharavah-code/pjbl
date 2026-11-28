import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skull_link/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // No stored token: the app should fall through to the onboarding flow.
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App initialization smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SkullLinkApp(),
      ),
    );

    expect(find.byType(SkullLinkApp), findsOneWidget);

    // Advance past the splash screen duration and let session restore settle.
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(SkullLinkApp), findsOneWidget);
  });
}
