import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/models/packing_item.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/screens/upcoming_screen.dart';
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

  group('UpcomingScreen', () {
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

    testWidgets('toggles 7-day and 30-day windows and highlights incomplete trips', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        final readyTrip = await controller.createTrip(
          Trip(
            name: 'Weekend Ski',
            destination: 'Tahoe',
            startDate: DateTime(2026, 12, 8),
          ),
        );
        final lists = await controller.packingService.getListsForTrip(
          readyTrip.id!,
        );
        await controller.addPackingItem(
          PackingItem(
            listId: lists.first.id!,
            tripId: readyTrip.id!,
            name: 'Goggles',
            isPacked: true,
          ),
        );

        await controller.createTrip(
          Trip(
            name: 'Holiday Beach',
            destination: 'Cancun',
            startDate: DateTime(2026, 12, 24),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: UpcomingScreen(controller: controller),
        ),
      );

      expect(find.text('Weekend Ski'), findsOneWidget);
      expect(find.text('Holiday Beach'), findsNothing);
      expect(find.textContaining('packed and ready!'), findsOneWidget);

      await tester.tap(find.text('Next 30 days'));
      await tester.pump();

      expect(find.text('Weekend Ski'), findsOneWidget);
      expect(find.text('Holiday Beach'), findsOneWidget);
      expect(find.text('Needs packing'), findsOneWidget);
      expect(find.textContaining('1 of 2 upcoming trips need packing'), findsOneWidget);
    });
  });
}
