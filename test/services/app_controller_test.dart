import 'package:flutter_test/flutter_test.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/models/app_settings.dart';
import 'package:packmate/models/packing_category.dart';
import 'package:packmate/models/packing_item.dart';
import 'package:packmate/models/travel_mode.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/models/trip_status.dart';
import 'package:packmate/services/app_controller.dart';
import 'package:packmate/services/notification_scheduler.dart';
import 'package:packmate/services/template_catalog.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeScheduler implements NotificationScheduler {
  final Map<int, DateTime> scheduled = {};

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
    scheduled.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    scheduled.clear();
  }
}

void main() {
  sqfliteFfiInit();

  group('AppController', () {
    late DatabaseHelper dbHelper;
    late _FakeScheduler scheduler;
    late AppController controller;
    late DateTime fixedNow;

    setUp(() async {
      fixedNow = DateTime(2026, 12, 5, 9, 0);
      dbHelper = DatabaseHelper(
        databaseFactoryOverride: databaseFactoryFfi,
        pathOverride: inMemoryDatabasePath,
      );
      scheduler = _FakeScheduler();
      controller = AppController.create(
        dbHelper: dbHelper,
        scheduler: scheduler,
        clock: () => fixedNow,
      );
      await controller.initialize();
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('starts empty with zero trips and empty stats', () {
      expect(controller.isInitialized, isTrue);
      expect(controller.trips, isEmpty);
      expect(controller.nextTrip, isNull);
      expect(controller.stats.totalTrips, 0);
    });

    test('coordinates trip, template, packing, stats, and clearAllData', () async {
      final trip = await controller.createTrip(
        Trip(
          name: 'Kyoto Trip',
          destination: 'Kyoto',
          startDate: DateTime(2026, 12, 10),
          travelMode: TravelMode.train,
        ),
      );
      expect(controller.trips.length, 1);
      expect(controller.nextTrip?.trip.id, trip.id);
      expect(controller.nextTrip?.nextReminder, isNotNull);

      final template = TemplateCatalog.findById('weekend_trip')!;
      final added = await controller.applyTemplate(
        tripId: trip.id!,
        template: template,
      );
      expect(added.length, template.items.length);
      expect(controller.nextTrip?.progress.totalCount, template.items.length);

      await controller.toggleItemPacked(added.first);
      expect(controller.nextTrip?.progress.packedCount, 1);
      expect(controller.stats.totalItemsPacked, 1);

      final filtered = controller.getFilteredTrips(
        query: 'kyoto',
        travelMode: TravelMode.train,
        status: TripStatus.upcoming,
      );
      expect(filtered.length, 1);
      expect(controller.getUpcomingSummaries(7).length, 1);

      final lists = await controller.packingService.getListsForTrip(trip.id!);
      final customItem = await controller.addPackingItem(
        PackingItem(
          listId: lists.first.id!,
          tripId: trip.id!,
          name: 'Umbrella',
          category: PackingCategory.other,
        ),
      );
      await controller.deletePackingItem(customItem.id!);
      expect(controller.nextTrip?.progress.totalCount, template.items.length);

      await controller.updateSettings(const AppSettings(remindersEnabled: false));
      expect(scheduler.scheduled, isEmpty);

      await controller.clearAllData();
      expect(controller.trips, isEmpty);
      expect(controller.stats.totalTrips, 0);
    });

    test('initialize is idempotent and exposes configured clock', () async {
      await controller.initialize();
      expect(controller.isInitialized, isTrue);
      expect(controller.isLoading, isFalse);
      expect(controller.now, fixedNow);
    });

    test('getTripSummaryById returns matching summary or null', () async {
      final trip = await controller.createTrip(
        Trip(
          name: 'Rome',
          destination: 'Italy',
          startDate: DateTime(2026, 12, 15),
        ),
      );
      expect(controller.getTripSummaryById(trip.id!)?.trip.name, 'Rome');
      expect(controller.getTripSummaryById(9999), isNull);
    });

    test('updateTrip and deleteTrip refresh trips, nextTrip, and stats', () async {
      final t1 = await controller.createTrip(
        Trip(
          name: 'First',
          destination: 'Paris',
          startDate: DateTime(2026, 12, 10),
        ),
      );
      final t2 = await controller.createTrip(
        Trip(
          name: 'Second',
          destination: 'London',
          startDate: DateTime(2026, 12, 20),
        ),
      );
      expect(controller.nextTrip?.trip.id, t1.id);

      await controller.updateTrip(t1.copyWith(name: 'First Updated'));
      expect(controller.getTripSummaryById(t1.id!)?.trip.name, 'First Updated');

      await controller.deleteTrip(t1.id!);
      expect(controller.trips.length, 1);
      expect(controller.nextTrip?.trip.id, t2.id);
      expect(controller.stats.totalTrips, 1);
    });

    test('create, rename, delete packing list, packAllInCategory, and resetList update progress', () async {
      final trip = await controller.createTrip(
        Trip(
          name: 'Alps',
          destination: 'Switzerland',
          startDate: DateTime(2026, 12, 12),
        ),
      );
      final customList = await controller.createPackingList(trip.id!, 'Ski Gear');
      final renamed = await controller.renamePackingList(customList, 'Alpine Gear');
      expect(renamed.name, 'Alpine Gear');

      final goggles = await controller.addPackingItem(
        PackingItem(
          listId: renamed.id!,
          tripId: trip.id!,
          name: 'Goggles',
          category: PackingCategory.clothes,
        ),
      );
      await controller.updatePackingItem(goggles.copyWith(quantity: 2));
      expect(controller.getTripSummaryById(trip.id!)?.progress.totalCount, 1);

      await controller.packAllInCategory(renamed.id!, PackingCategory.clothes);
      expect(controller.getTripSummaryById(trip.id!)?.progress.packedCount, 1);

      await controller.resetList(renamed.id!);
      expect(controller.getTripSummaryById(trip.id!)?.progress.packedCount, 0);

      await controller.deletePackingList(renamed.id!);
      expect(controller.getTripSummaryById(trip.id!)?.progress.totalCount, 0);
    });

    test('getFilteredTrips supports descending order and getUpcomingSummaries respects windows', () async {
      await controller.createTrip(
        Trip(
          name: 'Past',
          destination: 'Madrid',
          startDate: DateTime(2026, 11, 20),
          endDate: DateTime(2026, 11, 22),
          travelMode: TravelMode.flight,
        ),
      );
      await controller.createTrip(
        Trip(
          name: 'Soon',
          destination: 'Austin',
          startDate: DateTime(2026, 12, 8),
          travelMode: TravelMode.road,
        ),
      );
      await controller.createTrip(
        Trip(
          name: 'Later',
          destination: 'Denver',
          startDate: DateTime(2026, 12, 24),
          travelMode: TravelMode.road,
        ),
      );

      final desc = controller.getFilteredTrips(ascending: false);
      expect(desc.map((s) => s.trip.name), ['Later', 'Soon', 'Past']);

      expect(controller.getUpcomingSummaries(7).map((s) => s.trip.name), ['Soon']);
      expect(controller.getUpcomingSummaries(30).map((s) => s.trip.name), ['Soon', 'Later']);
    });

    test('notifies ChangeNotifier listeners on mutations and refresh', () async {
      var notifications = 0;
      controller.addListener(() => notifications++);

      final trip = await controller.createTrip(
        Trip(
          name: 'Listener Trip',
          destination: 'Vienna',
          startDate: DateTime(2026, 12, 14),
        ),
      );
      expect(notifications, greaterThanOrEqualTo(1));
      final beforeRefresh = notifications;
      await controller.refresh();
      expect(notifications, greaterThan(beforeRefresh));
      await controller.deleteTrip(trip.id!);
      expect(controller.trips, isEmpty);
    });

    test('getFilteredTrips matches destination case-insensitively with whitespace', () async {
      await controller.createTrip(
        Trip(
          name: 'Spring Escape',
          destination: 'Lisbon, Portugal',
          startDate: DateTime(2026, 12, 10),
          travelMode: TravelMode.flight,
        ),
      );
      await controller.createTrip(
        Trip(
          name: 'City Hop',
          destination: 'Berlin',
          startDate: DateTime(2026, 12, 15),
          travelMode: TravelMode.train,
        ),
      );

      final matches = controller.getFilteredTrips(query: '  PORTUGAL  ');
      expect(matches.map((s) => s.trip.name), ['Spring Escape']);
    });

    test('getFilteredTrips combines query, travelMode, and status filters', () async {
      await controller.createTrip(
        Trip(
          name: 'Past Flight',
          destination: 'Rome',
          startDate: DateTime(2026, 11, 20),
          endDate: DateTime(2026, 11, 22),
          travelMode: TravelMode.flight,
        ),
      );
      await controller.createTrip(
        Trip(
          name: 'Future Flight',
          destination: 'Rome',
          startDate: DateTime(2026, 12, 18),
          travelMode: TravelMode.flight,
        ),
      );
      await controller.createTrip(
        Trip(
          name: 'Future Train',
          destination: 'Rome',
          startDate: DateTime(2026, 12, 20),
          travelMode: TravelMode.train,
        ),
      );

      final filtered = controller.getFilteredTrips(
        query: 'rome',
        travelMode: TravelMode.flight,
        status: TripStatus.upcoming,
      );
      expect(filtered.map((s) => s.trip.name), ['Future Flight']);
    });

    test('getUpcomingSummaries includes today and day N boundary and excludes ongoing', () async {
      await controller.createTrip(
        Trip(
          name: 'Already Started',
          destination: 'Prague',
          startDate: DateTime(2026, 12, 3),
          endDate: DateTime(2026, 12, 7),
        ),
      );
      await controller.createTrip(
        Trip(
          name: 'Starts Today',
          destination: 'Munich',
          startDate: DateTime(2026, 12, 5),
        ),
      );
      await controller.createTrip(
        Trip(
          name: 'Day 7 Boundary',
          destination: 'Zurich',
          startDate: DateTime(2026, 12, 12),
        ),
      );
      await controller.createTrip(
        Trip(
          name: 'Day 8 Outside',
          destination: 'Geneva',
          startDate: DateTime(2026, 12, 13),
        ),
      );

      expect(
        controller.getUpcomingSummaries(7).map((s) => s.trip.name),
        ['Starts Today', 'Day 7 Boundary'],
      );
    });

    test('nextTrip selects ongoing trip ahead of upcoming trip', () async {
      await controller.createTrip(
        Trip(
          name: 'Ongoing',
          destination: 'Amsterdam',
          startDate: DateTime(2026, 12, 4),
          endDate: DateTime(2026, 12, 6),
        ),
      );
      await controller.createTrip(
        Trip(
          name: 'Upcoming',
          destination: 'Brussels',
          startDate: DateTime(2026, 12, 9),
        ),
      );

      expect(controller.nextTrip?.trip.name, 'Ongoing');
    });

    test('nextTrip is null when only past trips exist', () async {
      await controller.createTrip(
        Trip(
          name: 'Past',
          destination: 'Oslo',
          startDate: DateTime(2026, 11, 1),
          endDate: DateTime(2026, 11, 3),
        ),
      );
      expect(controller.nextTrip, isNull);
    });

    test('updateSettings recomputes nextReminder on loaded trip summaries', () async {
      final trip = await controller.createTrip(
        Trip(
          name: 'Madrid',
          destination: 'Spain',
          startDate: DateTime(2026, 12, 20),
        ),
      );
      expect(
        controller.getTripSummaryById(trip.id!)?.nextReminder?.scheduledAt,
        DateTime(2026, 12, 17, 9, 0),
      );

      await controller.updateSettings(
        const AppSettings(remindersEnabled: true, reminderLeadDays: 7),
      );
      expect(
        controller.getTripSummaryById(trip.id!)?.nextReminder?.scheduledAt,
        DateTime(2026, 12, 13, 9, 0),
      );
    });

    test('applyTemplate creates list when trip has none and updates progress', () async {
      final trip = await controller.createTrip(
        Trip(
          name: 'No List Trip',
          destination: 'Dublin',
          startDate: DateTime(2026, 12, 16),
        ),
      );
      final initialLists = await controller.packingService.getListsForTrip(
        trip.id!,
      );
      await controller.deletePackingList(initialLists.single.id!);

      final template = TemplateCatalog.findById('business_trip')!;
      final inserted = await controller.applyTemplate(
        tripId: trip.id!,
        template: template,
      );
      expect(inserted.length, template.items.length);
      expect(
        controller.getTripSummaryById(trip.id!)?.progress.totalCount,
        template.items.length,
      );
    });

    test('clearAllData resets settings to defaults and clears nextTrip', () async {
      await controller.createTrip(
        Trip(
          name: 'Temp',
          destination: 'Athens',
          startDate: DateTime(2026, 12, 22),
        ),
      );
      await controller.updateSettings(
        const AppSettings(remindersEnabled: false, reminderLeadDays: 14),
      );

      await controller.clearAllData();
      expect(controller.trips, isEmpty);
      expect(controller.nextTrip, isNull);
      expect(controller.settings, const AppSettings());
    });

    test('getUpcomingSummaries excludes trips when window is 0 and trip is tomorrow', () async {
      await controller.createTrip(
        Trip(
          name: 'Tomorrow',
          destination: 'Nice',
          startDate: DateTime(2026, 12, 6),
        ),
      );
      expect(controller.getUpcomingSummaries(0), isEmpty);
    });
  });
}
