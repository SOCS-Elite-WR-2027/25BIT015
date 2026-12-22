import 'package:material_ui/material_ui.dart';

/// Festivo colour palette — Tamil cultural identity.
///
/// Primary maroon `#701C32`, antique gold `#D6A64F`, warm ivory `#FFF9F0`.
class AppColors {
  const AppColors._();

  // Brand
  static const Color primary = Color(0xFF701C32);
  static const Color primaryLight = Color(0xFF9A3B55);
  static const Color secondary = Color(0xFFD6A64F);
  static const Color secondaryLight = Color(0xFFE8C987);

  // Light theme
  static const Color background = Color(0xFFFFF9F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF242424);
  static const Color textSecondary = Color(0xFF777777);
  static const Color border = Color(0xFFEADFCC);

  // Accents
  static const Color success = Color(0xFF4A7A5A);
  static const Color error = Color(0xFFB3261E);
  static const Color gold = secondary;

  // Dark theme
  static const Color darkBackground = Color(0xFF1A1412);
  static const Color darkSurface = Color(0xFF2A211F);
  static const Color darkSurfaceHigh = Color(0xFF362B28);
  static const Color darkTextPrimary = Color(0xFFF6F0E8);
  static const Color darkTextSecondary = Color(0xFFC9BEB6);
  static const Color darkBorder = Color(0xFF3D3130);
  static const Color darkPrimary = Color(0xFF8A2A45);
  static const Color darkSecondary = Color(0xFFE3BC6A);
}
