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
}
