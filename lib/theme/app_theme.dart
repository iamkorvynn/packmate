import 'package:material_ui/material_ui.dart';

import '../models/packing_category.dart';

/// Travel-inspired color tokens and Material 3 themes for PackMate.
///
/// Pairs deep teal surfaces and warm cream canvas with sunset-amber accents
/// and semantic category colors, following the Stitch Material 3 Travel design.
class AppTheme {
  const AppTheme._();

  // Primary deep teal palette
  static const Color deepTeal = Color(0xFF0D4F4E);
  static const Color tealPrimary = Color(0xFF0F6B68);
  static const Color tealContainer = Color(0xFFCDEEEB);
  static const Color onTealContainer = Color(0xFF062E2D);

  // Warm sunset amber accent palette
  static const Color sunsetAmber = Color(0xFFE08E26);
  static const Color amberContainer = Color(0xFFFFE5C2);
  static const Color onAmberContainer = Color(0xFF3E2200);

  // Semantic travel status colors
  static const Color statusUpcoming = Color(0xFF0F6B68);
  static const Color statusOngoing = Color(0xFFD97706);
  static const Color statusPast = Color(0xFF5D6B6A);
  static const Color unpackedWarning = Color(0xFFB45309);
  static const Color packedSuccess = Color(0xFF15803D);

  // Semantic category dot colors
  static const Color categoryClothes = Color(0xFF0F6B68);
  static const Color categoryToiletries = Color(0xFF3B82F6);
  static const Color categoryTech = Color(0xFF8B5CF6);
  static const Color categoryDocuments = Color(0xFFE08E26);
  static const Color categoryMedicines = Color(0xFFEF4444);
  static const Color categoryFood = Color(0xFF10B981);
  static const Color categoryOther = Color(0xFF64748B);

  // Warm cream light & deep teal-slate dark surface tokens
  static const Color lightBackground = Color(0xFFFAF7F0);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceLow = Color(0xFFF3EFE6);
  static const Color lightSurfaceVariant = Color(0xFFE5E0D5);

  static const Color darkBackground = Color(0xFF091718);
  static const Color darkSurface = Color(0xFF102425);
  static const Color darkSurfaceVariant = Color(0xFF183436);

  /// Returns the semantic color dot associated with [category].
  static Color categoryColor(PackingCategory category) {
    switch (category) {
      case PackingCategory.clothes:
        return categoryClothes;
      case PackingCategory.toiletries:
        return categoryToiletries;
      case PackingCategory.tech:
        return categoryTech;
      case PackingCategory.documents:
        return categoryDocuments;
      case PackingCategory.medicines:
        return categoryMedicines;
      case PackingCategory.foodAndSnacks:
        return categoryFood;
      case PackingCategory.other:
        return categoryOther;
    }
  }

  /// Builds the Material 3 light theme with deep teal primary and amber accent.
  static ThemeData lightTheme() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: deepTeal,
      brightness: Brightness.light,
      primary: deepTeal,
      onPrimary: Colors.white,
      primaryContainer: tealContainer,
      onPrimaryContainer: onTealContainer,
      secondary: sunsetAmber,
      onSecondary: Colors.white,
      secondaryContainer: amberContainer,
      onSecondaryContainer: onAmberContainer,
      surface: lightSurface,
      surfaceContainerLowest: lightSurface,
      surfaceContainerLow: lightSurfaceLow,
      surfaceContainerHighest: lightSurfaceVariant,
      outlineVariant: const Color(0xFFCFCAC0),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: lightBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: deepTeal,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: lightSurfaceVariant),
        ),
        margin: EdgeInsets.zero,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: sunsetAmber,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: lightSurface,
        elevation: 0,
        height: 72,
        indicatorColor: tealContainer,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? deepTeal : const Color(0xFF4B5B5A),
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? deepTeal : const Color(0xFF4B5B5A),
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: deepTeal,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: deepTeal,
          side: const BorderSide(color: Color(0xFFC8C2B6)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD5CFC4)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD5CFC4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: deepTeal, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        selectedColor: tealContainer,
        side: const BorderSide(color: lightSurfaceVariant),
      ),
      dividerTheme: const DividerThemeData(
        color: lightSurfaceVariant,
        thickness: 1,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: lightSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  /// Builds the Material 3 dark theme using deep teal surfaces and warm amber accent.
  static ThemeData darkTheme() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: deepTeal,
      brightness: Brightness.dark,
      primary: const Color(0xFF4DB6AC),
      onPrimary: const Color(0xFF032322),
      primaryContainer: deepTeal,
      onPrimaryContainer: tealContainer,
      secondary: sunsetAmber,
      onSecondary: const Color(0xFF281600),
      secondaryContainer: const Color(0xFF5A3700),
      onSecondaryContainer: amberContainer,
      surface: darkSurface,
      surfaceContainerLowest: darkBackground,
      surfaceContainerLow: darkSurface,
      surfaceContainerHighest: darkSurfaceVariant,
      outlineVariant: const Color(0xFF244547),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkSurface,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: darkSurfaceVariant),
        ),
        margin: EdgeInsets.zero,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: sunsetAmber,
        foregroundColor: const Color(0xFF281600),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: darkSurface,
        elevation: 0,
        height: 72,
        indicatorColor: deepTeal,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? tealContainer : const Color(0xFF9DB5B4),
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? tealContainer : const Color(0xFF9DB5B4),
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF4DB6AC),
          foregroundColor: const Color(0xFF032322),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tealContainer,
          side: const BorderSide(color: Color(0xFF284C4E)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF284C4E)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF284C4E)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF4DB6AC), width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        selectedColor: deepTeal,
        side: const BorderSide(color: darkSurfaceVariant),
      ),
      dividerTheme: const DividerThemeData(
        color: darkSurfaceVariant,
        thickness: 1,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
