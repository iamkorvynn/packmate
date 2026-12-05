import 'package:flutter_test/flutter_test.dart';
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
  });
}
