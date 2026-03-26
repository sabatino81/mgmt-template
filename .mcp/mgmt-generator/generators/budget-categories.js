/**
 * Generator: budget_categories.yaml
 *
 * Produces a config file matching BudgetCategoriesConfig in the Flutter app.
 * Root keys: categories (with revenue, variableCosts, fixedCosts, financial,
 * taxes), ceCodeLabels.
 *
 * The ceCodeLabels map is auto-generated from the CE codes actually used by
 * the selected categories.
 */

import { toYaml } from '../utils/yaml-builder.js';

// ---------------------------------------------------------------------------
// CE code lookup table — Italian "Conto Economico" line-item labels
// ---------------------------------------------------------------------------

const CE_CODE_LABELS = {
  'A1': 'A.1) Revenue from sales and services',
  'A5': 'A.5) Other revenue and income',
  'B6': 'B.6) Raw materials and consumables',
  'B7': 'B.7) Services',
  'B9': 'B.9) Personnel costs',
  'B10': 'B.10) Depreciation and amortization',
  'B12': 'B.12) Provisions for risks',
  'B14': 'B.14) Other operating expenses',
  'C15': 'C.15) Income from investments',
  'C17': 'C.17) Interest and other financial charges',
  '22': '22) Income taxes',
};

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/**
 * Collect all unique CE codes from a categories structure.
 *
 * @param {object} categories - Object with revenue, variableCosts, etc.
 * @returns {Set<string>} Unique CE code strings.
 */
function collectCeCodes(categories) {
  const codes = new Set();
  const groups = [
    categories.revenue,
    categories.variableCosts,
    categories.fixedCosts,
    categories.financial,
    categories.taxes,
  ];
  for (const group of groups) {
    if (!Array.isArray(group)) continue;
    for (const item of group) {
      if (item.ceCode) {
        codes.add(String(item.ceCode));
      }
    }
  }
  return codes;
}

/**
 * Build the ceCodeLabels map for only the codes that are actually used.
 *
 * @param {Set<string>} usedCodes - Set of CE code keys.
 * @returns {Record<string, string>} Filtered labels map.
 */
function buildCeCodeLabels(usedCodes) {
  const labels = {};
  // Iterate in the canonical order defined by CE_CODE_LABELS
  for (const [code, label] of Object.entries(CE_CODE_LABELS)) {
    if (usedCodes.has(code)) {
      labels[code] = label;
    }
  }
  return labels;
}

// ---------------------------------------------------------------------------
// Public API
// ---------------------------------------------------------------------------

/**
 * Generate a budget_categories.yaml configuration string.
 *
 * Provide EITHER an industryPreset (looked up from the presets map) OR a
 * customCategories object directly.  customCategories takes precedence.
 *
 * @param {object}  opts
 * @param {string}  [opts.industryPreset]   - Key into the presets map.
 * @param {object}  [opts.customCategories] - Direct categories structure.
 * @param {object}  [opts.presets]          - Map of preset key -> categories.
 * @returns {string} YAML content for budget_categories.yaml.
 */
export function generateBudgetCategories({
  industryPreset,
  customCategories,
  presets = {},
}) {
  let categories;

  if (customCategories) {
    categories = customCategories;
  } else if (industryPreset && presets[industryPreset]) {
    categories = presets[industryPreset];
  } else {
    throw new Error(
      `No categories provided. Supply "customCategories" or a valid "industryPreset" key.`
    );
  }

  // Auto-generate ceCodeLabels from every CE code referenced in categories.
  const usedCodes = collectCeCodes(categories);
  const ceCodeLabels = buildCeCodeLabels(usedCodes);

  const data = {
    categories: {
      revenue: categories.revenue || [],
      variableCosts: categories.variableCosts || [],
      fixedCosts: categories.fixedCosts || [],
      financial: categories.financial || [],
      taxes: categories.taxes || [],
    },
    ceCodeLabels,
  };

  return toYaml(data);
}
