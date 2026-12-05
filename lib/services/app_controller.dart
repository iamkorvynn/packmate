import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../database/packing_item_dao.dart';
import '../database/packing_list_dao.dart';
import '../database/settings_dao.dart';
import '../database/trip_dao.dart';
import '../models/app_settings.dart';
import '../models/app_stats.dart';
import '../models/packing_category.dart';
import '../models/packing_item.dart';
import '../models/packing_list.dart';
import '../models/packing_progress.dart';
import '../models/packing_template.dart';
import '../models/travel_mode.dart';
import '../models/trip.dart';
import '../models/trip_reminder_info.dart';
import '../models/trip_status.dart';
import '../utils/date_utils.dart';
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

  /// Filters loaded trip summaries by [query], [travelMode], [status], and sort order.
  List<TripSummary> getFilteredTrips({
    String query = '',
    TravelMode? travelMode,
    TripStatus? status,
    bool ascending = true,
  }) {
    final currentNow = _clock();
    final trimmed = query.trim().toLowerCase();
    final filtered = _trips.where((summary) {
      final trip = summary.trip;
      if (trimmed.isNotEmpty) {
        final matchName = trip.name.toLowerCase().contains(trimmed);
        final matchDest = trip.destination.toLowerCase().contains(trimmed);
        if (!matchName && !matchDest) return false;
      }
      if (travelMode != null && trip.travelMode != travelMode) return false;
      if (status != null && trip.statusAt(currentNow) != status) return false;
      return true;
    }).toList();

    if (!ascending) {
      return filtered.reversed.toList();
    }
    return filtered;
  }

  /// Returns trip summaries starting within the next [days] local calendar days.
  List<TripSummary> getUpcomingSummaries(int days) {
    final currentNow = _clock();
    final today = DateUtilsX.localDay(currentNow);
    final limit = DateUtilsX.addDays(today, days);
    return _trips.where((summary) {
      final start = summary.trip.startDate;
      return !start.isBefore(today) && !start.isAfter(limit);
    }).toList();
  }

  /// Finds a loaded [TripSummary] by [tripId], or null if missing.
  TripSummary? getTripSummaryById(int tripId) {
    for (final summary in _trips) {
      if (summary.trip.id == tripId) return summary;
    }
    return null;
  }

  Future<Trip> createTrip(Trip trip) async {
    final saved = await tripService.createTrip(trip, now: _clock());
    await refresh();
    return saved;
  }

  Future<Trip> updateTrip(Trip trip) async {
    final updated = await tripService.updateTrip(trip, now: _clock());
    await refresh();
    return updated;
  }

  Future<void> deleteTrip(int tripId) async {
    await tripService.deleteTrip(tripId);
    await refresh();
  }

  Future<PackingList> createPackingList(int tripId, String name) async {
    final list = await packingService.createList(tripId, name, now: _clock());
    await refresh();
    return list;
  }

  Future<PackingList> renamePackingList(PackingList list, String name) async {
    final updated = await packingService.renameList(list, name, now: _clock());
    await refresh();
    return updated;
  }

  Future<void> deletePackingList(int listId) async {
    await packingService.deleteList(listId);
    await refresh();
  }

  Future<PackingItem> addPackingItem(PackingItem item) async {
    final added = await packingService.addItem(item, now: _clock());
    await refresh();
    return added;
  }

  Future<PackingItem> updatePackingItem(PackingItem item) async {
    final updated = await packingService.updateItem(item, now: _clock());
    await refresh();
    return updated;
  }

  Future<void> deletePackingItem(int itemId) async {
    await packingService.deleteItem(itemId);
    await refresh();
  }

  Future<PackingItem> toggleItemPacked(PackingItem item) async {
    final toggled = await packingService.toggleItemPacked(item, now: _clock());
    await refresh();
    return toggled;
  }

  Future<void> packAllInCategory(int listId, PackingCategory category) async {
    await packingService.packAllInCategory(listId, category, now: _clock());
    await refresh();
  }

  Future<void> resetList(int listId) async {
    await packingService.resetList(listId, now: _clock());
    await refresh();
  }

  Future<List<PackingItem>> applyTemplate({
    required int tripId,
    required PackingTemplate template,
    int? listId,
  }) async {
    final inserted = await packingService.applyTemplate(
      tripId: tripId,
      template: template,
      listId: listId,
      now: _clock(),
    );
    await refresh();
    return inserted;
  }

  Future<void> updateSettings(AppSettings updated) async {
    await settingsService.updateSettings(updated, now: _clock());
    await refresh();
  }

  Future<void> clearAllData() async {
    await settingsService.clearAllData();
    await refresh();
  }
}
