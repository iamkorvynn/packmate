import '../models/app_settings.dart';
import '../models/trip.dart';
import '../models/trip_reminder_info.dart';
import '../utils/date_utils.dart';
import '../utils/formatters.dart';
import 'notification_scheduler.dart';

/// Computes, schedules, and cancels local reminders for trips.
class ReminderService {
  const ReminderService(this._scheduler);

  final NotificationScheduler _scheduler;

  /// Deterministic notification id for a trip's lead-time reminder.
  static int leadNotificationId(int tripId) => tripId * 10 + 1;

  /// Deterministic notification id for a trip's evening-before reminder.
  static int eveningNotificationId(int tripId) => tripId * 10 + 2;

  /// Computes future [TripReminderInfo] entries for [trip] under [settings].
  List<TripReminderInfo> computeRemindersForTrip(
    Trip trip,
    AppSettings settings, {
    DateTime? now,
  }) {
    final tripId = trip.id;
    if (!settings.remindersEnabled || tripId == null) return const [];

    final reference = now ?? DateTime.now();
    final reminders = <TripReminderInfo>[];

    final leadDay = DateUtilsX.addDays(
      trip.startDate,
      -settings.reminderLeadDays,
    );
    final leadScheduledAt = DateTime(
      leadDay.year,
      leadDay.month,
      leadDay.day,
      settings.reminderHour,
    );
    if (leadScheduledAt.isAfter(reference)) {
      final leadLabel = settings.reminderLeadDays == 0
          ? 'today'
          : settings.reminderLeadDays == 1
          ? 'tomorrow'
          : 'in ${settings.reminderLeadDays} days';
      reminders.add(
        TripReminderInfo(
          notificationId: leadNotificationId(tripId),
          tripId: tripId,
          kind: ReminderKind.leadTime,
          scheduledAt: leadScheduledAt,
          title: '${trip.name} starts $leadLabel',
          body:
              '${trip.destination} (${DateFormatter.formatDate(trip.startDate)}) — check your packing list.',
        ),
      );
    }

    if (settings.eveningBeforeReminderEnabled) {
      final eveDay = DateUtilsX.addDays(trip.startDate, -1);
      final eveScheduledAt = DateTime(
        eveDay.year,
        eveDay.month,
        eveDay.day,
        settings.eveningReminderHour,
      );
      if (eveScheduledAt.isAfter(reference)) {
        reminders.add(
          TripReminderInfo(
            notificationId: eveningNotificationId(tripId),
            tripId: tripId,
            kind: ReminderKind.eveningBefore,
            scheduledAt: eveScheduledAt,
            title: 'Packing deadline tonight: ${trip.name}',
            body:
                'Departure to ${trip.destination} is tomorrow. Finish packing tonight!',
          ),
        );
      }
    }

    reminders.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return reminders;
  }

  /// Replaces any existing reminders for [trip] according to [settings].
  Future<void> syncTripReminders(
    Trip trip,
    AppSettings settings, {
    DateTime? now,
  }) async {
    final tripId = trip.id;
    if (tripId == null) return;

    await cancelTripReminders(tripId);
    final reminders = computeRemindersForTrip(trip, settings, now: now);
    for (final reminder in reminders) {
      await _scheduler.schedule(
        id: reminder.notificationId,
        title: reminder.title,
        body: reminder.body,
        scheduledAt: reminder.scheduledAt,
        payload: 'trip:$tripId',
      );
    }
  }

  /// Cancels all scheduled reminders belonging to [tripId].
  Future<void> cancelTripReminders(int tripId) async {
    await _scheduler.cancel(leadNotificationId(tripId));
    await _scheduler.cancel(eveningNotificationId(tripId));
  }

  /// Returns the earliest future reminder for [trip], or null if none apply.
  TripReminderInfo? nextReminderForTrip(
    Trip trip,
    AppSettings settings, {
    DateTime? now,
  }) {
    final reminders = computeRemindersForTrip(trip, settings, now: now);
    if (reminders.isEmpty) return null;
    return reminders.first;
  }

  /// Recomputes and reschedules reminders across all [trips].
  Future<void> rescheduleAllTrips(
    List<Trip> trips,
    AppSettings settings, {
    DateTime? now,
  }) async {
    await _scheduler.cancelAll();
    if (!settings.remindersEnabled) return;
    for (final trip in trips) {
      await syncTripReminders(trip, settings, now: now);
    }
  }

  /// Cancels every scheduled notification.
  Future<void> cancelAllReminders() => _scheduler.cancelAll();
}
