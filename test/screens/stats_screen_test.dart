import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/models/packing_category.dart';
import 'package:packmate/models/packing_item.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/screens/stats_screen.dart';
import 'package:packmate/services/app_controller.dart';
import 'package:packmate/services/notification_scheduler.dart';
import 'package:packmate/theme/app_theme.dart';
import 'package:packmate/widgets/packing_progress_ring.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeScheduler implements NotificationScheduler {
  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> initialize() async {}

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    String? payload,
  }) async {}
}

void main() {
  sqfliteFfiInit();

  group('StatsScreen', () {
    late DatabaseHelper dbHelper;
    late AppController controller;

    setUp(() {
      dbHelper = DatabaseHelper(
        databaseFactoryOverride: databaseFactoryFfi,
        pathOverride: inMemoryDatabasePath,
      );
      controller = AppController.create(
        dbHelper: dbHelper,
        scheduler: _FakeScheduler(),
        clock: () => DateTime(2026, 12, 5, 9, 0),
      );
    });

    tearDown(() async {
      await dbHelper.close();
    });

    testWidgets('shows empty state when no trips exist', (tester) async {
      await tester.runAsync(() => controller.initialize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: StatsScreen(controller: controller),
        ),
      );

      expect(find.text('No stats yet'), findsOneWidget);
    });

    testWidgets('displays summary totals, top destination, categories, and months', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        final pastTrip = await controller.createTrip(
          Trip(
            name: 'Past Lisbon',
            destination: 'Lisbon',
            startDate: DateTime(2026, 11, 10),
            endDate: DateTime(2026, 11, 12),
          ),
        );
        final upcomingTrip = await controller.createTrip(
          Trip(
            name: 'Next Lisbon',
            destination: 'Lisbon',
            startDate: DateTime(2026, 12, 18),
          ),
        );
        final lists = await controller.packingService.getListsForTrip(
          upcomingTrip.id!,
        );
        await controller.addPackingItem(
          PackingItem(
            listId: lists.first.id!,
            tripId: upcomingTrip.id!,
            name: 'Passport',
            category: PackingCategory.documents,
            isPacked: true,
          ),
        );
        final pastLists = await controller.packingService.getListsForTrip(
          pastTrip.id!,
        );
        await controller.addPackingItem(
          PackingItem(
            listId: pastLists.first.id!,
            tripId: pastTrip.id!,
            name: 'Coat',
            category: PackingCategory.clothes,
            isPacked: false,
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: StatsScreen(controller: controller),
        ),
      );

      expect(find.text('Total trips'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('Overall Completion'), findsOneWidget);
      expect(find.byType(PackingProgressRing), findsOneWidget);
      expect(find.text('Lisbon'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pump();
      expect(find.text('Items packed by category'), findsOneWidget);
      expect(find.text('Monthly trip counts'), findsOneWidget);
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('December 2026'), findsOneWidget);
    });

    testWidgets('renders all 7 categories and singular trip labels accurately', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        final trip = await controller.createTrip(
          Trip(
            name: 'Solo Trip',
            destination: 'Reykjavik',
            startDate: DateTime(2026, 12, 14),
          ),
        );
        final lists = await controller.packingService.getListsForTrip(trip.id!);
        for (final category in PackingCategory.values) {
          await controller.addPackingItem(
            PackingItem(
              listId: lists.first.id!,
              tripId: trip.id!,
              name: 'Item ${category.label}',
              category: category,
              isPacked: true,
            ),
          );
        }
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: StatsScreen(controller: controller),
        ),
      );

      expect(find.text('Reykjavik'), findsOneWidget);
      expect(find.text('1 trip'), findsWidgets);
      expect(find.text('100%'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pump();
      for (final category in PackingCategory.values) {
        expect(find.text(category.label), findsOneWidget);
      }
    });

    testWidgets('updates live when items are toggled and resets to empty when trip deleted', (
      tester,
    ) async {
      late Trip trip;
      late PackingItem item;
      await tester.runAsync(() async {
        await controller.initialize();
        trip = await controller.createTrip(
          Trip(
            name: 'Prague',
            destination: 'Czechia',
            startDate: DateTime(2026, 12, 10),
          ),
        );
        final lists = await controller.packingService.getListsForTrip(trip.id!);
        item = await controller.addPackingItem(
          PackingItem(
            listId: lists.first.id!,
            tripId: trip.id!,
            name: 'Camera',
            category: PackingCategory.tech,
            isPacked: false,
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: StatsScreen(controller: controller),
        ),
      );

      expect(find.text('0%'), findsOneWidget);
      expect(find.text('of 1 total'), findsOneWidget);

      await tester.runAsync(() => controller.toggleItemPacked(item));
      await tester.pump();
      expect(find.text('100%'), findsOneWidget);

      await tester.runAsync(() => controller.deleteTrip(trip.id!));
      await tester.pump();
      expect(find.text('No stats yet'), findsOneWidget);
    });

    testWidgets('shows ongoing and upcoming breakdown subtitles', (tester) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Now Trip',
            destination: 'Austin',
            startDate: DateTime(2026, 12, 4),
            endDate: DateTime(2026, 12, 6),
          ),
        );
        await controller.createTrip(
          Trip(
            name: 'Future Trip',
            destination: 'Denver',
            startDate: DateTime(2026, 12, 18),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: StatsScreen(controller: controller),
        ),
      );

      expect(find.text('1 ongoing'), findsOneWidget);
      expect(find.text('1 upcoming'), findsOneWidget);
    });

    testWidgets('renders dark theme and multiple monthly trip rows in order', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Jan 27',
            destination: 'Tokyo',
            startDate: DateTime(2027, 1, 10),
          ),
        );
        await controller.createTrip(
          Trip(
            name: 'Dec 26 A',
            destination: 'Tokyo',
            startDate: DateTime(2026, 12, 12),
          ),
        );
        await controller.createTrip(
          Trip(
            name: 'Dec 26 B',
            destination: 'Paris',
            startDate: DateTime(2026, 12, 20),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme(),
          home: StatsScreen(controller: controller),
        ),
      );

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pump();

      expect(find.text('December 2026'), findsOneWidget);
      expect(find.text('January 2027'), findsOneWidget);
      final decY = tester.getTopLeft(find.text('December 2026')).dy;
      final janY = tester.getTopLeft(find.text('January 2027')).dy;
      expect(decY, lessThan(janY));
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows zero packed items subtitle when items exist but none packed', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        final trip = await controller.createTrip(
          Trip(
            name: 'Rome',
            destination: 'Italy',
            startDate: DateTime(2026, 12, 19),
          ),
        );
        final lists = await controller.packingService.getListsForTrip(trip.id!);
        await controller.addPackingItem(
          PackingItem(
            listId: lists.first.id!,
            tripId: trip.id!,
            name: 'Sunglasses',
            isPacked: false,
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: StatsScreen(controller: controller),
        ),
      );

      expect(find.text('0%'), findsOneWidget);
      expect(find.text('of 1 total'), findsOneWidget);
    });
  });
}
