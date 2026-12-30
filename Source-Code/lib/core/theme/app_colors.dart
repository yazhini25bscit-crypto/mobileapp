import 'package:material_ui/material_ui.dart';

/// Semantic color tokens tailored for Savevia's civic & government scheme guide.
abstract final class AppColors {
  // Primary civic navy & trust teal
  static const Color primary = Color(0xFF1B365D);
  static const Color primaryContainer = Color(0xFFD9E4F5);
  static const Color onPrimaryContainer = Color(0xFF0F223D);

  static const Color secondary = Color(0xFF0F766E);
  static const Color secondaryContainer = Color(0xFFCCFBF1);
  static const Color onSecondaryContainer = Color(0xFF064E48);

  static const Color tertiary = Color(0xFFB45309);
  static const Color tertiaryContainer = Color(0xFFFEF3C7);
  static const Color onTertiaryContainer = Color(0xFF78350F);

  // Light surfaces
  static const Color lightBackground = Color(0xFFF6F8FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEBF0F6);
  static const Color lightOutline = Color(0xFFD0D8E4);
  static const Color lightTextPrimary = Color(0xFF111827);
  static const Color lightTextSecondary = Color(0xFF4B5563);

  // Dark surfaces
  static const Color darkBackground = Color(0xFF0D1420);
  static const Color darkSurface = Color(0xFF151F30);
  static const Color darkSurfaceVariant = Color(0xFF1E2B42);
  static const Color darkOutline = Color(0xFF2D3E5B);
  static const Color darkTextPrimary = Color(0xFFF3F6FA);
  static const Color darkTextSecondary = Color(0xFFA7B4C9);

  // Status colors
  static const Color success = Color(0xFF15803D);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFB91C1C);
  static const Color info = Color(0xFF0369A1);

  // Category accent tones
  static const Color categoryEducation = Color(0xFF2563EB);
  static const Color categoryHealthcare = Color(0xFFDC2626);
  static const Color categoryHousing = Color(0xFF7C3AED);
  static const Color categoryAgriculture = Color(0xFF15803D);
  static const Color categoryWomenChild = Color(0xFFDB2777);
  static const Color categoryEnterprise = Color(0xFFD97706);
  static const Color categorySeniors = Color(0xFF0F766E);
  static const Color categoryEmployment = Color(0xFF0284C7);
}
