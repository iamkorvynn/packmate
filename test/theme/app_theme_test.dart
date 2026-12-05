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
  });
}
