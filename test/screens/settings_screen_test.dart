import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/database/database_helper.dart';
import 'package:packmate/models/app_settings.dart';
import 'package:packmate/models/trip.dart';
import 'package:packmate/screens/settings_screen.dart';
import 'package:packmate/services/app_controller.dart';
import 'package:packmate/services/notification_scheduler.dart';
import 'package:packmate/theme/app_theme.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeScheduler implements NotificationScheduler {
  int cancelAllCalls = 0;

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
  }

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

Future<void> _settleUntil(
  WidgetTester tester,
  bool Function() condition,
) async {
  for (var i = 0; i < 40; i++) {
    if (condition()) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
}

void main() {
  sqfliteFfiInit();

  group('SettingsScreen', () {
    late DatabaseHelper dbHelper;
    late _FakeScheduler scheduler;
    late AppController controller;

    setUp(() {
      dbHelper = DatabaseHelper(
        databaseFactoryOverride: databaseFactoryFfi,
        pathOverride: inMemoryDatabasePath,
      );
      scheduler = _FakeScheduler();
      controller = AppController.create(
        dbHelper: dbHelper,
        scheduler: scheduler,
        clock: () => DateTime(2026, 12, 5, 9, 0),
      );
    });

    tearDown(() async {
      await dbHelper.close();
    });

    testWidgets('updates reminder toggles and lead days in SQLite', (
      tester,
    ) async {
      await tester.runAsync(() => controller.initialize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: SettingsScreen(controller: controller),
        ),
      );

      await tester.tap(find.byKey(const Key('evening_reminder_switch')));
      await _settleUntil(
        tester,
        () => !controller.settings.eveningBeforeReminderEnabled,
      );
      expect(controller.settings.eveningBeforeReminderEnabled, isFalse);

      await tester.tap(find.byKey(const Key('lead_days_dropdown')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('1 week before').last);
      await _settleUntil(
        tester,
        () => controller.settings.reminderLeadDays == 7,
      );
      expect(controller.settings.reminderLeadDays, 7);

      await tester.tap(find.byKey(const Key('reminders_enabled_switch')));
      await _settleUntil(
        tester,
        () => !controller.settings.remindersEnabled,
      );
      expect(controller.settings.remindersEnabled, isFalse);
    });

    testWidgets('clear all data requires confirmation and wipes trips', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.createTrip(
          Trip(
            name: 'Madrid',
            destination: 'Spain',
            startDate: DateTime(2026, 12, 20),
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: SettingsScreen(controller: controller),
        ),
      );

      await tester.tap(find.byKey(const Key('clear_all_data_tile')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Clear all data?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(controller.trips.length, 1);

      await tester.tap(find.byKey(const Key('clear_all_data_tile')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Clear Everything'));
      await _settleUntil(tester, () => controller.trips.isEmpty);

      expect(controller.trips, isEmpty);
      expect(scheduler.cancelAllCalls, greaterThanOrEqualTo(1));
    });

    testWidgets('disables lead dropdown and evening switch when reminders are off', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.updateSettings(
          const AppSettings(remindersEnabled: false),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: SettingsScreen(controller: controller),
        ),
      );

      final dropdown = tester.widget<DropdownButton<int>>(
        find.byKey(const Key('lead_days_dropdown')),
      );
      expect(dropdown.onChanged, isNull);

      final eveningSwitch = tester.widget<SwitchListTile>(
        find.byKey(const Key('evening_reminder_switch')),
      );
      expect(eveningSwitch.onChanged, isNull);
    });

    testWidgets('displays all supported lead time labels and saves 1 day / 2 weeks', (
      tester,
    ) async {
      await tester.runAsync(() => controller.initialize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: SettingsScreen(controller: controller),
        ),
      );

      await tester.tap(find.byKey(const Key('lead_days_dropdown')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('1 day before'), findsWidgets);
      expect(find.text('2 days before'), findsWidgets);
      expect(find.text('3 days before'), findsWidgets);
      expect(find.text('5 days before'), findsWidgets);
      expect(find.text('1 week before'), findsWidgets);
      expect(find.text('2 weeks before'), findsWidgets);

      await tester.tap(find.text('2 weeks before').last);
      await _settleUntil(
        tester,
        () => controller.settings.reminderLeadDays == 14,
      );
      expect(controller.settings.reminderLeadDays, 14);
    });

    testWidgets('clear all data shows snackbar and restores default settings', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.updateSettings(
          const AppSettings(
            remindersEnabled: false,
            reminderLeadDays: 7,
          ),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: SettingsScreen(controller: controller),
        ),
      );

      await tester.tap(find.byKey(const Key('clear_all_data_tile')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Clear Everything'));
      await _settleUntil(
        tester,
        () => controller.settings == const AppSettings(),
      );
      await tester.pump();

      expect(find.text('All local PackMate data cleared.'), findsOneWidget);
      expect(controller.settings, const AppSettings());
    });

    testWidgets('renders dark theme and updates subtitle after lead-days selection', (
      tester,
    ) async {
      await tester.runAsync(() => controller.initialize());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme(),
          home: SettingsScreen(controller: controller),
        ),
      );

      expect(find.text('3 days before'), findsWidgets);

      await tester.tap(find.byKey(const Key('lead_days_dropdown')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('1 day before').last);
      await _settleUntil(
        tester,
        () => controller.settings.reminderLeadDays == 1,
      );
      await tester.pump();

      expect(find.text('1 day before'), findsWidgets);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('PackMate v1.1.0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('re-enabling reminders restores lead dropdown and evening switch', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await controller.initialize();
        await controller.updateSettings(
          const AppSettings(remindersEnabled: false),
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: SettingsScreen(controller: controller),
        ),
      );

      await tester.tap(find.byKey(const Key('reminders_enabled_switch')));
      await _settleUntil(
        tester,
        () => controller.settings.remindersEnabled,
      );
      await tester.pump();

      final dropdown = tester.widget<DropdownButton<int>>(
        find.byKey(const Key('lead_days_dropdown')),
      );
      expect(dropdown.onChanged, isNotNull);

      final eveningSwitch = tester.widget<SwitchListTile>(
        find.byKey(const Key('evening_reminder_switch')),
      );
      expect(eveningSwitch.onChanged, isNotNull);
    });
  });
}
