/// Auto-computed lifecycle status of a trip relative to today.
enum TripStatus {
  upcoming('Upcoming'),
  ongoing('Ongoing'),
  past('Past');

  const TripStatus(this.label);

  /// User-facing display label.
  final String label;
}
