import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:festivo/main.dart';
import 'package:festivo/data/models/models.dart';
import 'package:festivo/providers/app_providers.dart';
import 'package:festivo/services/local_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<SharedPreferences> freshPrefs() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    return SharedPreferences.getInstance();
  }

  Widget appWith(SharedPreferences prefs) => ProviderScope(
        overrides: <Override>[
          localStorageProvider.overrideWithValue(LocalStorageService(prefs)),
        ],
        child: const FestivoApp(),
      );

  Future<void> openProfile(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Profile'),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Local profile (TASK 3)', () {
    testWidgets('shows placeholder until the name is entered',
        (WidgetTester tester) async {
      final SharedPreferences prefs = await freshPrefs();
      await tester.pumpWidget(appWith(prefs));
      await openProfile(tester);

      // No guest mode anywhere: local placeholder instead.
      expect(find.text('Guest Explorer'), findsNothing);
      expect(find.text('Add your name'), findsOneWidget);

      // The editable fields live behind the Edit profile dialog.
      await tester.tap(find.widgetWithText(FilledButton, 'Edit profile'));
      await tester.pumpAndSettle();

      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Date of birth'), findsOneWidget);
      expect(find.text('Gender'), findsOneWidget);
      expect(find.text('Preferred language'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();
    });

    testWidgets('rejects an empty name and saves a valid one',
        (WidgetTester tester) async {
      final SharedPreferences prefs = await freshPrefs();
      await tester.pumpWidget(appWith(prefs));
      await openProfile(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Edit profile'));
      await tester.pumpAndSettle();

      // Empty name keeps the dialog open and shows validation feedback.
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter your name'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'Priya');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Profile saved'), findsOneWidget);
      expect(find.text('Priya'), findsOneWidget);
      expect(find.text('P'), findsOneWidget); // avatar initial

      // The name is persisted in local storage for the next launch.
      final UserProfile stored = LocalStorageService(prefs).getProfile();
      expect(stored.name, 'Priya');
    });

    testWidgets('profile survives an app restart', (WidgetTester tester) async {
      final SharedPreferences prefs = await freshPrefs();

      await tester.pumpWidget(appWith(prefs));
      await openProfile(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Edit profile'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Ananya');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('Ananya'), findsOneWidget);

      // Tear the whole tree down and boot the app again on the same storage.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(appWith(prefs));
      await openProfile(tester);

      expect(find.text('Ananya'), findsOneWidget);
      expect(find.text('Add your name'), findsNothing);
      expect(find.text('Guest Explorer'), findsNothing);
    });
  });
}
