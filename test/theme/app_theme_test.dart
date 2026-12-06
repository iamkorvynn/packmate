import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:packmate/models/packing_category.dart';
import 'package:packmate/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('lightTheme uses Material 3 with deep teal and sunset amber', () {
      final theme = AppTheme.lightTheme();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, AppTheme.deepTeal);
      expect(theme.colorScheme.secondary, AppTheme.sunsetAmber);
      expect(theme.scaffoldBackgroundColor, AppTheme.lightBackground);
    });

    test('darkTheme uses Material 3 with deep teal surfaces and amber accent', () {
      final theme = AppTheme.darkTheme();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.secondary, AppTheme.sunsetAmber);
      expect(theme.scaffoldBackgroundColor, AppTheme.darkBackground);
      expect(theme.colorScheme.surface, AppTheme.darkSurface);
    });

    test('theme exposes distinct semantic travel colors', () {
      expect(AppTheme.statusUpcoming, isNot(equals(AppTheme.statusOngoing)));
      expect(AppTheme.statusOngoing, isNot(equals(AppTheme.statusPast)));
      expect(AppTheme.packedSuccess, isNot(equals(AppTheme.unpackedWarning)));
    });

    test('lightTheme configures appBar, card, FAB, and input decorations', () {
      final theme = AppTheme.lightTheme();
      expect(theme.appBarTheme.backgroundColor, AppTheme.deepTeal);
      expect(theme.appBarTheme.foregroundColor, Colors.white);
      expect(theme.cardTheme.color, AppTheme.lightSurface);
      expect(theme.floatingActionButtonTheme.backgroundColor, AppTheme.sunsetAmber);
      expect(theme.inputDecorationTheme.filled, isTrue);
      expect(theme.inputDecorationTheme.fillColor, AppTheme.lightSurface);
    });

    test('lightTheme navigationBarTheme styles selected vs unselected labels', () {
      final theme = AppTheme.lightTheme();
      final selectedStyle = theme.navigationBarTheme.labelTextStyle?.resolve({
        WidgetState.selected,
      });
      final unselectedStyle = theme.navigationBarTheme.labelTextStyle?.resolve({});
      expect(selectedStyle?.fontWeight, FontWeight.w600);
      expect(selectedStyle?.color, AppTheme.deepTeal);
      expect(unselectedStyle?.fontWeight, FontWeight.w500);
    });

    test('darkTheme configures appBar, card, FAB, navigationBar, and inputs', () {
      final theme = AppTheme.darkTheme();
      expect(theme.appBarTheme.backgroundColor, AppTheme.darkSurface);
      expect(theme.cardTheme.color, AppTheme.darkSurface);
      expect(theme.floatingActionButtonTheme.backgroundColor, AppTheme.sunsetAmber);
      expect(theme.navigationBarTheme.backgroundColor, AppTheme.darkSurface);
      expect(theme.navigationBarTheme.indicatorColor, AppTheme.deepTeal);
      expect(theme.inputDecorationTheme.fillColor, AppTheme.darkSurfaceVariant);
    });

    test('lightTheme and darkTheme define rounded card and input borders', () {
      for (final theme in [AppTheme.lightTheme(), AppTheme.darkTheme()]) {
        expect(theme.cardTheme.shape, isA<RoundedRectangleBorder>());
        expect(theme.inputDecorationTheme.border, isA<OutlineInputBorder>());
        expect(
          theme.inputDecorationTheme.focusedBorder,
          isA<OutlineInputBorder>(),
        );
      }
    });

    test('lightTheme and darkTheme configure chipTheme and zero-elevation cards', () {
      final light = AppTheme.lightTheme();
      final dark = AppTheme.darkTheme();
      expect(light.cardTheme.elevation, 0);
      expect(dark.cardTheme.elevation, 0);
      expect(light.cardTheme.margin, EdgeInsets.zero);
      expect(dark.cardTheme.margin, EdgeInsets.zero);
      expect(light.appBarTheme.centerTitle, isFalse);
      expect(dark.appBarTheme.centerTitle, isFalse);
      expect(light.chipTheme.shape, isA<RoundedRectangleBorder>());
      expect(dark.chipTheme.shape, isA<RoundedRectangleBorder>());
    });

    test('color constants expose expected travel palette values', () {
      expect(AppTheme.deepTeal, isNot(equals(AppTheme.sunsetAmber)));
      expect(AppTheme.lightBackground, const Color(0xFFFAF7F0));
      expect(AppTheme.lightBackground, isNot(equals(AppTheme.darkBackground)));
      expect(AppTheme.lightSurface, isNot(equals(AppTheme.darkSurface)));
    });

    test('categoryColor returns distinct semantic dot colors', () {
      expect(AppTheme.categoryColor(PackingCategory.clothes), AppTheme.categoryClothes);
      expect(AppTheme.categoryColor(PackingCategory.toiletries), AppTheme.categoryToiletries);
      expect(AppTheme.categoryColor(PackingCategory.tech), AppTheme.categoryTech);
      expect(AppTheme.categoryColor(PackingCategory.documents), AppTheme.categoryDocuments);
      expect(AppTheme.categoryColor(PackingCategory.medicines), AppTheme.categoryMedicines);
      expect(AppTheme.categoryColor(PackingCategory.foodAndSnacks), AppTheme.categoryFood);
      expect(AppTheme.categoryColor(PackingCategory.other), AppTheme.categoryOther);
    });
  });
}
