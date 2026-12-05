import 'package:intl/intl.dart';
import 'date_utils.dart';

/// Locale-aware date and countdown formatting helpers using `intl`.
class DateFormatter {
  const DateFormatter._();

  static final DateFormat _shortDate = DateFormat('MMM d, y');
  static final DateFormat _monthDay = DateFormat('MMM d');
  static final DateFormat _dayOnly = DateFormat('d');
  static final DateFormat _monthYear = DateFormat('MMMM y');
  static final DateFormat _dateTime = DateFormat('MMM d, y · h:mm a');

  /// Formats a single date in local time (e.g. `Dec 12, 2026`).
  static String formatDate(DateTime date) {
    return _shortDate.format(DateUtilsX.localDay(date));
  }

  /// Formats a trip date range cleanly in local time.
  ///
  /// Single-day trips (null or equal end date) render as a single date.
  static String formatRange(DateTime start, DateTime? end) {
    final s = DateUtilsX.localDay(start);
    if (end == null) return formatDate(s);
    final e = DateUtilsX.localDay(end);
    if (DateUtilsX.isSameLocalDay(s, e)) return formatDate(s);
    if (s.year == e.year && s.month == e.month) {
      return '${_monthDay.format(s)}–${_dayOnly.format(e)}, ${s.year}';
    }
    if (s.year == e.year) {
      return '${_monthDay.format(s)} – ${_monthDay.format(e)}, ${s.year}';
    }
    return '${_shortDate.format(s)} – ${_shortDate.format(e)}';
  }

  /// Formats a month and year header (e.g. `December 2026`).
  static String formatMonthYear(DateTime date) {
    return _monthYear.format(DateUtilsX.localDay(date));
  }

  /// Formats a reminder timestamp in local time.
  static String formatDateTime(DateTime dateTime) {
    final local = dateTime.isUtc ? dateTime.toLocal() : dateTime;
    return _dateTime.format(local);
  }

  /// Formats a human-readable countdown label for a trip's start and end dates.
  static String formatDaysToGo(
    DateTime startDate, {
    DateTime? endDate,
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final effectiveEnd = endDate ?? startDate;
    final daysToStart = DateUtilsX.daysUntil(startDate, now: reference);
    final daysToEnd = DateUtilsX.daysUntil(effectiveEnd, now: reference);

    if (daysToStart > 1) return 'In $daysToStart days';
    if (daysToStart == 1) return 'Tomorrow';
    if (daysToStart == 0) return 'Today';
    if (daysToEnd >= 0) return 'Ongoing';
    final daysAgo = -daysToEnd;
    return daysAgo == 1 ? '1 day ago' : '$daysAgo days ago';
  }
}

/// Formatting helpers for packing counts, percentages, and trip durations.
class ProgressFormatter {
  const ProgressFormatter._();

  /// Computes completion percentage in `0..100` from [packed] and [total].
  static int percentInt(int packed, int total) {
    if (total <= 0) return 0;
    final clamped = packed.clamp(0, total);
    return ((clamped / total) * 100).round();
  }

  /// Formats `packed / total` item count summary.
  static String formatRatio(int packed, int total) {
    return '$packed/$total packed';
  }

  /// Formats `packed / total (pct%)` summary.
  static String formatSummary(int packed, int total) {
    final pct = percentInt(packed, total);
    return '$packed/$total ($pct%)';
  }

  /// Formats a trip duration in days (e.g. `1 day`, `4 days`).
  static String formatDuration(int days) {
    return days == 1 ? '1 day' : '$days days';
  }
}
