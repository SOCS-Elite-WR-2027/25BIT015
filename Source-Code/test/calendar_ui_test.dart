import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:festivo/core/utils/app_time.dart';
import 'package:festivo/data/models/models.dart';
import 'package:festivo/data/seed/festival_seed.dart';
import 'package:festivo/main.dart';
import 'package:festivo/providers/app_providers.dart';
import 'package:festivo/services/local_storage_service.dart';
import 'package:festivo/shared/widgets/festivo_widgets.dart';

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

  Future<void> openCalendar(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Calendar'),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Calendar year synchronisation (TASK 1)', () {
    testWidgets('month arrows keep the header, grid and selected date in step',
        (WidgetTester tester) async {
      final SharedPreferences prefs = await freshPrefs();
      await tester.pumpWidget(appWith(prefs));
      await openCalendar(tester);

      final DateTime now = AppTime.now();
      expect(
        find.text('${kMonthNames[now.month - 1]} ${now.year}'),
        findsOneWidget,
      );
      expect(
        find.text(
            '${now.day} ${kMonthNames[now.month - 1]} ${now.year}'),
        findsOneWidget,
      );

      // Forward one month — crosses into the next year when in December.
      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      await tester.pumpAndSettle();

      final int forwardTotal = now.year * 12 + (now.month - 1) + 1;
      final DateTime forward = DateTime(forwardTotal ~/ 12, forwardTotal % 12 + 1);
      expect(
        find.text('${kMonthNames[forward.month - 1]} ${forward.year}'),
        findsOneWidget,
      );

      // The selected-date header follows the new month (day clamped).
      final int forwardDays =
          DateUtils.getDaysInMonth(forward.year, forward.month);
      final int forwardDay =
          now.day <= forwardDays ? now.day : forwardDays;
      expect(
        find.text(
            '$forwardDay ${kMonthNames[forward.month - 1]} ${forward.year}'),
        findsOneWidget,
      );

      // Back twice: current month, then the previous month (previous year
      // when today is January).
      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pumpAndSettle();

      final int backTotal = now.year * 12 + (now.month - 1) - 1;
      final DateTime back = DateTime(backTotal ~/ 12, backTotal % 12 + 1);
      expect(
        find.text('${kMonthNames[back.month - 1]} ${back.year}'),
        findsOneWidget,
      );

      final int backDays = DateUtils.getDaysInMonth(back.year, back.month);
      final int backDay = now.day <= backDays ? now.day : backDays;
      expect(
        find.text('$backDay ${kMonthNames[back.month - 1]} ${back.year}'),
        findsOneWidget,
      );
    });

    testWidgets('upcoming list uses the shared clock and year-accurate labels',
        (WidgetTester tester) async {
      final SharedPreferences prefs = await freshPrefs();
      await tester.pumpWidget(appWith(prefs));
      await openCalendar(tester);

      final DateTime now = AppTime.now();
      final Festival first = upcomingFestivalsFrom(now).first;
      final DateTime next = nextOccurrenceOf(first, now);
      final int days = daysBetween(
        DateTime(now.year, now.month, now.day),
        next,
      );

      // The upcoming section sits below the fold — scroll it into view.
      final String label = first.dateLabelForYear(next.year);
      await tester.scrollUntilVisible(
        find.textContaining('Asia/Kolkata'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Asia/Kolkata'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text(label),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      // Label carries the occurrence year, not the seed year, and the countdown
      // badge matches the same date maths the home screen uses.
      expect(find.text(label), findsWidgets);
      expect(find.text(days == 0 ? 'Today' : '${days}d'), findsWidgets);
    });
  });

  group('Add Activity button geometry (TASK 2)', () {
    testWidgets(
        'FAB never overlaps the navigation bar or the final list item',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final SharedPreferences prefs = await freshPrefs();
      await tester.pumpWidget(appWith(prefs));
      await openCalendar(tester);

      final Finder navFinder = find.byType(NavigationBar);
      final Finder fabFinder = find.byType(FloatingActionButton);
      expect(fabFinder, findsOneWidget);

      Rect fab = tester.getRect(fabFinder);
      Rect nav = tester.getRect(navFinder);
      expect(fab.overlaps(nav), isFalse,
          reason: 'Add Activity button must not sit on the tab bar');
      expect(fab.bottom, lessThanOrEqualTo(nav.top));

      // Scroll to the very end: the list keeps growing as children are built,
      // so keep dragging until the offset stops at the final max extent.
      final ScrollableState scrollable =
          tester.state<ScrollableState>(find.byType(Scrollable).first);
      for (int i = 0; i < 40; i++) {
        final double before = scrollable.position.pixels;
        final double maxBefore = scrollable.position.maxScrollExtent;
        if (before >= maxBefore - 0.5) break;
        await tester.drag(find.byType(ListView).first, const Offset(0, -600));
        await tester.pumpAndSettle();
        if (scrollable.position.pixels == before &&
            scrollable.position.maxScrollExtent == maxBefore) {
          break;
        }
      }
      expect(scrollable.position.pixels,
          greaterThanOrEqualTo(scrollable.position.maxScrollExtent - 0.5));

      fab = tester.getRect(fabFinder);
      final Rect lastCard = tester.getRect(find.byType(FestivoCard).last);
      expect(lastCard.overlaps(fab), isFalse,
          reason: 'final list item must be scrollable clear of the FAB');
      expect(lastCard.bottom, lessThanOrEqualTo(fab.top));
      expect(tester.getRect(navFinder).contains(lastCard.center), isFalse);
    });

    testWidgets('Add Activity still opens its dialog and saves',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final SharedPreferences prefs = await freshPrefs();
      await tester.pumpWidget(appWith(prefs));
      await openCalendar(tester);

      await tester.tap(find.text('Add Activity'));
      await tester.pumpAndSettle();
      expect(find.text('Add personal activity'), findsOneWidget);

      await tester.enterText(
          find.widgetWithText(TextField, 'Activity title'), 'Temple visit');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Temple visit'), findsOneWidget);
    });
  });
}
