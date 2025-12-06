import 'package:flutter/material.dart';

/// BlinkLock Color Palette - Clean, Flat, Professional
/// Solid colors with no gradients for modern minimalist design
class AppColors {
  AppColors._();

  // ============ PRIMARY COLORS (Blues) ============
  static const Color primaryDeep = Color(0xFF1E40AF); // Deep Blue
  static const Color primaryMedium = Color(0xFF3B82F6); // Medium Blue
  static const Color primaryLight = Color(0xFF60A5FA); // Light Blue
  static const Color primaryPale = Color(0xFFEFF6FF); // Very Pale Blue

  // ============ LIGHT THEME ============
  static const Color lightBackground = Color(0xFFFAFAFA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFF5F5F5);
  static const Color lightBorder = Color(0xFFE5E7EB);
  static const Color lightHover = Color(0xFFF3F4F6);

  // Text colors for light theme
  static const Color textLight = Color(0xFF111827);
  static const Color textLightSecondary = Color(0xFF6B7280);
  static const Color textLightTertiary = Color(0xFF9CA3AF);

  // ============ DARK THEME ============
  static const Color darkBackground = Color(0xFF111827);
  static const Color darkSurface = Color(0xFF1F2937);
  static const Color darkCard = Color(0xFF374151);
  static const Color darkElevated = Color(0xFF4B5563);
  static const Color darkBorder = Color(0xFF374151);
  static const Color darkHover = Color(0xFF4B5563);

  // Text colors for dark theme
  static const Color textDark = Color(0xFFF9FAFB);
  static const Color textDarkSecondary = Color(0xFF9CA3AF);
  static const Color textDarkTertiary = Color(0xFF6B7280);

  // ============ SEMANTIC COLORS ============
  static const Color success = Color(0xFF10B981);
  static const Color successBg = Color(0xFFECFDF5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFEF4444);
  static const Color errorBg = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoBg = Color(0xFFEFF6FF);

  // ============ STATUS COLORS ============
  static const Color statusActive = Color(0xFF10B981);
  static const Color statusInactive = Color(0xFF9CA3AF);
  static const Color statusDanger = Color(0xFFEF4444);
  static const Color statusWarning = Color(0xFFF59E0B);

  // ============ ACCENT COLORS (for modes) ============
  static const Color accentPurple = Color(0xFF8B5CF6);
  static const Color accentGreen = Color(0xFF10B981);
  static const Color accentOrange = Color(0xFFF59E0B);
  static const Color accentBlue = Color(0xFF3B82F6);
  static const Color accentRed = Color(0xFFEF4444);

  // Pale versions for backgrounds
  static const Color accentPurpleBg = Color(0xFFF5F3FF);
  static const Color accentGreenBg = Color(0xFFECFDF5);
  static const Color accentOrangeBg = Color(0xFFFEF3C7);
  static const Color accentBlueBg = Color(0xFFEFF6FF);
}
