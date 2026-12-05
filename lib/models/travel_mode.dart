/// Supported travel modes for a planned trip.
enum TravelMode {
  flight('flight', 'Flight'),
  train('train', 'Train'),
  road('road', 'Road'),
  other('other', 'Other');

  const TravelMode(this.dbKey, this.label);

  /// Stable string key stored in SQLite.
  final String dbKey;

  /// User-facing label.
  final String label;

  /// Parses a stored SQLite [dbKey], defaulting to [TravelMode.other].
  static TravelMode fromDbKey(String? raw) {
    for (final mode in TravelMode.values) {
      if (mode.dbKey == raw) return mode;
    }
    return TravelMode.other;
  }
}
