import 'package:material_ui/material_ui.dart';

/// Semantic blue, green, and white color palette for Savevia.
abstract final class AppColors {
  // Civic Blue & Emerald Green brand palette
  static const Color primary = Color(0xFF1565C0);
  static const Color primaryDark = Color(0xFF0D47A1);
  static const Color primaryContainer = Color(0xFFDBEAFE);
  static const Color onPrimaryContainer = Color(0xFF0A2E66);

  static const Color secondary = Color(0xFF0F9D58);
  static const Color secondaryDark = Color(0xFF0F766E);
  static const Color secondaryContainer = Color(0xFFD1FAE5);
  static const Color onSecondaryContainer = Color(0xFF064E3B);

  static const Color tertiary = Color(0xFF0284C7);
  static const Color tertiaryContainer = Color(0xFFE0F2FE);
  static const Color onTertiaryContainer = Color(0xFF0C4A6E);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primary, secondaryDark],
  );

  static const LinearGradient cardAccentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1565C0), Color(0xFF0F9D58)],
  );

  // Light surfaces (clean white & soft civic tint)
  static const Color lightBackground = Color(0xFFF4F8FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFE8F1FA);
  static const Color lightOutline = Color(0xFFD0DFEE);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);

  // Dark surfaces
  static const Color darkBackground = Color(0xFF0B1320);
  static const Color darkSurface = Color(0xFF132033);
  static const Color darkSurfaceVariant = Color(0xFF1B2C45);
  static const Color darkOutline = Color(0xFF2B4162);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  // Status colors
  static const Color success = Color(0xFF0F9D58);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF1565C0);

  // Category accent tones
  static const Color categoryEducation = Color(0xFF1565C0);
  static const Color categoryHealthcare = Color(0xFF0F9D58);
  static const Color categoryHousing = Color(0xFF0284C7);
  static const Color categoryAgriculture = Color(0xFF15803D);
  static const Color categoryWomenChild = Color(0xFF0D9488);
  static const Color categoryEnterprise = Color(0xFF1D4ED8);
  static const Color categorySeniors = Color(0xFF0F766E);
  static const Color categoryEmployment = Color(0xFF0369A1);
}
