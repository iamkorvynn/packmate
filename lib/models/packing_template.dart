import 'item_priority.dart';
import 'packing_category.dart';
import 'packing_item.dart';

/// A single blueprint item inside a built-in [PackingTemplate].
class TemplateItem {
  const TemplateItem({
    required this.name,
    required this.category,
    this.quantity = 1,
    this.priority = ItemPriority.essential,
  });

  final String name;
  final PackingCategory category;
  final int quantity;
  final ItemPriority priority;

  /// Converts this blueprint into a concrete [PackingItem] for a trip list.
  PackingItem toPackingItem({
    required int listId,
    required int tripId,
    DateTime? timestamp,
  }) {
    final ts = timestamp ?? DateTime.now();
    return PackingItem(
      listId: listId,
      tripId: tripId,
      name: name,
      category: category,
      quantity: quantity,
      priority: priority,
      isPacked: false,
      createdAt: ts,
      updatedAt: ts,
    );
  }
}

/// Built-in starter template that users can optionally copy into a trip list.
class PackingTemplate {
  const PackingTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.items,
  });

  final String id;
  final String name;
  final String description;
  final List<TemplateItem> items;

  /// Distinct categories represented in this template.
  Set<PackingCategory> get categories =>
      items.map((item) => item.category).toSet();
}
