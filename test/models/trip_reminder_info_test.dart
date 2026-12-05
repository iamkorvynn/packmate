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

    test('ReminderKind labels cover both reminder kinds', () {
      expect(ReminderKind.leadTime.label, 'Lead-time reminder');
      expect(ReminderKind.eveningBefore.label, 'Packing deadline');
    });

    test('value equality distinguishes notificationId, kind, scheduledAt, and text', () {
      final at = DateTime(2026, 12, 10, 9, 0);
      final base = TripReminderInfo(
        notificationId: 11,
        tripId: 1,
        kind: ReminderKind.leadTime,
        scheduledAt: at,
        title: 'Trip soon',
        body: 'Body',
      );
      expect(
        base ==
            TripReminderInfo(
              notificationId: 12,
              tripId: 1,
              kind: ReminderKind.leadTime,
              scheduledAt: at,
              title: 'Trip soon',
              body: 'Body',
            ),
        isFalse,
      );
      expect(
        base ==
            TripReminderInfo(
              notificationId: 11,
              tripId: 1,
              kind: ReminderKind.eveningBefore,
              scheduledAt: at,
              title: 'Trip soon',
              body: 'Body',
            ),
        isFalse,
      );
      expect(
        base ==
            TripReminderInfo(
              notificationId: 11,
              tripId: 1,
              kind: ReminderKind.leadTime,
              scheduledAt: DateTime(2026, 12, 11, 9, 0),
              title: 'Trip soon',
              body: 'Body',
            ),
        isFalse,
      );
    });

    test('value equality distinguishes tripId, title, and body', () {
      final at = DateTime(2026, 12, 10, 9, 0);
      final base = TripReminderInfo(
        notificationId: 11,
        tripId: 1,
        kind: ReminderKind.leadTime,
        scheduledAt: at,
        title: 'Title A',
        body: 'Body A',
      );
      expect(
        base ==
            TripReminderInfo(
              notificationId: 11,
              tripId: 2,
              kind: ReminderKind.leadTime,
              scheduledAt: at,
              title: 'Title A',
              body: 'Body A',
            ),
        isFalse,
      );
      expect(
        base ==
            TripReminderInfo(
              notificationId: 11,
              tripId: 1,
              kind: ReminderKind.leadTime,
              scheduledAt: at,
              title: 'Title B',
              body: 'Body A',
            ),
        isFalse,
      );
      expect(
        base ==
            TripReminderInfo(
              notificationId: 11,
              tripId: 1,
              kind: ReminderKind.leadTime,
              scheduledAt: at,
              title: 'Title A',
              body: 'Body B',
            ),
        isFalse,
      );
    });
  });
}
