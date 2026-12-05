import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/models/app_settings.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/models/trip_reminder_info.dart';
import 'package:packmate/services/notification_scheduler.dart';
import 'package:packmate/services/reminder_service.dart';

class FakeNotificationScheduler implements NotificationScheduler {
  final Map<int, DateTime> scheduled = {};
  final Map<int, String> scheduledTitles = {};
  final Map<int, String> scheduledBodies = {};
  final Map<int, String?> scheduledPayloads = {};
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
    scheduledTitles[id] = title;
    scheduledBodies[id] = body;
    scheduledPayloads[id] = payload;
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

    test('respects master toggle, evening toggle, and trip cancellation', () async {
      final now = DateTime(2026, 12, 1, 8, 0);
      final trip = Trip(
        id: 8,
        name: 'Rome',
        destination: 'Italy',
        startDate: DateTime(2026, 12, 12),
      );

      await service.syncTripReminders(
        trip,
        const AppSettings(
          remindersEnabled: true,
          reminderLeadDays: 3,
          eveningBeforeReminderEnabled: false,
        ),
        now: now,
      );
      expect(
        scheduler.scheduled.keys,
        [ReminderService.leadNotificationId(8)],
      );

      await service.cancelTripReminders(8);
      expect(scheduler.scheduled, isEmpty);

      await service.syncTripReminders(
        trip,
        const AppSettings(remindersEnabled: false),
        now: now,
      );
      expect(scheduler.scheduled, isEmpty);
    });

    test('rescheduleAllTrips clears stale schedules and applies new lead days', () async {
      final now = DateTime(2026, 12, 1, 8, 0);
      final trips = [
        Trip(
          id: 1,
          name: 'Trip 1',
          destination: 'Lisbon',
          startDate: DateTime(2026, 12, 10),
        ),
        Trip(
          id: 2,
          name: 'Trip 2',
          destination: 'Madrid',
          startDate: DateTime(2026, 12, 2),
        ),
      ];

      await service.rescheduleAllTrips(
        trips,
        const AppSettings(remindersEnabled: true, reminderLeadDays: 7),
        now: now,
      );
      expect(scheduler.cancelAllCount, 1);
      // Trip 1: 7 days before Dec 10 is Dec 3 (future) + Dec 9 eve (future)
      // Trip 2: 7 days before Dec 2 is past; eve Nov 30 is past; only Dec 1 19:00? Nov 30 is past.
      expect(
        scheduler.scheduled[ReminderService.leadNotificationId(1)],
        DateTime(2026, 12, 3, 9, 0),
      );
      expect(
        scheduler.scheduled[ReminderService.eveningNotificationId(1)],
        DateTime(2026, 12, 9, 19, 0),
      );
      expect(
        scheduler.scheduled.containsKey(ReminderService.leadNotificationId(2)),
        isFalse,
      );

      await service.rescheduleAllTrips(
        trips,
        const AppSettings(remindersEnabled: false),
        now: now,
      );
      expect(scheduler.scheduled, isEmpty);
    });

    test('assigns distinct deterministic notification ids per trip', () {
      expect(ReminderService.leadNotificationId(1), 11);
      expect(ReminderService.eveningNotificationId(1), 12);
      expect(ReminderService.leadNotificationId(2), 21);
      expect(ReminderService.eveningNotificationId(2), 22);
      expect(
        ReminderService.leadNotificationId(1),
        isNot(ReminderService.eveningNotificationId(1)),
      );
    });

    test('returns empty and skips scheduling when trip has null id', () async {
      final unsaved = Trip(
        name: 'Unsaved',
        destination: 'Oslo',
        startDate: DateTime(2026, 12, 20),
      );
      expect(
        service.computeRemindersForTrip(
          unsaved,
          const AppSettings(),
          now: DateTime(2026, 12, 5),
        ),
        isEmpty,
      );
      await service.syncTripReminders(
        unsaved,
        const AppSettings(),
        now: DateTime(2026, 12, 5),
      );
      expect(scheduler.scheduled, isEmpty);
    });

    test('does not schedule reminder when scheduledAt equals now exactly', () async {
      final trip = Trip(
        id: 4,
        name: 'Exact Boundary',
        destination: 'Prague',
        startDate: DateTime(2026, 12, 10),
      );
      const settings = AppSettings(
        reminderLeadDays: 3,
        eveningBeforeReminderEnabled: false,
        reminderHour: 9,
      );
      final exactTime = DateTime(2026, 12, 7, 9, 0);
      final computed = service.computeRemindersForTrip(
        trip,
        settings,
        now: exactTime,
      );
      expect(computed, isEmpty);
    });

    test('sorts reminders chronologically when leadTime is after eveningBefore', () {
      final trip = Trip(
        id: 9,
        name: 'Sorted',
        destination: 'Zurich',
        startDate: DateTime(2026, 12, 10),
      );
      const settings = AppSettings(
        reminderLeadDays: 1,
        reminderHour: 21,
        eveningBeforeReminderEnabled: true,
        eveningReminderHour: 19,
      );
      final reminders = service.computeRemindersForTrip(
        trip,
        settings,
        now: DateTime(2026, 12, 1, 8, 0),
      );
      expect(reminders.length, 2);
      expect(reminders[0].kind, ReminderKind.eveningBefore);
      expect(reminders[1].kind, ReminderKind.leadTime);
      expect(reminders[1].title, 'Sorted starts tomorrow');
    });

    test('cancelAllReminders delegates to scheduler cancelAll', () async {
      await service.cancelAllReminders();
      expect(scheduler.cancelAllCount, 1);
    });

    test('nextReminderForTrip returns null when all reminders are in past', () {
      final pastTrip = Trip(
        id: 3,
        name: 'Old Trip',
        destination: 'Athens',
        startDate: DateTime(2026, 11, 10),
      );
      expect(
        service.nextReminderForTrip(
          pastTrip,
          const AppSettings(),
          now: DateTime(2026, 12, 5),
        ),
        isNull,
      );
    });

    test('syncTripReminders sends expected title, body, and trip payload', () async {
      final trip = Trip(
        id: 12,
        name: 'Kyoto Escape',
        destination: 'Kyoto, Japan',
        startDate: DateTime(2026, 12, 20),
      );
      const settings = AppSettings(
        remindersEnabled: true,
        reminderLeadDays: 5,
        eveningBeforeReminderEnabled: true,
      );

      await service.syncTripReminders(
        trip,
        settings,
        now: DateTime(2026, 12, 10, 8, 0),
      );

      final leadId = ReminderService.leadNotificationId(12);
      final eveId = ReminderService.eveningNotificationId(12);
      expect(scheduler.scheduledTitles[leadId], 'Kyoto Escape starts in 5 days');
      expect(scheduler.scheduledBodies[leadId], contains('Kyoto, Japan'));
      expect(scheduler.scheduledPayloads[leadId], 'trip:12');
      expect(
        scheduler.scheduledTitles[eveId],
        'Packing deadline tonight: Kyoto Escape',
      );
      expect(
        scheduler.scheduledBodies[eveId],
        contains('Departure to Kyoto, Japan is tomorrow'),
      );
      expect(scheduler.scheduledPayloads[eveId], 'trip:12');
    });

    test('syncTripReminders cancels prior reminders even when none remain in future', () async {
      final trip = Trip(
        id: 7,
        name: 'Weekend',
        destination: 'Goa',
        startDate: DateTime(2026, 12, 10),
      );
      await service.syncTripReminders(
        trip,
        const AppSettings(reminderLeadDays: 3),
        now: DateTime(2026, 12, 1),
      );
      expect(scheduler.scheduled.length, 2);

      await service.syncTripReminders(
        trip,
        const AppSettings(remindersEnabled: false),
        now: DateTime(2026, 12, 1),
      );
      expect(scheduler.scheduled, isEmpty);
      expect(
        scheduler.cancelledIds,
        containsAll([
          ReminderService.leadNotificationId(7),
          ReminderService.eveningNotificationId(7),
        ]),
      );
    });

    test('schedules only evening-before reminder when lead-time already passed', () {
      final trip = Trip(
        id: 15,
        name: 'Alps',
        destination: 'Innsbruck',
        startDate: DateTime(2026, 12, 10),
      );
      const settings = AppSettings(
        remindersEnabled: true,
        reminderLeadDays: 7,
        eveningBeforeReminderEnabled: true,
        eveningReminderHour: 20,
      );
      final reminders = service.computeRemindersForTrip(
        trip,
        settings,
        now: DateTime(2026, 12, 8, 12, 0),
      );
      expect(reminders.length, 1);
      expect(reminders.single.kind, ReminderKind.eveningBefore);
      expect(reminders.single.scheduledAt, DateTime(2026, 12, 9, 20, 0));
    });

    test('supports 14-day lead time and custom reminder hours', () {
      final trip = Trip(
        id: 21,
        name: 'Iceland',
        destination: 'Reykjavik',
        startDate: DateTime(2026, 12, 30),
      );
      const settings = AppSettings(
        remindersEnabled: true,
        reminderLeadDays: 14,
        eveningBeforeReminderEnabled: false,
        reminderHour: 6,
      );
      final reminders = service.computeRemindersForTrip(
        trip,
        settings,
        now: DateTime(2026, 12, 5, 10, 0),
      );
      expect(reminders.length, 1);
      expect(reminders.single.scheduledAt, DateTime(2026, 12, 16, 6, 0));
      expect(reminders.single.title, 'Iceland starts in 14 days');
    });

    test('cancelTripReminders cancels both lead and evening notification ids', () async {
      await service.cancelTripReminders(42);
      expect(
        scheduler.cancelledIds,
        [
          ReminderService.leadNotificationId(42),
          ReminderService.eveningNotificationId(42),
        ],
      );
    });

    test('rescheduleAllTrips with empty list cancels all and schedules nothing', () async {
      await service.rescheduleAllTrips(
        const [],
        const AppSettings(remindersEnabled: true),
        now: DateTime(2026, 12, 5),
      );
      expect(scheduler.cancelAllCount, 1);
      expect(scheduler.scheduled, isEmpty);
    });
  });
}
