import 'package:flutter/material.dart';

/// Skull Link palette.
///
/// Neutral slate surfaces and text, one blue accent for the primary action,
/// selection and the one number that matters. Status colors only carry
/// meaning (accepted, pending, rejected) and are used as small dots or text.
class AppColors {
  // Accent
  static const Color primary = Color(0xFF1D5FB0);
  static const Color primaryDark = Color(0xFF154A8C);
  static const Color primaryLight = Color(0xFF4A89E8);
  static const Color primarySurface = Color(0xFFEEF4FC);

  // Kept for older call sites: they now resolve to the single accent.
  static const Color secondary = primary;
  static const Color accent = primary;

  // Status
  static const Color success = Color(0xFF15803D);
  static const Color successLight = Color(0xFFF0FDF4);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerLight = Color(0xFFFEF2F2);
  static const Color warning = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFFFFBEB);
  static const Color info = primary;
  static const Color infoLight = primarySurface;

  // Neutral surfaces
  static const Color background = Color(0xFFF7F8FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFFFFFF);
  static const Color raised = Color(0xFFF1F3F6); // chips, inputs, quiet fills
  static const Color divider = Color(0xFFE6E8EC); // hairline
  static const Color border = Color(0xFFD5D9E0);

  // Text roles
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF4B5565);
  static const Color textMuted = Color(0xFF6B7487);
  static const Color textLight = Color(0xFFFFFFFF);

  // Former gradients are now flat fills; kept as gradients so existing
  // `gradient:` call sites keep compiling.
  static const LinearGradient primaryGradient = LinearGradient(colors: [primary, primary]);
  static const LinearGradient heroGradient = LinearGradient(colors: [primary, primary]);
}
