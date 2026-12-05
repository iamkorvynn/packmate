/// Immutable summary of live packing progress for a list or trip.
class PackingProgress {
  const PackingProgress({required this.packedCount, required this.totalCount});

  /// Empty progress with zero items.
  static const PackingProgress empty = PackingProgress(
    packedCount: 0,
    totalCount: 0,
  );

  /// Number of packed items.
  final int packedCount;

  /// Total number of items.
  final int totalCount;

  /// Completion fraction in `[0.0, 1.0]`.
  double get fraction {
    if (totalCount <= 0) return 0.0;
    return (packedCount / totalCount).clamp(0.0, 1.0);
  }

  /// Rounded percentage in `0..100`.
  int get percent => (fraction * 100).round();

  /// True when there are no items at all.
  bool get isEmpty => totalCount == 0;

  /// True when at least one item exists and every item is packed.
  bool get isComplete => totalCount > 0 && packedCount >= totalCount;

  /// True when the trip/list still has items to add or pack.
  bool get needsPacking => !isComplete;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PackingProgress &&
        other.packedCount == packedCount &&
        other.totalCount == totalCount;
  }

  @override
  int get hashCode => Object.hash(packedCount, totalCount);
}
