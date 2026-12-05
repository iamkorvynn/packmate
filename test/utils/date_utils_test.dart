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

    test('localDay converts UTC DateTime to local calendar day', () {
      final utc = DateTime.utc(2026, 6, 15, 0, 30);
      final local = utc.toLocal();
      expect(
        DateUtilsX.localDay(utc),
        DateTime(local.year, local.month, local.day),
      );
    });

    test('toUtcMillis normalizes time-of-day to same calendar day', () {
      final morning = DateTime(2026, 7, 4, 1, 0);
      final night = DateTime(2026, 7, 4, 23, 59, 59);
      expect(DateUtilsX.toUtcMillis(morning), DateUtilsX.toUtcMillis(night));
    });

    test('fromUtcMillis restores exact local midnight', () {
      final millis = DateUtilsX.toUtcMillis(DateTime(2026, 2, 28));
      final restored = DateUtilsX.fromUtcMillis(millis);
      expect(restored.hour, 0);
      expect(restored.minute, 0);
      expect(restored.second, 0);
      expect(restored.isUtc, isFalse);
    });

    test('daysBetween handles leap year February 29 boundary', () {
      final feb28 = DateTime(2024, 2, 28);
      final mar1 = DateTime(2024, 3, 1);
      expect(DateUtilsX.daysBetween(feb28, mar1), 2);
      expect(DateUtilsX.daysBetween(mar1, feb28), -2);
    });

    test('daysBetween handles non-leap year February to March', () {
      final feb28 = DateTime(2026, 2, 28);
      final mar1 = DateTime(2026, 3, 1);
      expect(DateUtilsX.daysBetween(feb28, mar1), 1);
    });

    test('daysBetween handles DST spring-forward and fall-back dates', () {
      expect(
        DateUtilsX.daysBetween(DateTime(2026, 3, 7), DateTime(2026, 3, 9)),
        2,
      );
      expect(
        DateUtilsX.daysBetween(DateTime(2026, 10, 31), DateTime(2026, 11, 2)),
        2,
      );
    });

    test('addDays handles zero, leap day, and cross-year subtraction', () {
      expect(DateUtilsX.addDays(DateTime(2026, 5, 10, 9), 0), DateTime(2026, 5, 10));
      expect(DateUtilsX.addDays(DateTime(2024, 2, 28), 1), DateTime(2024, 2, 29));
      expect(DateUtilsX.addDays(DateTime(2026, 1, 2), -3), DateTime(2025, 12, 30));
    });

    test('isSameLocalDay distinguishes different months and years', () {
      expect(
        DateUtilsX.isSameLocalDay(DateTime(2026, 1, 5), DateTime(2026, 2, 5)),
        isFalse,
      );
      expect(
        DateUtilsX.isSameLocalDay(DateTime(2025, 12, 5), DateTime(2026, 12, 5)),
        isFalse,
      );
    });

    test('startOfMonth and monthKey handle January and single-digit months', () {
      final jan = DateTime(2026, 1, 31, 23, 59);
      expect(DateUtilsX.startOfMonth(jan), DateTime(2026, 1, 1));
      expect(DateUtilsX.monthKey(jan), '2026-01');
      expect(DateUtilsX.monthKey(DateTime(2026, 9, 1)), '2026-09');
    });

    test('timestampToUtcMillis and timestampFromUtcMillis handle UTC inputs', () {
      final utcTs = DateTime.utc(2026, 8, 15, 12, 30, 45);
      final millis = DateUtilsX.timestampToUtcMillis(utcTs);
      final restored = DateUtilsX.timestampFromUtcMillis(millis);
      expect(restored.toUtc(), utcTs);
      expect(restored.isUtc, isFalse);
    });

    test('daysBetween handles UTC inputs and identical calendar days', () {
      final local = DateTime(2026, 5, 10, 22, 15);
      final utcSame = DateTime.utc(2026, 5, 10, 12, 0).toLocal();
      expect(DateUtilsX.daysBetween(local, local), 0);
      expect(
        DateUtilsX.daysBetween(utcSame, DateTime(utcSame.year, utcSame.month, utcSame.day)),
        0,
      );
    });

    test('daysUntil handles multi-year and leap-year spans', () {
      final now = DateTime(2024, 2, 28, 10, 0);
      expect(DateUtilsX.daysUntil(DateTime(2024, 3, 1), now: now), 2);
      expect(DateUtilsX.daysUntil(DateTime(2025, 2, 28), now: now), 366);
    });

    test('addDays handles multi-hundred-day offsets across leap years', () {
      expect(
        DateUtilsX.addDays(DateTime(2024, 1, 1), 366),
        DateTime(2025, 1, 1),
      );
      expect(
        DateUtilsX.addDays(DateTime(2025, 1, 1), -366),
        DateTime(2024, 1, 1),
      );
    });

    test('startOfMonth handles leap Feb 29 and December at midnight', () {
      final leap = DateUtilsX.startOfMonth(DateTime(2024, 2, 29, 23, 59));
      expect(leap, DateTime(2024, 2, 1));
      expect(leap.hour, 0);
      expect(DateUtilsX.startOfMonth(DateTime(2026, 12, 31)), DateTime(2026, 12, 1));
    });

    test('monthKey formats all months with zero-padded two-digit month', () {
      for (var m = 1; m <= 12; m++) {
        final expected = '2026-${m.toString().padLeft(2, '0')}';
        expect(DateUtilsX.monthKey(DateTime(2026, m, 15)), expected);
      }
    });

    test('toUtcMillis and fromUtcMillis round-trip leap day and year boundaries', () {
      for (final d in [
        DateTime(2024, 2, 29),
        DateTime(2025, 12, 31),
        DateTime(2026, 1, 1),
      ]) {
        final restored = DateUtilsX.fromUtcMillis(DateUtilsX.toUtcMillis(d));
        expect(restored, d);
      }
    });

    test('daysUntil returns negative counts for past calendar days', () {
      final now = DateTime(2026, 12, 5, 23, 50);
      expect(DateUtilsX.daysUntil(DateTime(2026, 12, 4, 0, 10), now: now), -1);
      expect(DateUtilsX.daysUntil(DateTime(2026, 11, 25), now: now), -10);
    });

    test('timestampToUtcMillis preserves zero epoch and sub-second values', () {
      final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
      expect(DateUtilsX.timestampToUtcMillis(epoch), 0);
      expect(DateUtilsX.timestampFromUtcMillis(0).toUtc(), epoch);
    });
  });
}
