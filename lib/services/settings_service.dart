import '../database/database_helper.dart';
import '../database/settings_dao.dart';
import '../database/trip_dao.dart';
import '../models/app_settings.dart';
import 'reminder_service.dart';

/// Coordinates reading/updating [AppSettings] and full data resets.
class SettingsService {
  const SettingsService({
    required this.dbHelper,
    required this.settingsDao,
    required this.tripDao,
    required this.reminderService,
  });

  final DatabaseHelper dbHelper;
  final SettingsDao settingsDao;
  final TripDao tripDao;
  final ReminderService reminderService;

  /// Loads current settings from SQLite.
  Future<AppSettings> loadSettings() => settingsDao.load();

  /// Saves [updated] settings and reschedules reminders for all trips.
  Future<AppSettings> updateSettings(
    AppSettings updated, {
    DateTime? now,
  }) async {
    await settingsDao.save(updated);
    final trips = await tripDao.getAll();
    await reminderService.rescheduleAllTrips(trips, updated, now: now);
    return updated;
  }

  /// Wipes all user data from SQLite and cancels every scheduled notification.
  Future<void> clearAllData() async {
    await reminderService.cancelAllReminders();
    await dbHelper.clearAllData();
  }
}
