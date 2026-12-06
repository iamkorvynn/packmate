import 'package:material_ui/material_ui.dart';

import '../models/packing_category.dart';
import '../theme/app_theme.dart';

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

/// Small semantic color dot used on category headers and pickers.
class PackingCategoryDot extends StatelessWidget {
  const PackingCategoryDot({
    super.key,
    required this.category,
    this.size = 10,
  });

  final PackingCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTheme.categoryColor(category),
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Compact rounded badge icon for a [PackingCategory] tinted with its color.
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
    final color = AppTheme.categoryColor(category);
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        packingCategoryIcon(category),
        size: size,
        color: color,
      ),
    );
  }
}
