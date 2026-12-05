import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/models/trip_reminder_info.dart';

void main() {
  group('TripReminderInfo', () {
    test('stores properties and supports value equality', () {
      final at = DateTime(2026, 12, 10, 9, 0);
      final a = TripReminderInfo(
        notificationId: 11,
        tripId: 1,
        kind: ReminderKind.leadTime,
        scheduledAt: at,
        title: 'Trip soon',
        body: '3 days until Tokyo',
      );
      final b = TripReminderInfo(
        notificationId: 11,
        tripId: 1,
        kind: ReminderKind.leadTime,
        scheduledAt: at,
        title: 'Trip soon',
        body: '3 days until Tokyo',
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(ReminderKind.eveningBefore.label, 'Packing deadline');
    });
  });
}
