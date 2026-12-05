/// Kind of scheduled reminder for a trip.
enum ReminderKind {
  leadTime('Lead-time reminder'),
  eveningBefore('Packing deadline');

  const ReminderKind(this.label);

  final String label;
}

/// Describes a scheduled local notification for a trip.
class TripReminderInfo {
  const TripReminderInfo({
    required this.notificationId,
    required this.tripId,
    required this.kind,
    required this.scheduledAt,
    required this.title,
    required this.body,
  });

  final int notificationId;
  final int tripId;
  final ReminderKind kind;
  final DateTime scheduledAt;
  final String title;
  final String body;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TripReminderInfo &&
        other.notificationId == notificationId &&
        other.tripId == tripId &&
        other.kind == kind &&
        other.scheduledAt == scheduledAt &&
        other.title == title &&
        other.body == body;
  }

  @override
  int get hashCode =>
      Object.hash(notificationId, tripId, kind, scheduledAt, title, body);
}
