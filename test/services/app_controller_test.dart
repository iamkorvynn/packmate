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
  });
}
