import 'package:material_ui/material_ui.dart';

import '../models/packing_category.dart';
import 'packing_category_icon.dart';

/// Filter mode for packed status inside a packing list.
enum PackedFilter {
  all('All'),
  unpacked('Unpacked'),
  packed('Packed');

  const PackedFilter(this.label);

  final String label;

  bool? get asBool {
    switch (this) {
      case PackedFilter.all:
        return null;
      case PackedFilter.unpacked:
        return false;
      case PackedFilter.packed:
        return true;
    }
  }
}

/// Horizontal category and packed-status filter chip strip for packing lists.
class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    super.key,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.packedFilter,
    required this.onPackedFilterChanged,
  });

  final PackingCategory? selectedCategory;
  final ValueChanged<PackingCategory?> onCategoryChanged;
  final PackedFilter packedFilter;
  final ValueChanged<PackedFilter> onPackedFilterChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final filter in PackedFilter.values) ...[
                ChoiceChip(
                  label: Text(filter.label),
                  selected: packedFilter == filter,
                  onSelected: (_) => onPackedFilterChanged(filter),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                label: const Text('All categories'),
                selected: selectedCategory == null,
                onSelected: (_) => onCategoryChanged(null),
              ),
              const SizedBox(width: 8),
              for (final category in PackingCategory.values) ...[
                FilterChip(
                  avatar: PackingCategoryDot(category: category, size: 8),
                  label: Text(category.label),
                  selected: selectedCategory == category,
                  onSelected: (selected) {
                    onCategoryChanged(selected ? category : null);
                  },
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
