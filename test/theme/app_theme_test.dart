import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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
  });
}
