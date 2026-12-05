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

    test('PackedFilter.asBool maps all, unpacked, and packed accurately', () {
      expect(PackedFilter.all.asBool, isNull);
      expect(PackedFilter.unpacked.asBool, isFalse);
      expect(PackedFilter.packed.asBool, isTrue);
    });

    testWidgets('renders all 7 categories and resets via All categories chip', (
      tester,
    ) async {
      PackingCategory? category = PackingCategory.clothes;
      PackedFilter packedFilter = PackedFilter.packed;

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

      for (final c in PackingCategory.values) {
        expect(find.text(c.label), findsOneWidget);
      }

      await tester.tap(find.text('All categories'));
      await tester.pump();
      expect(category, isNull);

      await tester.tap(find.text('All'));
      await tester.pump();
      expect(packedFilter, PackedFilter.all);
    });

    testWidgets('selects Packed filter segment and invokes callback', (
      tester,
    ) async {
      PackedFilter packedFilter = PackedFilter.all;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => CategoryFilterBar(
                selectedCategory: null,
                onCategoryChanged: (_) {},
                packedFilter: packedFilter,
                onPackedFilterChanged: (val) =>
                    setState(() => packedFilter = val),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Packed'));
      await tester.pump();
      expect(packedFilter, PackedFilter.packed);
      expect(packedFilter.asBool, isTrue);
    });

    testWidgets('renders selected category chip cleanly in dark theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme(),
          home: Scaffold(
            body: CategoryFilterBar(
              selectedCategory: PackingCategory.documents,
              onCategoryChanged: (_) {},
              packedFilter: PackedFilter.unpacked,
              onPackedFilterChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Documents'), findsOneWidget);
      expect(find.text('Unpacked'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
