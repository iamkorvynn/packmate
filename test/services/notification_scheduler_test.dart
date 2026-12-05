import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/services/flutter_local_notification_scheduler.dart';
import 'package:packmate/services/notification_scheduler.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  group('TimezoneHelper', () {
    test('initializes timezone database and converts local DateTime', () {
      TimezoneHelper.ensureInitialized(timeZoneNameOverride: 'UTC');
      expect(tz.local, tz.UTC);

      final local = DateTime(2026, 12, 10, 9, 30);
      final tzDt = TimezoneHelper.toTzDateTime(local);
      expect(tzDt.toUtc(), local.toUtc());
      expect(tzDt.location, tz.local);
    });

    test('ensureInitialized handles unknown timezone override gracefully', () {
      TimezoneHelper.ensureInitialized(
        timeZoneNameOverride: 'Invalid/Zone_Name',
      );
      expect(tz.local, isNotNull);
    });

    test('supports named IANA timezone overrides and preserves UTC instant', () {
      TimezoneHelper.ensureInitialized(timeZoneNameOverride: 'Asia/Tokyo');
      expect(tz.local.name, 'Asia/Tokyo');

      final local = DateTime(2026, 12, 10, 19, 0);
      final tzDt = TimezoneHelper.toTzDateTime(local);
      expect(tzDt.location.name, 'Asia/Tokyo');
      expect(tzDt.millisecondsSinceEpoch, local.millisecondsSinceEpoch);
    });

    test('handles utc case-insensitive override and repeated initialization', () {
      TimezoneHelper.ensureInitialized(timeZoneNameOverride: 'utc');
      expect(tz.local, tz.UTC);
      TimezoneHelper.ensureInitialized();
      expect(tz.local, tz.UTC);
    });

    test('exposes notification channel metadata constants', () {
      expect(FlutterLocalNotificationScheduler.channelId, 'packmate_trip_reminders');
      expect(FlutterLocalNotificationScheduler.channelName, 'Trip Reminders');
      expect(
        FlutterLocalNotificationScheduler.channelDescription,
        contains('Upcoming trips'.toLowerCase()),
      );
    });
  });
}
