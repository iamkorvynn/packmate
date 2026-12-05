/// Date conversion and local calendar-day utilities for PackMate.
///
/// Dates are persisted as UTC epoch milliseconds in SQLite and converted to
/// local calendar dates for display and day-difference calculations.
class DateUtilsX {
  const DateUtilsX._();

  /// Strips the time-of-day component, returning midnight in local time.
  static DateTime localDay(DateTime date) {
    final local = date.isUtc ? date.toLocal() : date;
    return DateTime(local.year, local.month, local.day);
  }

  /// Converts a local calendar date to UTC epoch milliseconds for SQLite storage.
  static int toUtcMillis(DateTime date) {
    final normalized = localDay(date);
    return normalized.toUtc().millisecondsSinceEpoch;
  }

  /// Restores a stored UTC epoch millisecond timestamp into a local calendar day.
  static DateTime fromUtcMillis(int utcMillis) {
    final local = DateTime.fromMillisecondsSinceEpoch(utcMillis, isUtc: true).toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// Converts a [DateTime] timestamp (such as createdAt/updatedAt) to UTC millis.
  static int timestampToUtcMillis(DateTime timestamp) {
    return timestamp.toUtc().millisecondsSinceEpoch;
  }

  /// Restores a stored UTC epoch millisecond timestamp into local [DateTime].
  static DateTime timestampFromUtcMillis(int utcMillis) {
    return DateTime.fromMillisecondsSinceEpoch(utcMillis, isUtc: true).toLocal();
  }

  /// Computes whole calendar days from [from] to [to] in local time.
  ///
  /// Uses UTC-normalized calendar dates so daylight saving transitions never
  /// skew the day count by an hour.
  static int daysBetween(DateTime from, DateTime to) {
    final fromDay = localDay(from);
    final toDay = localDay(to);
    final utcFrom = DateTime.utc(fromDay.year, fromDay.month, fromDay.day);
    final utcTo = DateTime.utc(toDay.year, toDay.month, toDay.day);
    return utcTo.difference(utcFrom).inDays;
  }

  /// Returns local calendar days from [now] (defaults to `DateTime.now()`)
  /// until [targetDate]. Negative values indicate past dates.
  static int daysUntil(DateTime targetDate, {DateTime? now}) {
    return daysBetween(now ?? DateTime.now(), targetDate);
  }

  /// Returns true when [a] and [b] fall on the same local calendar day.
  static bool isSameLocalDay(DateTime a, DateTime b) {
    final localA = localDay(a);
    final localB = localDay(b);
    return localA.year == localB.year &&
        localA.month == localB.month &&
        localA.day == localB.day;
  }

  /// Adds [days] calendar days to [date] in local time without DST drift.
  static DateTime addDays(DateTime date, int days) {
    final day = localDay(date);
    return DateTime(day.year, day.month, day.day + days);
  }

  /// Returns the first calendar day of [date]'s local month.
  static DateTime startOfMonth(DateTime date) {
    final day = localDay(date);
    return DateTime(day.year, day.month);
  }

  /// Formats [date] as a sortable `YYYY-MM` local month key.
  static String monthKey(DateTime date) {
    final day = localDay(date);
    final month = day.month.toString().padLeft(2, '0');
    return '${day.year}-$month';
  }
}
