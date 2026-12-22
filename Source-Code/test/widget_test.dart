import 'package:festivo/data/models/models.dart';
import 'package:festivo/data/seed/festival_seed.dart';
import 'package:festivo/l10n/app_strings.dart';
import 'package:festivo/main.dart';
import 'package:festivo/providers/app_providers.dart';
import 'package:festivo/router/app_router.dart';
import 'package:festivo/services/local_storage_service.dart';
import 'package:festivo/services/notification_service.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Iterable<String> _routePaths(Iterable<RouteBase> routes) sync* {
  for (final RouteBase route in routes) {
    if (route is GoRoute) {
      yield route.path;
      yield* _routePaths(route.routes);
    } else if (route is StatefulShellRoute) {
      for (final StatefulShellBranch branch in route.branches) {
        yield* _routePaths(branch.routes);
      }
    } else if (route is ShellRoute) {
      yield* _routePaths(route.routes);
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Seed data & localization integrity', () {
    test('contains 6 categories and at least 14 Tamil festivals', () {
      expect(kFestivalCategories.length, 6);
      expect(kAllFestivals.length, greaterThanOrEqualTo(14));

      final Set<String> ids = kAllFestivals.map((f) => f.id).toSet();
      expect(ids.length, kAllFestivals.length, reason: 'Duplicate festival ID');

      // Every relatedId resolves cleanly.
      for (final Festival f in kAllFestivals) {
        expect(f.nameEn, isNotEmpty);
        expect(f.nameTa, isNotEmpty);
        for (final String rel in f.relatedIds) {
          expect(
            ids.contains(rel),
            isTrue,
            reason: '${f.id} references unknown relatedId "$rel"',
          );
        }
      }
    });

    test('Pongal and Deepavali default checklists match spec', () {
      expect(kDefaultChecklists['pong']?.length, 8);
      expect(kDefaultChecklists['deepavali']?.length, 6);
      expect(kPongalDays.length, 4);
    });

    test('English and Tamil AppStrings both resolve key labels', () {
      const AppStrings en = AppStrings(Locale('en'));
      const AppStrings ta = AppStrings(Locale('ta'));
      expect(en.navHome, 'Home');
      expect(ta.navHome, 'முகப்பு');
      expect(ta.onboarding1Body.contains('பதினான்கு'), isTrue);
    });

    test('deterministic notification IDs prevent duplicates', () {
      final int id1 = NotificationService.instance.notificationIdFor('pong', 7);
      final int id2 = NotificationService.instance.notificationIdFor('pong', 7);
      final int id3 = NotificationService.instance.notificationIdFor('pong', 3);
      expect(id1, equals(id2));
      expect(id1, isNot(equals(id3)));
    });
  });

  group('Planner & discovery state', () {
    test('planner creates default Pongal checklist and updates completion math',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          localStorageProvider.overrideWithValue(LocalStorageService(prefs)),
        ],
      );
      addTearDown(container.dispose);

      final Festival pongal =
          kAllFestivals.firstWhere((f) => f.id == 'pong');
      final FestivalPlan plan =
          await container.read(plannerProvider.notifier).createPlan(
                title: 'Pongal 2026',
                festival: pongal,
              );

      expect(plan.totalTasks, 8);
      expect(plan.completedTasks, 0);
      expect(plan.pendingTasks, 8);

      await container
          .read(plannerProvider.notifier)
          .toggleTask(plan.id, plan.tasks.first.id);
      final FestivalPlan updated = container.read(plannerProvider).first;
      expect(updated.completedTasks, 1);
      expect(updated.completion, closeTo(1 / 8, 0.001));
    });

    test('Explore filter searches in both Tamil and English', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          localStorageProvider.overrideWithValue(LocalStorageService(prefs)),
        ],
      );
      addTearDown(container.dispose);

      container.read(discoveryFilterProvider.notifier).state =
          const DiscoveryFilter(query: 'பொங்கல்');
      expect(
        container.read(filteredFestivalsProvider).map((f) => f.id),
        contains('pong'),
      );

      container.read(discoveryFilterProvider.notifier).state =
          const DiscoveryFilter(query: 'Deepavali');
      expect(
        container.read(filteredFestivalsProvider).map((f) => f.id),
        contains('deepavali'),
      );
    });
  });

  group('FestivoApp widget smoke tests', () {
    testWidgets('boots to Splash and advances straight to Home',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            localStorageProvider.overrideWithValue(LocalStorageService(prefs)),
          ],
          child: const FestivoApp(),
        ),
      );

      // Splash screen renders branding and Tamil subtitle.
      expect(find.text('Festivo'), findsOneWidget);
      expect(find.text('தமிழ் விழாக்களின் களஞ்சியம்'), findsOneWidget);

      // Advance past splash delay into Home shell.
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Explore'), findsOneWidget);
      expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Calendar')), findsOneWidget);
      expect(find.text('Planner'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      // Verify bottom-tab navigation across all 5 primary screens.
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Explore')));
      await tester.pumpAndSettle();
      expect(find.text('14 festivals'), findsOneWidget);

      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Calendar')));
      await tester.pumpAndSettle();
      expect(find.text('Add Activity'), findsOneWidget);

      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Planner')));
      await tester.pumpAndSettle();
      expect(find.text('Festival planner'), findsOneWidget);

      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Profile')));
      await tester.pumpAndSettle();
      expect(find.text('Add your name'), findsOneWidget);
    });

    testWidgets('renders Pongal festival detail screen with 4 days',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            localStorageProvider.overrideWithValue(LocalStorageService(prefs)),
          ],
          child: const FestivoApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();

      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Explore')));
      await tester.pumpAndSettle();

      // Search for Pongal in Tamil and open detail.
      await tester.enterText(find.byType(TextField).first, 'பொங்கல்');
      await tester.pumpAndSettle();
      expect(find.text('1 festival'), findsOneWidget);

      await tester.tap(find.text('Pongal').first);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('The Four Days of Pongal'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('The Four Days of Pongal'), findsOneWidget);
    });
  });

  group('Login-free & AI-free cleanup', () {
    test('removed auth, AI and onboarding routes are not registered', () {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);
      final GoRouter router = container.read(appRouterProvider);
      final List<String> paths =
          _routePaths(router.configuration.routes).toList();

      for (final String removed in <String>[
        '/auth',
        '/ai',
        '/onboarding',
        '/edit-profile',
      ]) {
        expect(
          paths,
          isNot(contains(removed)),
          reason: 'Route "$removed" must be removed from the router',
        );
      }

      for (final String kept in <String>[
        '/splash',
        '/home',
        '/explore',
        '/calendar',
        '/planner',
        '/profile',
        '/settings',
        '/favorites',
        '/festival/:id',
        '/plan/:id',
      ]) {
        expect(paths, contains(kept), reason: 'Route "$kept" must survive');
      }
    });

    testWidgets('launches straight into Home with search and no AI/login UI',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            localStorageProvider.overrideWithValue(LocalStorageService(prefs)),
          ],
          child: const FestivoApp(),
        ),
      );

      // Splash branding, then straight to Home (no onboarding/auth step).
      expect(find.text('Festivo'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Home'),
        ),
        findsOneWidget,
      );

      // Search festivals shortcut is present on Home.
      expect(find.text('Search festivals in Tamil or English'), findsOneWidget);
      expect(find.text('Search festivals'), findsWidgets);

      // No chatbot entry points anywhere on Home.
      expect(find.byIcon(Icons.auto_awesome_rounded), findsNothing);
      expect(find.text('Ask Festivo AI'), findsNothing);

      // No login / signup / guest-gate UI anywhere.
      expect(find.text('Sign in'), findsNothing);
      expect(find.text('Create account'), findsNothing);
      expect(find.text('Continue as guest'), findsNothing);
      expect(find.text('Forgot password?'), findsNothing);
    });

    testWidgets('guest settings manage language, theme and notifications',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            localStorageProvider.overrideWithValue(LocalStorageService(prefs)),
          ],
          child: const FestivoApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Profile'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ListTile, 'Settings'));
      await tester.pumpAndSettle();

      // Language, theme, notification, privacy and app info controls.
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Tamil'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('System'), findsOneWidget);
      expect(find.text('Festival reminders'), findsOneWidget);

      // Switch the app language to Tamil and confirm it applies immediately.
      await tester.tap(find.text('Tamil'));
      await tester.pumpAndSettle();
      expect(find.text('மொழி'), findsOneWidget);
      expect(find.text('அறிவிப்புகள்'), findsOneWidget);

      // Privacy and app information remain available further down the page.
      await tester.scrollUntilVisible(
        find.text('தனியுரிமை'),
        400,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('தனியுரிமை'), findsOneWidget);
      expect(find.text('Festivo பற்றி'), findsOneWidget);
      expect(find.textContaining('v1.1.0'), findsOneWidget);
    });
  });
}
