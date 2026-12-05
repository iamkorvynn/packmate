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
      expect(find.text('Lisbon'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pump();
      expect(find.text('Items packed by category'), findsOneWidget);
      expect(find.text('Monthly trip counts'), findsOneWidget);
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('December 2026'), findsOneWidget);
    });
  });
}
