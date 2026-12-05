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
  });

  group('ProgressFormatter', () {
    test('percentInt returns 0 for empty total and rounds accurately', () {
      expect(ProgressFormatter.percentInt(0, 0), 0);
      expect(ProgressFormatter.percentInt(3, 4), 75);
      expect(ProgressFormatter.percentInt(2, 3), 67);
      expect(ProgressFormatter.percentInt(5, 3), 100);
      expect(ProgressFormatter.percentInt(-1, 3), 0);
    });

    test('formatRatio and formatSummary produce expected strings', () {
      expect(ProgressFormatter.formatRatio(3, 10), '3/10 packed');
      expect(ProgressFormatter.formatSummary(3, 10), '3/10 (30%)');
      expect(ProgressFormatter.formatSummary(0, 0), '0/0 (0%)');
    });

    test('formatDuration handles singular and plural days', () {
      expect(ProgressFormatter.formatDuration(1), '1 day');
      expect(ProgressFormatter.formatDuration(4), '4 days');
    });
  });
}
