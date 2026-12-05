/// Supported packing item categories in PackMate.
enum PackingCategory {
  clothes('clothes', 'Clothes'),
  toiletries('toiletries', 'Toiletries'),
  tech('tech', 'Tech'),
  documents('documents', 'Documents'),
  medicines('medicines', 'Medicines'),
  foodAndSnacks('food_and_snacks', 'Food & Snacks'),
  other('other', 'Other');

  const PackingCategory(this.dbKey, this.label);

  /// Stable string key stored in SQLite.
  final String dbKey;

  /// User-facing category name.
  final String label;

  /// Parses a stored SQLite [dbKey], defaulting to [PackingCategory.other].
  static PackingCategory fromDbKey(String? raw) {
    for (final category in PackingCategory.values) {
      if (category.dbKey == raw) return category;
    }
    return PackingCategory.other;
  }
}
