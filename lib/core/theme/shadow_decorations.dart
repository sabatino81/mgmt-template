import 'package:flutter/material.dart';
import 'package:mgmt_template/core/theme/app_colors.dart';

/// Shadow decorations for consistent elevation effects across the app.
class ShadowDecorations {
  ShadowDecorations._();

  // ═══════════════════════════════════════════════════════════════════
  // ELEVATION SHADOWS
  // ═══════════════════════════════════════════════════════════════════

  static List<BoxShadow> get subtle => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get medium => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get strong => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.12),
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 6,
          offset: const Offset(0, 3),
        ),
      ];

  static List<BoxShadow> get floating => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.2),
          blurRadius: 24,
          offset: const Offset(0, 12),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ];

  // ═══════════════════════════════════════════════════════════════════
  // HOVER SHADOWS
  // ═══════════════════════════════════════════════════════════════════

  static List<BoxShadow> get cardRest => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 6,
          offset: const Offset(0, 3),
        ),
      ];

  static List<BoxShadow> get cardHover => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.1),
          blurRadius: 12,
          offset: const Offset(0, 6),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ];

  // ═══════════════════════════════════════════════════════════════════
  // GLOW EFFECTS (app palette)
  // ═══════════════════════════════════════════════════════════════════

  static List<BoxShadow> get glowGreen => [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.4),
          blurRadius: 12,
          spreadRadius: 0,
        ),
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.2),
          blurRadius: 20,
          spreadRadius: 0,
        ),
      ];

  static List<BoxShadow> get glowGold => [
        BoxShadow(
          color: AppColors.secondary.withValues(alpha: 0.4),
          blurRadius: 12,
          spreadRadius: 0,
        ),
        BoxShadow(
          color: AppColors.secondary.withValues(alpha: 0.2),
          blurRadius: 20,
          spreadRadius: 0,
        ),
      ];

  static List<BoxShadow> get glowRed => [
        BoxShadow(
          color: AppColors.accent.withValues(alpha: 0.4),
          blurRadius: 12,
          spreadRadius: 0,
        ),
        BoxShadow(
          color: AppColors.accent.withValues(alpha: 0.2),
          blurRadius: 20,
          spreadRadius: 0,
        ),
      ];

  static List<BoxShadow> get glowBlue => [
        BoxShadow(
          color: AppColors.info.withValues(alpha: 0.4),
          blurRadius: 12,
          spreadRadius: 0,
        ),
        BoxShadow(
          color: AppColors.info.withValues(alpha: 0.2),
          blurRadius: 20,
          spreadRadius: 0,
        ),
      ];

  // ═══════════════════════════════════════════════════════════════════
  // KPI CARD SHADOWS
  // ═══════════════════════════════════════════════════════════════════

  static List<BoxShadow> kpiShadow(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.3),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
        BoxShadow(
          color: color.withValues(alpha: 0.15),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  // ═══════════════════════════════════════════════════════════════════
  // DARK MODE SHADOWS
  // ═══════════════════════════════════════════════════════════════════

  static List<BoxShadow> get subtleDark => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.3),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get mediumDark => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.4),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> adaptive(BuildContext context,
      {ShadowLevel level = ShadowLevel.medium}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    switch (level) {
      case ShadowLevel.subtle:
        return isDark ? subtleDark : subtle;
      case ShadowLevel.medium:
        return isDark ? mediumDark : medium;
      case ShadowLevel.strong:
        return isDark ? mediumDark : strong;
    }
  }
}

enum ShadowLevel { subtle, medium, strong }
