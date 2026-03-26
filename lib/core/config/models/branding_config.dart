import 'package:flutter/material.dart';

class BrandingConfig {
  const BrandingConfig({
    required this.appName,
    required this.appShortName,
    required this.appTitle,
    required this.appVersion,
    required this.brandIcon,
    required this.brandIconBg,
    required this.brandAccent,
    required this.colors,
    required this.pdfBrandName,
    required this.pdfNavyHex,
    required this.pdfGoldHex,
    required this.pdfCreamHex,
  });

  factory BrandingConfig.fromYaml(Map yaml) {
    final app = yaml['app'] as Map;
    final brand = yaml['brand'] as Map;
    final colors = yaml['colors'] as Map;
    final pdf = yaml['pdf'] as Map;

    return BrandingConfig(
      appName: app['name'] as String,
      appShortName: app['shortName'] as String,
      appTitle: app['title'] as String,
      appVersion: app['version'] as String,
      brandIcon: brand['icon'] as String,
      brandIconBg: _parseColor(brand['iconBackgroundColor'] as String),
      brandAccent: _parseColor(brand['accentColor'] as String),
      colors: ColorPalette.fromYaml(colors),
      pdfBrandName: pdf['brandName'] as String,
      pdfNavyHex: pdf['navyHex'] as String,
      pdfGoldHex: pdf['goldHex'] as String,
      pdfCreamHex: pdf['creamHex'] as String,
    );
  }

  final String appName;
  final String appShortName;
  final String appTitle;
  final String appVersion;
  final String brandIcon;
  final Color brandIconBg;
  final Color brandAccent;
  final ColorPalette colors;
  final String pdfBrandName;
  final String pdfNavyHex;
  final String pdfGoldHex;
  final String pdfCreamHex;

  static Color _parseColor(String hex) =>
      Color(int.parse(hex.replaceFirst('0x', ''), radix: 16));
}

class ColorPalette {
  const ColorPalette({
    required this.primary,
    required this.primaryLight,
    required this.primaryDark,
    required this.secondary,
    required this.secondaryLight,
    required this.secondaryDark,
    required this.accent,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.darkBackground,
    required this.darkSurface,
    required this.darkSurfaceVariant,
    required this.sidebarGradientStart,
    required this.sidebarGradientEnd,
  });

  factory ColorPalette.fromYaml(Map yaml) {
    Color c(String key) =>
        Color(int.parse((yaml[key] as String).replaceFirst('0x', ''), radix: 16));
    return ColorPalette(
      primary: c('primary'),
      primaryLight: c('primaryLight'),
      primaryDark: c('primaryDark'),
      secondary: c('secondary'),
      secondaryLight: c('secondaryLight'),
      secondaryDark: c('secondaryDark'),
      accent: c('accent'),
      background: c('background'),
      surface: c('surface'),
      surfaceVariant: c('surfaceVariant'),
      onSurface: c('onSurface'),
      onSurfaceVariant: c('onSurfaceVariant'),
      success: c('success'),
      warning: c('warning'),
      error: c('error'),
      info: c('info'),
      darkBackground: c('darkBackground'),
      darkSurface: c('darkSurface'),
      darkSurfaceVariant: c('darkSurfaceVariant'),
      sidebarGradientStart: c('sidebarGradientStart'),
      sidebarGradientEnd: c('sidebarGradientEnd'),
    );
  }

  final Color primary;
  final Color primaryLight;
  final Color primaryDark;
  final Color secondary;
  final Color secondaryLight;
  final Color secondaryDark;
  final Color accent;
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final Color darkBackground;
  final Color darkSurface;
  final Color darkSurfaceVariant;
  final Color sidebarGradientStart;
  final Color sidebarGradientEnd;
}
