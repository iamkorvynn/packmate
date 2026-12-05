import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/models/packing_category.dart';
import 'package:packmate/theme/app_theme.dart';
import 'package:packmate/widgets/category_filter_bar.dart';

void main() {
  group('CategoryFilterBar', () {
    testWidgets('emits packed filter and category selection changes', (
      tester,
    ) async {
      PackingCategory? category;
      PackedFilter packedFilter = PackedFilter.all;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => CategoryFilterBar(
                selectedCategory: category,
                onCategoryChanged: (val) => setState(() => category = val),
                packedFilter: packedFilter,
                onPackedFilterChanged: (val) =>
                    setState(() => packedFilter = val),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Unpacked'));
      await tester.pump();
      expect(packedFilter, PackedFilter.unpacked);
      expect(packedFilter.asBool, isFalse);

      await tester.tap(find.text('Tech'));
      await tester.pump();
      expect(category, PackingCategory.tech);

      await tester.tap(find.text('Tech'));
      await tester.pump();
      expect(category, isNull);
    });
  });
}
