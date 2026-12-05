import '../database/packing_list_dao.dart';
import '../database/settings_dao.dart';
import '../database/trip_dao.dart';
import '../models/packing_list.dart';
import '../models/travel_mode.dart';
import '../models/trip.dart';
import '../models/trip_status.dart';
import 'reminder_service.dart';

/// Business logic for creating, updating, deleting, and querying trips.
class TripService {
  const TripService({
    required this.tripDao,
    required this.listDao,
    required this.settingsDao,
    required this.reminderService,
  });

  final TripDao tripDao;
  final PackingListDao listDao;
  final SettingsDao settingsDao;
  final ReminderService reminderService;

  /// Validates and persists a new [trip], creates an initial empty checklist,
  /// and schedules any applicable reminders.
  Future<Trip> createTrip(
    Trip trip, {
    bool createDefaultList = true,
    DateTime? now,
  }) async {
    final error = trip.validate();
    if (error != null) {
      throw ArgumentError(error);
    }

    final timestamp = now ?? DateTime.now();
    final saved = await tripDao.insert(
      trip.copyWith(createdAt: timestamp, updatedAt: timestamp),
    );

    if (createDefaultList) {
      await listDao.insert(
        PackingList(
          tripId: saved.id!,
          name: 'Main List',
          createdAt: timestamp,
          updatedAt: timestamp,
        ),
      );
    }

    final settings = await settingsDao.load();
    await reminderService.syncTripReminders(saved, settings, now: now);
    return saved;
  }

  /// Validates and updates an existing [trip], then resyncs its reminders.
  Future<Trip> updateTrip(Trip trip, {DateTime? now}) async {
    if (trip.id == null) {
      throw ArgumentError('Cannot update a trip without an id.');
    }
    final error = trip.validate();
    if (error != null) {
      throw ArgumentError(error);
    }

    final updated = trip.copyWith(updatedAt: now ?? DateTime.now());
    await tripDao.update(updated);

    final settings = await settingsDao.load();
    await reminderService.syncTripReminders(updated, settings, now: now);
    return updated;
  }

  /// Deletes a trip (cascading lists and items) and cancels its reminders.
  Future<void> deleteTrip(int tripId) async {
    await tripDao.delete(tripId);
    await reminderService.cancelTripReminders(tripId);
  }

  /// Fetches a single trip by [id], or null if missing.
  Future<Trip?> getTripById(int id) => tripDao.getById(id);

  /// Queries trips with optional search, travel mode, status, and sort order.
  Future<List<Trip>> getTrips({
    String query = '',
    TravelMode? travelMode,
    TripStatus? status,
    bool ascending = true,
    DateTime? now,
  }) {
    return tripDao.queryTrips(
      query: query,
      travelMode: travelMode,
      status: status,
      ascending: ascending,
      now: now,
    );
  }

  /// Returns trips starting within the next [days] days, sorted soonest first.
  Future<List<Trip>> getUpcomingTrips(int days, {DateTime? now}) {
    return tripDao.getUpcomingWithinDays(days, now: now);
  }

  /// Returns the soonest non-past trip (ongoing or upcoming) for the dashboard.
  Future<Trip?> getNextTrip({DateTime? now}) async {
    final ref = now ?? DateTime.now();
    final all = await tripDao.getAll(ascending: true);
    for (final trip in all) {
      if (trip.statusAt(ref) != TripStatus.past) {
        return trip;
      }
    }
    return null;
  }
}
