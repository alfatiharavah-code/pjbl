import 'package:flutter/material.dart';

/// Skill Link palette — matches the Figma design system
/// (signature #418DD9 -> #E5E1D0 gradient, #1E5BB8 primary accent, crisp white cards).
class AppColors {
  // Accent
  static const Color primary = Color(0xFF1E5BB8);
  static const Color primaryDark = Color(0xFF154A8C);
  static const Color primaryLight = Color(0xFF418DD9);
  static const Color primarySurface = Color(0xFFE8EEF9);

  // Kept for older call sites
  static const Color secondary = primary;
  static const Color accent = primary;

  // Status
  static const Color success = Color(0xFF0F9D6B);
  static const Color successLight = Color(0xFFE9F8F0);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerLight = Color(0xFFFEF2F2);
  static const Color warning = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFFDF1D8);
  static const Color info = primary;
  static const Color infoLight = primarySurface;

  // Neutral surfaces
  static const Color background = Color(0xFFF7F8FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFFFFFF);
  static const Color raised = Color(0xFFEEF2F7); // chips, inputs, quiet fills
  static const Color divider = Color(0xFFE3E9F3); // hairline
  static const Color border = Color(0xFFCBD5E1);

  // Text roles
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF374151);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color textLight = Color(0xFFFFFFFF);

  // Signature Skill Link blue-to-cream gradient
  static const Color gradientTop = Color(0xFF418DD9);
  static const Color gradientBottom = Color(0xFFE5E1D0);

  static const LinearGradient pageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [gradientTop, gradientBottom],
    stops: [0.0, 0.92],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primary],
  );
  static const LinearGradient heroGradient = pageGradient;
}
