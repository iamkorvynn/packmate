import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../services/app_controller.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/section_header.dart';

/// Settings screen for reminder preferences and clearing all local data.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Clear all data?',
      message:
          'This permanently deletes all trips, packing lists, items, and cancels all scheduled reminders.',
      confirmLabel: 'Clear Everything',
      destructive: true,
    );
    if (!confirmed) return;

    await controller.clearAllData();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All local PackMate data cleared.')),
      );
    }
  }

  String _formatLeadDays(int days) {
    if (days == 1) return '1 day before';
    if (days == 7) return '1 week before';
    if (days == 14) return '2 weeks before';
    return '$days days before';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final settings = controller.settings;
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;

        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SectionHeader(title: 'Trip Reminders'),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      key: const Key('reminders_enabled_switch'),
                      title: const Text('Enable trip reminders'),
                      subtitle: const Text(
                        'Schedule local notifications ahead of upcoming trips',
                      ),
                      value: settings.remindersEnabled,
                      onChanged: (value) {
                        controller.updateSettings(
                          settings.copyWith(remindersEnabled: value),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      enabled: settings.remindersEnabled,
                      title: const Text('Reminder lead time'),
                      subtitle: Text(
                        _formatLeadDays(settings.reminderLeadDays),
                      ),
                      trailing: DropdownButton<int>(
                        key: const Key('lead_days_dropdown'),
                        value: settings.reminderLeadDays,
                        underline: const SizedBox.shrink(),
                        onChanged: settings.remindersEnabled
                            ? (value) {
                                if (value != null) {
                                  controller.updateSettings(
                                    settings.copyWith(reminderLeadDays: value),
                                  );
                                }
                              }
                            : null,
                        items: [
                          for (final days in AppSettings.supportedLeadDays)
                            DropdownMenuItem(
                              value: days,
                              child: Text(_formatLeadDays(days)),
                            ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      key: const Key('evening_reminder_switch'),
                      title: const Text('Evening-before packing deadline'),
                      subtitle: const Text(
                        'Remind at 7:00 PM the evening before departure',
                      ),
                      value: settings.eveningBeforeReminderEnabled,
                      onChanged: settings.remindersEnabled
                          ? (value) {
                              controller.updateSettings(
                                settings.copyWith(
                                  eveningBeforeReminderEnabled: value,
                                ),
                              );
                            }
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const SectionHeader(title: 'Data & Storage'),
              const SizedBox(height: 10),
              Card(
                child: ListTile(
                  key: const Key('clear_all_data_tile'),
                  leading: CircleAvatar(
                    backgroundColor: scheme.errorContainer,
                    foregroundColor: scheme.onErrorContainer,
                    child: const Icon(Icons.delete_forever_outlined),
                  ),
                  title: Text(
                    'Clear all data',
                    style: textTheme.titleSmall?.copyWith(
                      color: scheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: const Text(
                    'Delete all trips, packing lists, and cancel reminders',
                  ),
                  onTap: () => _confirmClearAll(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
