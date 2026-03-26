/**
 * Color utilities for mgmt-generator MCP server.
 *
 * All functions operate on standard "#RRGGBB" hex strings and Flutter
 * "0xFFRRGGBB" color literals.  No external dependencies.
 */

/**
 * Clamp a number between min and max (inclusive).
 */
function clamp(value, min = 0, max = 100) {
  return Math.max(min, Math.min(max, value));
}

/**
 * Normalise a hex colour string.
 * Accepts "#RGB", "#RRGGBB", "RGB", "RRGGBB".
 * Returns a 6-char uppercase hex string (no "#").
 */
function normalizeHex(hex) {
  let h = hex.replace(/^#/, '');
  if (h.length === 3) {
    h = h[0] + h[0] + h[1] + h[1] + h[2] + h[2];
  }
  if (h.length !== 6 || !/^[0-9A-Fa-f]{6}$/.test(h)) {
    throw new Error(`Invalid hex colour: "${hex}"`);
  }
  return h.toUpperCase();
}

// ---------------------------------------------------------------------------
// Hex <-> HSL conversions
// ---------------------------------------------------------------------------

/**
 * Convert a "#RRGGBB" hex string to an HSL object.
 *
 * @param {string} hex - Hex colour, e.g. "#2D6A4F".
 * @returns {{ h: number, s: number, l: number }}
 *   h in [0, 360), s and l in [0, 100].
 */
export function hexToHsl(hex) {
  const h6 = normalizeHex(hex);
  const r = parseInt(h6.substring(0, 2), 16) / 255;
  const g = parseInt(h6.substring(2, 4), 16) / 255;
  const b = parseInt(h6.substring(4, 6), 16) / 255;

  const max = Math.max(r, g, b);
  const min = Math.min(r, g, b);
  const delta = max - min;

  let hue = 0;
  let sat = 0;
  const lit = (max + min) / 2;

  if (delta !== 0) {
    sat = lit > 0.5
      ? delta / (2 - max - min)
      : delta / (max + min);

    if (max === r) {
      hue = ((g - b) / delta + (g < b ? 6 : 0)) * 60;
    } else if (max === g) {
      hue = ((b - r) / delta + 2) * 60;
    } else {
      hue = ((r - g) / delta + 4) * 60;
    }
  }

  return {
    h: Math.round(hue * 10) / 10,
    s: Math.round(sat * 1000) / 10,
    l: Math.round(lit * 1000) / 10,
  };
}

/**
 * Convert HSL values to a "#RRGGBB" hex string.
 *
 * @param {number} h - Hue in [0, 360).
 * @param {number} s - Saturation in [0, 100].
 * @param {number} l - Lightness in [0, 100].
 * @returns {string} Hex colour, e.g. "#2D6A4F".
 */
export function hslToHex(h, s, l) {
  const hNorm = ((h % 360) + 360) % 360;
  const sNorm = clamp(s, 0, 100) / 100;
  const lNorm = clamp(l, 0, 100) / 100;

  const c = (1 - Math.abs(2 * lNorm - 1)) * sNorm;
  const x = c * (1 - Math.abs(((hNorm / 60) % 2) - 1));
  const m = lNorm - c / 2;

  let r = 0, g = 0, b = 0;

  if (hNorm < 60)       { r = c; g = x; b = 0; }
  else if (hNorm < 120) { r = x; g = c; b = 0; }
  else if (hNorm < 180) { r = 0; g = c; b = x; }
  else if (hNorm < 240) { r = 0; g = x; b = c; }
  else if (hNorm < 300) { r = x; g = 0; b = c; }
  else                   { r = c; g = 0; b = x; }

  const toHex = (v) => {
    const n = Math.round((v + m) * 255);
    return clamp(n, 0, 255).toString(16).padStart(2, '0').toUpperCase();
  };

  return `#${toHex(r)}${toHex(g)}${toHex(b)}`;
}

// ---------------------------------------------------------------------------
// Flutter colour format
// ---------------------------------------------------------------------------

/**
 * Convert a "#RRGGBB" hex string to the Flutter "0xFFRRGGBB" format.
 *
 * @param {string} hex - Hex colour, e.g. "#2D6A4F".
 * @returns {string} Flutter colour literal, e.g. "0xFF2D6A4F".
 */
export function hexToFlutter(hex) {
  const h6 = normalizeHex(hex);
  return `0xFF${h6}`;
}

// ---------------------------------------------------------------------------
// Palette generation
// ---------------------------------------------------------------------------

/**
 * Helper: derive a Flutter colour from a base HSL with offsets.
 */
function derive(base, hOffset, sOffset, lOffset) {
  const h = base.h + hOffset;
  const s = clamp(base.s + sOffset, 0, 100);
  const l = clamp(base.l + lOffset, 0, 100);
  return hexToFlutter(hslToHex(h, s, l));
}

/**
 * Generate a full 21-key colour palette from 1-3 input colours.
 *
 * @param {string}  primaryHex    - Required primary colour, e.g. "#2D6A4F".
 * @param {string} [secondaryHex] - Optional secondary colour.
 * @param {string} [accentHex]    - Optional accent colour.
 * @returns {Record<string, string>} Object with 21 Flutter colour strings.
 */
export function generatePalette(primaryHex, secondaryHex, accentHex) {
  const pHsl = hexToHsl(primaryHex);

  // --- Primary family ---
  const primary = hexToFlutter(primaryHex);
  const primaryLight = derive(pHsl, 0, -5, +15);
  const primaryDark  = derive(pHsl, 0, +5, -15);

  // --- Secondary family ---
  let secondary;
  let sHsl;
  if (secondaryHex) {
    secondary = hexToFlutter(secondaryHex);
    sHsl = hexToHsl(secondaryHex);
  } else {
    sHsl = {
      h: pHsl.h + 150,
      s: clamp(pHsl.s - 10, 0, 100),
      l: clamp(pHsl.l + 5, 0, 100),
    };
    secondary = hexToFlutter(hslToHex(sHsl.h, sHsl.s, sHsl.l));
  }
  const secondaryLight = derive(sHsl, 0, 0, +10);
  const secondaryDark  = derive(sHsl, 0, 0, -10);

  // --- Accent ---
  let accent;
  if (accentHex) {
    accent = hexToFlutter(accentHex);
  } else {
    accent = derive(pHsl, +30, +10, 0);
  }

  // --- Surfaces ---
  const background     = derive(pHsl, 0, 15 - pHsl.s, 97 - pHsl.l);
  const surface        = '0xFFFFFFFF';
  const surfaceVariant = derive(pHsl, 0, 10 - pHsl.s, 94 - pHsl.l);
  const onSurface        = '0xFF1A1A1A';
  const onSurfaceVariant = '0xFF6B6B6B';

  // --- Semantic ---
  const success = '0xFF40916C';
  const warning = '0xFFE9C46A';
  const error   = '0xFFE63946';
  const info    = '0xFF457B9D';

  // --- Dark theme ---
  const darkBackground     = derive(pHsl, +5, 40 - pHsl.s, 10 - pHsl.l);
  const darkSurface        = derive(pHsl, +5, 30 - pHsl.s, 14 - pHsl.l);
  const darkSurfaceVariant = derive(pHsl, +5, 25 - pHsl.s, 18 - pHsl.l);

  // --- Sidebar gradient ---
  const sidebarGradientStart = primary;
  const sidebarGradientEnd   = primaryDark;

  return {
    primary,
    primaryLight,
    primaryDark,
    secondary,
    secondaryLight,
    secondaryDark,
    accent,
    background,
    surface,
    surfaceVariant,
    onSurface,
    onSurfaceVariant,
    success,
    warning,
    error,
    info,
    darkBackground,
    darkSurface,
    darkSurfaceVariant,
    sidebarGradientStart,
    sidebarGradientEnd,
  };
}
