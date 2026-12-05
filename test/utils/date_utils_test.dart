import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/utils/date_utils.dart';

void main() {
  group('DateUtilsX', () {
    test('localDay strips time component', () {
      final dt = DateTime(2026, 12, 10, 15, 45, 30, 123);
      final normalized = DateUtilsX.localDay(dt);
      expect(normalized, DateTime(2026, 12, 10));
      expect(normalized.isUtc, isFalse);
    });

    test('toUtcMillis and fromUtcMillis round-trip local calendar day', () {
      final original = DateTime(2026, 12, 20, 22, 15);
      final millis = DateUtilsX.toUtcMillis(original);
      final restored = DateUtilsX.fromUtcMillis(millis);
      expect(restored, DateTime(2026, 12, 20));
    });

    test('timestampToUtcMillis and timestampFromUtcMillis preserve time', () {
      final ts = DateTime(2026, 12, 5, 14, 30, 45);
      final millis = DateUtilsX.timestampToUtcMillis(ts);
      final restored = DateUtilsX.timestampFromUtcMillis(millis);
      expect(restored, ts);
    });

    test('daysBetween computes signed local calendar day difference', () {
      final start = DateTime(2026, 12, 5, 23, 50);
      final end = DateTime(2026, 12, 8, 1, 10);
      expect(DateUtilsX.daysBetween(start, end), 3);
      expect(DateUtilsX.daysBetween(end, start), -3);
      expect(DateUtilsX.daysBetween(start, DateTime(2026, 12, 5, 0, 5)), 0);
    });

    test('daysBetween handles month and year boundaries', () {
      final dec30 = DateTime(2026, 12, 30);
      final jan2 = DateTime(2027, 1, 2);
      expect(DateUtilsX.daysBetween(dec30, jan2), 3);
    });

    test('daysUntil computes days from now to target', () {
      final now = DateTime(2026, 12, 5, 18, 0);
      expect(DateUtilsX.daysUntil(DateTime(2026, 12, 5), now: now), 0);
      expect(DateUtilsX.daysUntil(DateTime(2026, 12, 12), now: now), 7);
      expect(DateUtilsX.daysUntil(DateTime(2026, 12, 3), now: now), -2);
    });

    test('isSameLocalDay compares year, month, and day only', () {
      expect(
        DateUtilsX.isSameLocalDay(
          DateTime(2026, 12, 5, 0, 1),
          DateTime(2026, 12, 5, 23, 59),
        ),
        isTrue,
      );
      expect(
        DateUtilsX.isSameLocalDay(
          DateTime(2026, 12, 5),
          DateTime(2026, 12, 6),
        ),
        isFalse,
      );
    });

    test('addDays adds and subtracts calendar days cleanly', () {
      final base = DateTime(2026, 12, 30, 16, 0);
      expect(DateUtilsX.addDays(base, 3), DateTime(2027, 1, 2));
      expect(DateUtilsX.addDays(base, -5), DateTime(2026, 12, 25));
    });

    test('startOfMonth and monthKey return expected values', () {
      final dt = DateTime(2026, 4, 19, 12, 0);
      expect(DateUtilsX.startOfMonth(dt), DateTime(2026, 4, 1));
      expect(DateUtilsX.monthKey(dt), '2026-04');
      expect(DateUtilsX.monthKey(DateTime(2026, 12, 5)), '2026-12');
    });
  });
}
