import 'package:festivo/core/utils/app_time.dart';
import 'package:festivo/data/models/models.dart';
import 'package:festivo/data/seed/festival_seed.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final Festival pongal =
      kAllFestivals.firstWhere((Festival f) => f.id == 'pong');
  final Festival deepavali =
      kAllFestivals.firstWhere((Festival f) => f.id == 'deepavali');

  group('Asia/Kolkata date source', () {
    test('AppTime.today() is the date component of AppTime.now()', () {
      final DateTime now = AppTime.now();
      final DateTime today = AppTime.today();
      expect(today, DateTime(now.year, now.month, now.day));
      expect(today.hour, 0);
      expect(today.minute, 0);
      expect(AppTime.timezoneName, 'Asia/Kolkata');
    });

    test('daysBetween never returns a negative value', () {
      expect(daysBetween(DateTime(2027, 1, 14), DateTime(2027, 1, 20)), 6);
      expect(daysBetween(DateTime(2027, 1, 20), DateTime(2027, 1, 14)), 0);
      expect(daysBetween(DateTime(2027, 1, 14), DateTime(2027, 1, 14)), 0);
      expect(daysBetween(DateTime(2026, 12, 31), DateTime(2027, 1, 14)), 14);
    });
  });

  group('Calendar year synchronisation', () {
    test('date labels are rewritten for the occurrence year', () {
      for (final Festival f in kAllFestivals) {
        final String label2027 = f.dateLabelForYear(2027);
        expect(label2027.contains('2027'), isTrue,
            reason: '${f.id}: "$label2027" should carry 2027');
        expect(label2027.contains('2026'), isFalse,
            reason: '${f.id}: "$label2027" must not keep the seed year');
        expect(f.dateLabelForYear(kSeedFestivalYear), f.dateLabel);
        expect(f.dateNoteForYear(2027).contains('2026'), isFalse);
      }
    });

    test('December → January rolls the festival into the next year', () {
      final DateTime newYearEve = DateTime(2026, 12, 31);
      final DateTime next = nextOccurrenceOf(pongal, newYearEve);

      expect(next, DateTime(2027, 1, 14));
      expect(pongal.dateLabelForYear(next.year), '14 - 17 January 2027');
      expect(daysUntilFestival(pongal, newYearEve), 14);
      expect(festivalDateLabel(pongal, reference: newYearEve),
          '14 - 17 January 2027');
    });

    test('a finished festival is never reported as upcoming', () {
      final DateTime afterPongal = DateTime(2027, 1, 20);
      final FestivalWindow window =
          nextOccurrenceWindowOf(pongal, afterPongal);

      expect(window.start, DateTime(2028, 1, 14));
      expect(window.end.isAfter(afterPongal), isTrue);
      expect(daysUntilFestival(pongal, afterPongal), greaterThan(0));
    });

    test('month navigation normalises across the year boundary', () {
      // Mirrors the calendar's month-anchor arithmetic.
      int total = 2026 * 12 + (12 - 1) + 1; // December → January
      expect(DateTime(total ~/ 12, total % 12 + 1), DateTime(2027, 1));
      total = 2027 * 12 + (1 - 1) - 1; // January → December
      expect(DateTime(total ~/ 12, total % 12 + 1), DateTime(2026, 12));
    });
  });

  group('Festival countdown', () {
    test('multi-day festivals keep their full window', () {
      for (final DateTime ref in <DateTime>[
        DateTime(2027, 1, 14),
        DateTime(2027, 1, 16),
        DateTime(2027, 1, 17),
      ]) {
        final FestivalWindow window = nextOccurrenceWindowOf(pongal, ref);
        expect(window.start, DateTime(2027, 1, 14));
        expect(window.end, DateTime(2027, 1, 17));
        expect(window.contains(ref), isTrue);
        // Ongoing → 0 days, never a negative countdown.
        expect(daysUntilFestival(pongal, ref), 0);
      }
    });

    test('countdown is never negative on any day of the year', () {
      for (int month = 1; month <= 12; month++) {
        for (int day = 1; day <= 28; day += 3) {
          final DateTime ref = DateTime(2026, month, day);
          for (final Festival f in kAllFestivals) {
            expect(daysUntilFestival(f, ref), greaterThanOrEqualTo(0),
                reason: '${f.id} on $ref');
            expect(
              nextOccurrenceWindowOf(f, ref).end
                  .isBefore(DateTime(ref.year, ref.month, ref.day)),
              isFalse,
              reason: '${f.id} already finished on $ref but was still listed',
            );
          }
        }
      }
    });

    test('upcoming festivals are sorted chronologically', () {
      final DateTime ref = DateTime(2026, 12, 31);
      final List<Festival> upcoming = upcomingFestivalsFrom(ref);
      expect(upcoming.length, kAllFestivals.length);

      final List<DateTime> starts = upcoming
          .map((Festival f) => nextOccurrenceOf(f, ref))
          .toList();
      for (int i = 1; i < starts.length; i++) {
        expect(
          starts[i].isBefore(starts[i - 1]),
          isFalse,
          reason: 'upcoming list must be in chronological order',
        );
      }
      // Everything listed is still ahead (or ongoing) on the reference day.
      for (final Festival f in upcoming) {
        expect(
          nextOccurrenceWindowOf(f, ref)
              .end
              .isBefore(DateTime(ref.year, ref.month, ref.day)),
          isFalse,
        );
      }
    });

    test('today and ongoing festivals report 0, future ones a positive count',
        () {
      final FestivalWindow pongalNow = nextOccurrenceWindowOf(
          pongal, DateTime(2027, 1, 15));
      expect(daysUntilFestival(pongal, DateTime(2027, 1, 15)), 0);
      expect(daysUntilFestival(deepavali, DateTime(2027, 1, 15)),
          greaterThan(0));
      expect(pongalNow.contains(DateTime(2027, 1, 15)), isTrue);
    });

    test('date labels shown for upcoming festivals use the correct year', () {
      final DateTime ref = DateTime(2026, 12, 31);
      for (final Festival f in upcomingFestivalsFrom(ref)) {
        final int year = nextOccurrenceOf(f, ref).year;
        expect(year, 2027, reason: '${f.id} must occur in 2027 after 31 Dec 2026');
        expect(festivalDateLabel(f, reference: ref).contains('2027'), isTrue);
      }
    });
  });
}
