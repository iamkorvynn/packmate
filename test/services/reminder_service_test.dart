import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/models/app_settings.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/models/trip_reminder_info.dart';
import 'package:packmate/services/notification_scheduler.dart';
import 'package:packmate/services/reminder_service.dart';

class FakeNotificationScheduler implements NotificationScheduler {
  final Map<int, DateTime> scheduled = {};
  final List<int> cancelledIds = [];
  int cancelAllCount = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    String? payload,
  }) async {
    scheduled[id] = scheduledAt;
  }

  @override
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
    scheduled.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCount++;
    scheduled.clear();
  }
}

void main() {
  group('ReminderService', () {
    late FakeNotificationScheduler scheduler;
    late ReminderService service;

    setUp(() {
      scheduler = FakeNotificationScheduler();
      service = ReminderService(scheduler);
    });

    test('schedules both lead-time and evening-before reminders when in future', () async {
      final now = DateTime(2026, 12, 1, 8, 0);
      final trip = Trip(
        id: 5,
        name: 'Tokyo',
        destination: 'Japan',
        startDate: DateTime(2026, 12, 10),
      );
      const settings = AppSettings(
        remindersEnabled: true,
        reminderLeadDays: 3,
        eveningBeforeReminderEnabled: true,
        reminderHour: 9,
        eveningReminderHour: 19,
      );

      await service.syncTripReminders(trip, settings, now: now);

      expect(
        scheduler.scheduled[ReminderService.leadNotificationId(5)],
        DateTime(2026, 12, 7, 9, 0),
      );
      expect(
        scheduler.scheduled[ReminderService.eveningNotificationId(5)],
        DateTime(2026, 12, 9, 19, 0),
      );

      final next = service.nextReminderForTrip(trip, settings, now: now);
      expect(next?.kind, ReminderKind.leadTime);
      expect(next?.scheduledAt, DateTime(2026, 12, 7, 9, 0));
    });

    test('skips reminders whose scheduled time is in the past', () async {
      final trip = Trip(
        id: 2,
        name: 'Same Day',
        destination: 'Austin',
        startDate: DateTime(2026, 12, 5),
      );
      const settings = AppSettings(
        remindersEnabled: true,
        reminderLeadDays: 0,
        eveningBeforeReminderEnabled: true,
        reminderHour: 9,
        eveningReminderHour: 19,
      );

      // Before 9 AM: today's reminder is in the future, evening-before was yesterday.
      await service.syncTripReminders(
        trip,
        settings,
        now: DateTime(2026, 12, 5, 8, 30),
      );
      expect(
        scheduler.scheduled.keys,
        [ReminderService.leadNotificationId(2)],
      );

      // After 9 AM: today's reminder is now in the past and must NOT be scheduled.
      await service.syncTripReminders(
        trip,
        settings,
        now: DateTime(2026, 12, 5, 10, 0),
      );
      expect(scheduler.scheduled, isEmpty);
    });
  });
}
