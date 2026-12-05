import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../database/packing_item_dao.dart';
import '../database/packing_list_dao.dart';
import '../database/settings_dao.dart';
import '../database/trip_dao.dart';
import '../models/app_settings.dart';
import '../models/app_stats.dart';
import '../models/packing_progress.dart';
import '../models/trip.dart';
import '../models/trip_reminder_info.dart';
import '../models/trip_status.dart';
import 'flutter_local_notification_scheduler.dart';
import 'notification_scheduler.dart';
import 'packing_service.dart';
import 'reminder_service.dart';
import 'settings_service.dart';
import 'stats_service.dart';
import 'trip_service.dart';

/// Bundles a [Trip] with its live [PackingProgress] and next reminder.
class TripSummary {
  const TripSummary({
    required this.trip,
    required this.progress,
    required this.nextReminder,
  });

  final Trip trip;
  final PackingProgress progress;
  final TripReminderInfo? nextReminder;
}

/// Central reactive state coordinator connecting SQLite services to the UI.
class AppController extends ChangeNotifier {
  AppController({
    required this.tripService,
    required this.packingService,
    required this.statsService,
    required this.settingsService,
    required this.reminderService,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Constructs a fully wired [AppController] using local SQLite and
  /// notification services (with optional test overrides).
  factory AppController.create({
    DatabaseHelper? dbHelper,
    NotificationScheduler? scheduler,
    DateTime Function()? clock,
  }) {
    final helper = dbHelper ?? DatabaseHelper();
    final notifScheduler = scheduler ?? FlutterLocalNotificationScheduler();
    final tripDao = TripDao(helper);
    final listDao = PackingListDao(helper);
    final itemDao = PackingItemDao(helper);
    final settingsDao = SettingsDao(helper);
    final reminderService = ReminderService(notifScheduler);

    return AppController(
      tripService: TripService(
        tripDao: tripDao,
        listDao: listDao,
        settingsDao: settingsDao,
        reminderService: reminderService,
      ),
      packingService: PackingService(listDao: listDao, itemDao: itemDao),
      statsService: StatsService(tripDao: tripDao, itemDao: itemDao),
      settingsService: SettingsService(
        dbHelper: helper,
        settingsDao: settingsDao,
        tripDao: tripDao,
        reminderService: reminderService,
      ),
      reminderService: reminderService,
      clock: clock,
    );
  }

  final TripService tripService;
  final PackingService packingService;
  final StatsService statsService;
  final SettingsService settingsService;
  final ReminderService reminderService;
  final DateTime Function() _clock;

  bool _initialized = false;
  bool _isLoading = false;
  List<TripSummary> _trips = const [];
  TripSummary? _nextTrip;
  AppStats _stats = AppStats.empty;
  AppSettings _settings = const AppSettings();

  bool get isInitialized => _initialized;
  bool get isLoading => _isLoading;
  List<TripSummary> get trips => _trips;
  TripSummary? get nextTrip => _nextTrip;
  AppStats get stats => _stats;
  AppSettings get settings => _settings;
  DateTime get now => _clock();

  /// Loads initial state from SQLite and ensures notification scheduling
  /// is initialized.
  Future<void> initialize() async {
    if (_initialized) return;
    _isLoading = true;
    notifyListeners();
    try {
      await refresh();
      _initialized = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Reloads trips, live packing progress, next trip, stats, and settings.
  Future<void> refresh() async {
    final currentNow = _clock();
    final loadedSettings = await settingsService.loadSettings();
    final allTrips = await tripService.getTrips(ascending: true, now: currentNow);
    final progressMap = await packingService.getAllTripProgressMap();
    final computedStats = await statsService.computeStats(now: currentNow);

    final summaries = allTrips.map((trip) {
      final progress = trip.id != null
          ? (progressMap[trip.id!] ?? PackingProgress.empty)
          : PackingProgress.empty;
      final nextReminder = reminderService.nextReminderForTrip(
        trip,
        loadedSettings,
        now: currentNow,
      );
      return TripSummary(
        trip: trip,
        progress: progress,
        nextReminder: nextReminder,
      );
    }).toList();

    TripSummary? nextSummary;
    for (final summary in summaries) {
      if (summary.trip.statusAt(currentNow) != TripStatus.past) {
        nextSummary = summary;
        break;
      }
    }

    _settings = loadedSettings;
    _trips = summaries;
    _nextTrip = nextSummary;
    _stats = computedStats;
    notifyListeners();
  }
}
