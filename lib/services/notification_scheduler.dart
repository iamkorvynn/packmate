import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Initializes `timezone` data and selects an appropriate local location.
class TimezoneHelper {
  TimezoneHelper._();

  static bool _initialized = false;
  static bool _locationConfigured = false;

  /// Ensures the embedded timezone database is loaded and `tz.local` is set.
  static void ensureInitialized({String? timeZoneNameOverride}) {
    if (!_initialized) {
      tz_data.initializeTimeZones();
      _initialized = true;
    }

    if (timeZoneNameOverride != null) {
      if (timeZoneNameOverride.toUpperCase() == 'UTC') {
        tz.setLocalLocation(tz.UTC);
        _locationConfigured = true;
        return;
      }
      final loc = tz.timeZoneDatabase.locations[timeZoneNameOverride];
      if (loc != null) {
        tz.setLocalLocation(loc);
        _locationConfigured = true;
        return;
      }
    }

    if (_locationConfigured) return;

    final now = DateTime.now();
    final direct = tz.timeZoneDatabase.locations[now.timeZoneName];
    if (direct != null) {
      tz.setLocalLocation(direct);
      _locationConfigured = true;
      return;
    }

    for (final location in tz.timeZoneDatabase.locations.values) {
      if (location.currentTimeZone.offset == now.timeZoneOffset) {
        tz.setLocalLocation(location);
        _locationConfigured = true;
        return;
      }
    }

    tz.setLocalLocation(tz.UTC);
    _locationConfigured = true;
  }

  /// Converts a local [DateTime] into a [tz.TZDateTime] in `tz.local`.
  static tz.TZDateTime toTzDateTime(DateTime localDateTime) {
    ensureInitialized();
    return tz.TZDateTime.from(localDateTime.toUtc(), tz.local);
  }
}

/// Abstraction over local notification scheduling for testability.
abstract class NotificationScheduler {
  /// Initializes the underlying notification plugin/platform.
  Future<void> initialize();

  /// Schedules a notification at [scheduledAt] (local time).
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    String? payload,
  });

  /// Cancels a previously scheduled notification with [id].
  Future<void> cancel(int id);

  /// Cancels all scheduled notifications.
  Future<void> cancelAll();
}
