/// Priority level for a packing checklist item.
enum ItemPriority {
  essential('essential', 'Essential'),
  niceToHave('nice_to_have', 'Nice to have');

  const ItemPriority(this.dbKey, this.label);

  /// Stable string key stored in SQLite.
  final String dbKey;

  /// User-facing priority label.
  final String label;

  /// Parses a stored SQLite [dbKey], defaulting to [ItemPriority.essential].
  static ItemPriority fromDbKey(String? raw) {
    for (final priority in ItemPriority.values) {
      if (priority.dbKey == raw) return priority;
    }
    return ItemPriority.essential;
  }
}
