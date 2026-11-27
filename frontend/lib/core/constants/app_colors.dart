import 'package:flutter/material.dart';

class AppColors {
  // Primary Palette - Modern Professional Blue for TRPL
  static const Color primary = Color(0xFF1E5BB8);
  static const Color primaryDark = Color(0xFF0F3B82);
  static const Color primaryLight = Color(0xFF4A89E8);
  static const Color primarySurface = Color(0xFFEFF5FF);

  // Secondary & Accents
  static const Color secondary = Color(0xFF0EA5E9);
  static const Color accent = Color(0xFF6366F1);

  // Status Colors (as requested)
  static const Color success = Color(0xFF10B981); // Hijau diterima
  static const Color successLight = Color(0xFFECFDF5);
  static const Color danger = Color(0xFFEF4444); // Merah ditolak
  static const Color dangerLight = Color(0xFFFEF2F2);
  static const Color warning = Color(0xFFF59E0B); // Kuning/oranye pending
  static const Color warningLight = Color(0xFFFFFBEB);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFFEFF6FF);

  // Neutral Colors
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFE2E8F0);
  static const Color border = Color(0xFFCBD5E1);

  // Typography Colors
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textLight = Color(0xFFFFFFFF);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF1E5BB8), Color(0xFF2563EB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF1E3A8A), Color(0xFF1E5BB8), Color(0xFF0EA5E9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
