/// User preferences persisted in the local SQLite `settings` table.
class AppSettings {
  const AppSettings({
    this.remindersEnabled = true,
    this.reminderLeadDays = 3,
    this.eveningBeforeReminderEnabled = true,
    this.reminderHour = 9,
    this.eveningReminderHour = 19,
  });

  /// Available lead-time options (in days before departure).
  static const List<int> supportedLeadDays = [1, 2, 3, 5, 7, 14];

  static const String keyRemindersEnabled = 'reminders_enabled';
  static const String keyReminderLeadDays = 'reminder_lead_days';
  static const String keyEveningBeforeEnabled = 'evening_before_enabled';
  static const String keyReminderHour = 'reminder_hour';
  static const String keyEveningReminderHour = 'evening_reminder_hour';

  /// Master switch for trip reminders.
  final bool remindersEnabled;

  /// Days before trip start date to schedule the primary reminder.
  final int reminderLeadDays;

  /// Whether to schedule a packing-deadline reminder the evening before.
  final bool eveningBeforeReminderEnabled;

  /// Local hour (0-23) for the lead-time reminder.
  final int reminderHour;

  /// Local hour (0-23) for the evening-before reminder.
  final int eveningReminderHour;

  /// Creates a modified copy of these settings.
  AppSettings copyWith({
    bool? remindersEnabled,
    int? reminderLeadDays,
    bool? eveningBeforeReminderEnabled,
    int? reminderHour,
    int? eveningReminderHour,
  }) {
    return AppSettings(
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderLeadDays: reminderLeadDays ?? this.reminderLeadDays,
      eveningBeforeReminderEnabled:
          eveningBeforeReminderEnabled ?? this.eveningBeforeReminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      eveningReminderHour: eveningReminderHour ?? this.eveningReminderHour,
    );
  }

  /// Converts settings into key-value pairs for SQLite persistence.
  Map<String, String> toSettingsMap() {
    return {
      keyRemindersEnabled: remindersEnabled ? '1' : '0',
      keyReminderLeadDays: '$reminderLeadDays',
      keyEveningBeforeEnabled: eveningBeforeReminderEnabled ? '1' : '0',
      keyReminderHour: '$reminderHour',
      keyEveningReminderHour: '$eveningReminderHour',
    };
  }

  /// Hydrates [AppSettings] from SQLite key-value rows with safe fallbacks.
  factory AppSettings.fromSettingsMap(Map<String, String> map) {
    final enabledRaw = map[keyRemindersEnabled];
    final leadRaw = int.tryParse(map[keyReminderLeadDays] ?? '');
    final eveningRaw = map[keyEveningBeforeEnabled];
    final hourRaw = int.tryParse(map[keyReminderHour] ?? '');
    final eveningHourRaw = int.tryParse(map[keyEveningReminderHour] ?? '');

    return AppSettings(
      remindersEnabled: _parseBool(enabledRaw, defaultValue: true),
      reminderLeadDays: (leadRaw != null && leadRaw >= 1) ? leadRaw : 3,
      eveningBeforeReminderEnabled: _parseBool(
        eveningRaw,
        defaultValue: true,
      ),
      reminderHour: (hourRaw != null && hourRaw >= 0 && hourRaw <= 23)
          ? hourRaw
          : 9,
      eveningReminderHour:
          (eveningHourRaw != null &&
              eveningHourRaw >= 0 &&
              eveningHourRaw <= 23)
          ? eveningHourRaw
          : 19,
    );
  }

  static bool _parseBool(String? raw, {required bool defaultValue}) {
    if (raw == null) return defaultValue;
    final normalized = raw.trim().toLowerCase();
    if (normalized == '1' || normalized == 'true') return true;
    if (normalized == '0' || normalized == 'false') return false;
    return defaultValue;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
        other.remindersEnabled == remindersEnabled &&
        other.reminderLeadDays == reminderLeadDays &&
        other.eveningBeforeReminderEnabled == eveningBeforeReminderEnabled &&
        other.reminderHour == reminderHour &&
        other.eveningReminderHour == eveningReminderHour;
  }

  @override
  int get hashCode => Object.hash(
    remindersEnabled,
    reminderLeadDays,
    eveningBeforeReminderEnabled,
    reminderHour,
    eveningReminderHour,
  );
}
