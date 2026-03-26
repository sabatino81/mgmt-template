import 'package:flutter/material.dart';

import 'package:mgmt_template/core/config/models/branding_config.dart';

/// Application color palette.
///
/// Colors are initialized from [ColorPalette] at startup via [init].
/// Every field is [static late] so the rest of the codebase can keep using
/// `AppColors.primary` etc. without any change.
class AppColors {
  AppColors._();

  /// Must be called once in main() after loading the config YAML.
  static void init(ColorPalette palette) {
    primary = palette.primary;
    primaryLight = palette.primaryLight;
    primaryDark = palette.primaryDark;

    secondary = palette.secondary;
    secondaryLight = palette.secondaryLight;
    secondaryDark = palette.secondaryDark;

    accent = palette.accent;

    background = palette.background;
    surface = palette.surface;
    surfaceVariant = palette.surfaceVariant;
    onSurface = palette.onSurface;
    onSurfaceVariant = palette.onSurfaceVariant;

    success = palette.success;
    warning = palette.warning;
    error = palette.error;
    info = palette.info;

    darkBackground = palette.darkBackground;
    darkSurface = palette.darkSurface;
    darkSurfaceVariant = palette.darkSurfaceVariant;

    sidebarGradientStart = palette.sidebarGradientStart;
    sidebarGradientEnd = palette.sidebarGradientEnd;
  }

  // Primary
  static late Color primary;
  static late Color primaryLight;
  static late Color primaryDark;

  // Secondary
  static late Color secondary;
  static late Color secondaryLight;
  static late Color secondaryDark;

  // Accent
  static late Color accent;

  // Neutrals
  static late Color background;
  static late Color surface;
  static late Color surfaceVariant;
  static late Color onSurface;
  static late Color onSurfaceVariant;

  // Semantic
  static late Color success;
  static late Color warning;
  static late Color error;
  static late Color info;

  // Dark theme
  static late Color darkBackground;
  static late Color darkSurface;
  static late Color darkSurfaceVariant;

  // Sidebar gradient
  static late Color sidebarGradientStart;
  static late Color sidebarGradientEnd;
}
