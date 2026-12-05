import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/utils/formatters.dart';

void main() {
  group('DateFormatter', () {
    test('formatDate formats a single local date', () {
      expect(DateFormatter.formatDate(DateTime(2026, 12, 5)), 'Dec 5, 2026');
    });

    test('formatRange formats single-day trip with null or equal end date', () {
      expect(
        DateFormatter.formatRange(DateTime(2026, 12, 10), null),
        'Dec 10, 2026',
      );
      expect(
        DateFormatter.formatRange(
          DateTime(2026, 12, 10),
          DateTime(2026, 12, 10, 18, 0),
        ),
        'Dec 10, 2026',
      );
    });

    test('formatRange formats same-month, same-year, and cross-year ranges', () {
      expect(
        DateFormatter.formatRange(
          DateTime(2026, 12, 10),
          DateTime(2026, 12, 14),
        ),
        'Dec 10–14, 2026',
      );
      expect(
        DateFormatter.formatRange(
          DateTime(2026, 11, 28),
          DateTime(2026, 12, 3),
        ),
        'Nov 28 – Dec 3, 2026',
      );
      expect(
        DateFormatter.formatRange(
          DateTime(2026, 12, 29),
          DateTime(2027, 1, 4),
        ),
        'Dec 29, 2026 – Jan 4, 2027',
      );
    });

    test('formatMonthYear formats full month and year', () {
      expect(
        DateFormatter.formatMonthYear(DateTime(2026, 12, 5)),
        'December 2026',
      );
    });

    test('formatDaysToGo handles future, today, ongoing, and past trips', () {
      final now = DateTime(2026, 12, 5, 10, 0);
      expect(
        DateFormatter.formatDaysToGo(DateTime(2026, 12, 10), now: now),
        'In 5 days',
      );
      expect(
        DateFormatter.formatDaysToGo(DateTime(2026, 12, 6), now: now),
        'Tomorrow',
      );
      expect(
        DateFormatter.formatDaysToGo(DateTime(2026, 12, 5), now: now),
        'Today',
      );
      expect(
        DateFormatter.formatDaysToGo(
          DateTime(2026, 12, 3),
          endDate: DateTime(2026, 12, 7),
          now: now,
        ),
        'Ongoing',
      );
      expect(
        DateFormatter.formatDaysToGo(
          DateTime(2026, 12, 1),
          endDate: DateTime(2026, 12, 4),
          now: now,
        ),
        '1 day ago',
      );
      expect(
        DateFormatter.formatDaysToGo(
          DateTime(2026, 12, 1),
          endDate: DateTime(2026, 12, 2),
          now: now,
        ),
        '3 days ago',
      );
    });

    test('formatDateTime formats local and UTC timestamps with time', () {
      final morning = DateTime(2026, 12, 5, 9, 5);
      expect(DateFormatter.formatDateTime(morning), 'Dec 5, 2026 · 9:05 AM');

      final evening = DateTime(2026, 12, 11, 19, 0);
      expect(DateFormatter.formatDateTime(evening), 'Dec 11, 2026 · 7:00 PM');

      final utc = DateTime.utc(2026, 12, 5, 12, 0);
      final local = utc.toLocal();
      expect(
        DateFormatter.formatDateTime(utc),
        DateFormatter.formatDateTime(local),
      );
    });

    test('formatDate strips time-of-day and formats different months', () {
      expect(
        DateFormatter.formatDate(DateTime(2026, 1, 5, 23, 59)),
        'Jan 5, 2026',
      );
      expect(
        DateFormatter.formatDate(DateTime(2024, 2, 29, 0, 1)),
        'Feb 29, 2024',
      );
    });

    test('formatRange handles leap day and multi-year spans', () {
      expect(
        DateFormatter.formatRange(
          DateTime(2024, 2, 28),
          DateTime(2024, 2, 29),
        ),
        'Feb 28–29, 2024',
      );
      expect(
        DateFormatter.formatRange(
          DateTime(2024, 2, 29),
          DateTime(2024, 3, 2),
        ),
        'Feb 29 – Mar 2, 2024',
      );
      expect(
        DateFormatter.formatRange(
          DateTime(2025, 12, 20),
          DateTime(2027, 1, 5),
        ),
        'Dec 20, 2025 – Jan 5, 2027',
      );
    });

    test('formatMonthYear formats all months accurately', () {
      expect(
        DateFormatter.formatMonthYear(DateTime(2026, 1, 15)),
        'January 2026',
      );
      expect(
        DateFormatter.formatMonthYear(DateTime(2027, 7, 4)),
        'July 2027',
      );
    });

    test('formatDaysToGo handles single-day past and last-day ongoing trips', () {
      final now = DateTime(2026, 12, 5, 22, 0);
      expect(
        DateFormatter.formatDaysToGo(DateTime(2026, 12, 4), now: now),
        '1 day ago',
      );
      expect(
        DateFormatter.formatDaysToGo(
          DateTime(2026, 12, 1),
          endDate: DateTime(2026, 12, 5),
          now: now,
        ),
        'Ongoing',
      );
      expect(
        DateFormatter.formatDaysToGo(DateTime(2026, 12, 6, 1, 0), now: now),
        'Tomorrow',
      );
    });

    test('formatDaysToGo handles single-day past >1 day and today multi-day trip', () {
      final now = DateTime(2026, 12, 5, 14, 0);
      expect(
        DateFormatter.formatDaysToGo(DateTime(2026, 12, 2), now: now),
        '3 days ago',
      );
      expect(
        DateFormatter.formatDaysToGo(
          DateTime(2026, 12, 5),
          endDate: DateTime(2026, 12, 9),
          now: now,
        ),
        'Today',
      );
    });

    test('formatDateTime handles midnight and noon formatting', () {
      expect(
        DateFormatter.formatDateTime(DateTime(2026, 12, 5, 0, 0)),
        'Dec 5, 2026 · 12:00 AM',
      );
      expect(
        DateFormatter.formatDateTime(DateTime(2026, 12, 5, 12, 0)),
        'Dec 5, 2026 · 12:00 PM',
      );
    });

    test('formatRange normalizes time-of-day on same-day and same-month endpoints', () {
      expect(
        DateFormatter.formatRange(
          DateTime(2026, 3, 1, 23, 59),
          DateTime(2026, 3, 1, 0, 1),
        ),
        'Mar 1, 2026',
      );
      expect(
        DateFormatter.formatRange(
          DateTime(2026, 8, 5, 18, 0),
          DateTime(2026, 8, 12, 6, 0),
        ),
        'Aug 5–12, 2026',
      );
    });

    test('formatRange handles null end date and same-year cross-month span', () {
      expect(
        DateFormatter.formatRange(DateTime(2026, 6, 14), null),
        'Jun 14, 2026',
      );
      expect(
        DateFormatter.formatRange(
          DateTime(2026, 6, 28),
          DateTime(2026, 7, 3),
        ),
        'Jun 28 – Jul 3, 2026',
      );
    });

    test('formatDaysToGo formats future multi-day counts accurately', () {
      final now = DateTime(2026, 12, 5, 10, 0);
      expect(
        DateFormatter.formatDaysToGo(DateTime(2026, 12, 7), now: now),
        'In 2 days',
      );
      expect(
        DateFormatter.formatDaysToGo(DateTime(2026, 12, 19), now: now),
        'In 14 days',
      );
    });
  });

  group('ProgressFormatter', () {
    test('percentInt returns 0 for empty total and rounds accurately', () {
      expect(ProgressFormatter.percentInt(0, 0), 0);
      expect(ProgressFormatter.percentInt(3, 4), 75);
      expect(ProgressFormatter.percentInt(2, 3), 67);
      expect(ProgressFormatter.percentInt(5, 3), 100);
      expect(ProgressFormatter.percentInt(-1, 3), 0);
    });

    test('percentInt handles negative total and half-up rounding', () {
      expect(ProgressFormatter.percentInt(1, -5), 0);
      expect(ProgressFormatter.percentInt(1, 2), 50);
      expect(ProgressFormatter.percentInt(1, 3), 33);
      expect(ProgressFormatter.percentInt(3, 3), 100);
    });

    test('percentInt handles negative packed with zero total and 0 of positive total', () {
      expect(ProgressFormatter.percentInt(-3, 0), 0);
      expect(ProgressFormatter.percentInt(0, 15), 0);
      expect(ProgressFormatter.percentInt(2, 200), 1);
    });

    test('formatRatio and formatSummary produce expected strings', () {
      expect(ProgressFormatter.formatRatio(3, 10), '3/10 packed');
      expect(ProgressFormatter.formatSummary(3, 10), '3/10 (30%)');
      expect(ProgressFormatter.formatSummary(0, 0), '0/0 (0%)');
    });

    test('formatSummary handles full completion and over-packed clamping', () {
      expect(ProgressFormatter.formatRatio(0, 0), '0/0 packed');
      expect(ProgressFormatter.formatSummary(8, 8), '8/8 (100%)');
      expect(ProgressFormatter.formatSummary(9, 8), '9/8 (100%)');
    });

    test('formatDuration handles singular and plural days', () {
      expect(ProgressFormatter.formatDuration(1), '1 day');
      expect(ProgressFormatter.formatDuration(4), '4 days');
    });

    test('formatDuration handles zero and large durations', () {
      expect(ProgressFormatter.formatDuration(0), '0 days');
      expect(ProgressFormatter.formatDuration(365), '365 days');
    });

    test('formatDuration handles negative values consistently as plural', () {
      expect(ProgressFormatter.formatDuration(-1), '-1 days');
      expect(ProgressFormatter.formatDuration(2), '2 days');
    });

    test('formatRatio and formatSummary support large packing counts', () {
      expect(ProgressFormatter.formatRatio(125, 250), '125/250 packed');
      expect(ProgressFormatter.formatSummary(125, 250), '125/250 (50%)');
    });

    test('percentInt rounds 0.5 upward via Dart round()', () {
      expect(ProgressFormatter.percentInt(1, 8), 13);
      expect(ProgressFormatter.percentInt(7, 8), 88);
    });
  });
}
