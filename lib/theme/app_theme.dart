import 'package:material_ui/material_ui.dart';

/// Travel-inspired color tokens and Material 3 themes for PackMate.
///
/// Uses deep teal surfaces paired with warm sunset-amber accents.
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

  // Surface tokens
  static const Color lightBackground = Color(0xFFF5F7F5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFE6ECEA);

  static const Color darkBackground = Color(0xFF091718);
  static const Color darkSurface = Color(0xFF102425);
  static const Color darkSurfaceVariant = Color(0xFF183436);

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
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: lightBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: deepTeal,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: lightSurfaceVariant),
        ),
        margin: EdgeInsets.zero,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: sunsetAmber,
        foregroundColor: Colors.white,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: lightSurface,
        indicatorColor: tealContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? deepTeal : const Color(0xFF4B5B5A),
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCBD5D3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCBD5D3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: deepTeal, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkSurface,
        foregroundColor: Colors.white,
        elevation: 0,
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
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: sunsetAmber,
        foregroundColor: Color(0xFF281600),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: darkSurface,
        indicatorColor: deepTeal,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF284C4E)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF284C4E)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF4DB6AC), width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
