/**
 * Generator: branding.yaml
 *
 * Produces a config file matching BrandingConfig.fromYaml() in the Flutter app.
 * Root keys: app, brand, colors, pdf.
 *
 * Colors in the "colors" section use Flutter "0xFFRRGGBB" format.
 * Colors in the "pdf" section use "#RRGGBB" hex format.
 */

import { toYaml } from '../utils/yaml-builder.js';
import { generatePalette, hexToFlutter } from '../utils/color-utils.js';

/**
 * Generate a branding.yaml configuration string.
 *
 * @param {object}  opts
 * @param {string}  opts.companyName    - Full display name, e.g. "MGMT".
 * @param {string}  opts.shortName      - Abbreviated name for compact UI.
 * @param {string}  opts.primaryColor   - Primary colour as "#RRGGBB".
 * @param {string}  [opts.secondaryColor] - Secondary colour as "#RRGGBB".
 * @param {string}  [opts.accentColor]  - Accent colour as "#RRGGBB".
 * @param {string}  opts.brandIcon      - Material icon name, e.g. "rocket_launch".
 * @param {string}  opts.pdfBrandName   - Brand name for PDF exports.
 * @returns {string} YAML content for branding.yaml.
 */
export function generateBranding({
  companyName,
  shortName,
  primaryColor,
  secondaryColor,
  accentColor,
  brandIcon = 'rocket_launch',
  pdfBrandName,
}) {
  // Generate full 21-key palette from the provided colours.
  const palette = generatePalette(primaryColor, secondaryColor, accentColor);

  const data = {
    app: {
      name: companyName,
      shortName: shortName || companyName,
      title: `${companyName} Portal`,
      version: '1.0.0',
    },
    brand: {
      icon: brandIcon,
      iconBackgroundColor: palette.primaryDark,
      accentColor: palette.accent,
    },
    colors: {
      primary: palette.primary,
      primaryLight: palette.primaryLight,
      primaryDark: palette.primaryDark,
      secondary: palette.secondary,
      secondaryLight: palette.secondaryLight,
      secondaryDark: palette.secondaryDark,
      accent: palette.accent,
      background: palette.background,
      surface: palette.surface,
      surfaceVariant: palette.surfaceVariant,
      onSurface: palette.onSurface,
      onSurfaceVariant: palette.onSurfaceVariant,
      success: palette.success,
      warning: palette.warning,
      error: palette.error,
      info: palette.info,
      darkBackground: palette.darkBackground,
      darkSurface: palette.darkSurface,
      darkSurfaceVariant: palette.darkSurfaceVariant,
      sidebarGradientStart: palette.sidebarGradientStart,
      sidebarGradientEnd: palette.sidebarGradientEnd,
    },
    pdf: {
      brandName: pdfBrandName || companyName,
      navyHex: '#0C1B33',
      goldHex: '#D4952A',
      creamHex: '#F8F6F1',
    },
  };

  return toYaml(data);
}
