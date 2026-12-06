import 'package:clinic_app/core/constants/app_color.dart';
import 'package:flutter/material.dart';

class AppThemeColors {
  AppThemeColors._();

  // LIGHT PALETTE
  static const light = AppThemePalette(
    primary: AppColor.stateIndigo,
    secondary: AppColor.trueCobalt,
    accent: AppColor.electricSapphire,

    background: AppColor.backGround,
    surface: Colors.white,
    card: Colors.white,

    textPrimary: AppColor.inkBlack,
    textSecondary: Color(0xFF64748B),
    textHint: Color(0xFF94A3B8),

    border: Color(0xFFE2E8F0),
    divider: Color(0xFFE2E8F0),

    inputBackground: AppColor.carbonBlack,

    icon: Color(0xFF475569),

    success: Color(0xFF16A34A),
    warning: Color(0xFFF59E0B),
    error: Color(0xFFDC2626),

    disabled: Color(0xFFCBD5E1),
    overlay: Color(0x1A000000),
  );

  // DARK PALETTE
  static const dark = AppThemePalette(
    primary: Color(0xFF818CF8),
    secondary: Color(0xFF60A5FA),
    accent: Color(0xFF93C5FD),

    background: Color(0xFF101827),
    surface: Color(0xFF1E293B),
    card: Color(0xFF1E293B),

    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFFCBD5E1),
    textHint: Color(0xFF94A3B8),

    border: Color(0xFF334155),
    divider: Color(0xFF334155),

    inputBackground: Color(0xFF172235),

    icon: Color(0xFFCBD5E1),

    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    error: Color(0xFFF87171),

    disabled: Color(0xFF475569),
    overlay: Color(0x66000000),
  );
}

class AppThemePalette {
  final Color primary;
  final Color secondary;
  final Color accent;

  final Color background;
  final Color surface;
  final Color card;

  final Color textPrimary;
  final Color textSecondary;
  final Color textHint;

  final Color border;
  final Color divider;

  final Color inputBackground;

  final Color icon;

  final Color success;
  final Color warning;
  final Color error;

  final Color disabled;
  final Color overlay;

  const AppThemePalette({
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.background,
    required this.surface,
    required this.card,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.border,
    required this.divider,
    required this.inputBackground,
    required this.icon,
    required this.success,
    required this.warning,
    required this.error,
    required this.disabled,
    required this.overlay,
  });
}