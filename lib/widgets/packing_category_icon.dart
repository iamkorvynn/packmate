import 'package:material_ui/material_ui.dart';

import '../models/packing_category.dart';

/// Returns the Material icon associated with a [PackingCategory].
IconData packingCategoryIcon(PackingCategory category) {
  switch (category) {
    case PackingCategory.clothes:
      return Icons.checkroom;
    case PackingCategory.toiletries:
      return Icons.soap;
    case PackingCategory.tech:
      return Icons.devices;
    case PackingCategory.documents:
      return Icons.badge;
    case PackingCategory.medicines:
      return Icons.medical_services;
    case PackingCategory.foodAndSnacks:
      return Icons.fastfood;
    case PackingCategory.other:
      return Icons.inventory_2;
  }
}

/// Compact circular badge icon for a [PackingCategory].
class PackingCategoryIcon extends StatelessWidget {
  const PackingCategoryIcon({
    super.key,
    required this.category,
    this.size = 18,
  });

  final PackingCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        packingCategoryIcon(category),
        size: size,
        color: scheme.onPrimaryContainer,
      ),
    );
  }
}
