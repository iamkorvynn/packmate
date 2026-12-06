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

        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
              const SectionHeader(title: 'Trip Reminders'),
              const SizedBox(height: 6),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      key: const Key('reminders_enabled_switch'),
                      visualDensity: VisualDensity.compact,
                      secondary: _SettingsIconBadge(
                        icon: Icons.notifications_active_outlined,
                        backgroundColor: scheme.primaryContainer,
                        foregroundColor: scheme.onPrimaryContainer,
                      ),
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
                      visualDensity: VisualDensity.compact,
                      leading: _SettingsIconBadge(
                        icon: Icons.schedule,
                        backgroundColor: scheme.secondaryContainer,
                        foregroundColor: scheme.onSecondaryContainer,
                      ),
                      title: const Text('Reminder lead time'),
                      subtitle: Text(
                        _formatLeadDays(settings.reminderLeadDays),
                        style: TextStyle(
                          color: settings.remindersEnabled
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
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
                      visualDensity: VisualDensity.compact,
                      secondary: _SettingsIconBadge(
                        icon: Icons.bedtime_outlined,
                        backgroundColor: scheme.primaryContainer,
                        foregroundColor: scheme.onPrimaryContainer,
                      ),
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
              const SizedBox(height: 14),
              const SectionHeader(title: 'Appearance'),
              const SizedBox(height: 6),
              Card(
                child: ListTile(
                  visualDensity: VisualDensity.compact,
                  leading: _SettingsIconBadge(
                    icon: isDark
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    backgroundColor: scheme.primaryContainer,
                    foregroundColor: scheme.onPrimaryContainer,
                  ),
                  title: const Text('Theme'),
                  subtitle: Text(
                    isDark
                        ? 'System dark mode active'
                        : 'System light mode active',
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'System',
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const SectionHeader(title: 'Data & Storage'),
              const SizedBox(height: 6),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: scheme.error.withValues(alpha: 0.3),
                  ),
                ),
                child: ListTile(
                  key: const Key('clear_all_data_tile'),
                  visualDensity: VisualDensity.compact,
                  leading: _SettingsIconBadge(
                    icon: Icons.delete_forever_outlined,
                    backgroundColor: scheme.errorContainer,
                    foregroundColor: scheme.onErrorContainer,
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
                  trailing: Icon(
                    Icons.chevron_right,
                    color: scheme.error,
                  ),
                  onTap: () => _confirmClearAll(context),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'PackMate v1.1.0',
                  style: textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SettingsIconBadge extends StatelessWidget {
  const _SettingsIconBadge({
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: foregroundColor, size: 20),
    );
  }
}
