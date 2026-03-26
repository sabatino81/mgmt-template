/**
 * Generator: rbac.yaml
 *
 * Produces a config file matching the RBAC (Role-Based Access Control)
 * structure in the Flutter app.
 * Root keys: roles, accessMatrix, investorPhases.
 *
 * Access levels: "full", "hidden", "blocked".
 *
 * The access matrix is built dynamically based on enabled modules.
 * Routes belonging to disabled modules are set to "hidden" for all roles.
 */

import { toYaml } from '../utils/yaml-builder.js';

// ---------------------------------------------------------------------------
// Module -> route mapping
// ---------------------------------------------------------------------------

const MODULE_ROUTES = {
  operations: ['/operativa'],
  crm: ['/crm', '/crm/investor'],
  payments: ['/pagamenti'],
  marketing: ['/marketing'],
  communications: ['/comunicazioni', '/comunicazioni/investor'],
  budget: ['/budget', '/budget/business-line'],
  investor_relations: [
    '/pitch-deck',
    '/trattative',
    '/data-room',
    '/data-room/finanziario',
    '/esg-impact',
    '/board-reporting',
    '/comparables',
    '/simulatore',
  ],
  analytics: ['/analytics', '/analytics/investor-portal'],
};

// Settings routes are always included regardless of enabled modules.
const SETTINGS_ROUTES = [
  '/impostazioni',
  '/impostazioni/utenti',
  '/impostazioni/integrazioni',
  '/impostazioni/sistema',
  '/impostazioni/backup',
];

// ---------------------------------------------------------------------------
// Role base templates — default access when a module IS enabled
// ---------------------------------------------------------------------------

const ROLE_TEMPLATES = {
  admin: {
    '/home': 'full',
    '/operativa': 'full',
    '/crm': 'full',
    '/pagamenti': 'full',
    '/marketing': 'full',
    '/comunicazioni': 'full',
    '/budget': 'full',
    '/pitch-deck': 'full',
    '/trattative': 'full',
    '/data-room': 'full',
    '/esg-impact': 'full',
    '/board-reporting': 'full',
    '/comparables': 'full',
    '/simulatore': 'full',
    '/analytics': 'full',
    '/impostazioni': 'full',
  },

  team: {
    '/home': 'full',
    '/operativa': 'full',
    '/crm': 'full',
    '/crm/investor': 'hidden',
    '/pagamenti': 'full',
    '/marketing': 'full',
    '/comunicazioni': 'full',
    '/comunicazioni/investor': 'hidden',
    '/budget': 'full',
    '/budget/business-line': 'hidden',
    '/trattative': 'hidden',
    '/data-room': 'hidden',
    '/esg-impact': 'hidden',
    '/board-reporting': 'hidden',
    '/comparables': 'hidden',
    '/simulatore': 'hidden',
    '/analytics': 'full',
    '/analytics/investor-portal': 'hidden',
    '/impostazioni': 'full',
    '/impostazioni/utenti': 'hidden',
    '/impostazioni/integrazioni': 'hidden',
    '/impostazioni/sistema': 'hidden',
    '/impostazioni/backup': 'hidden',
  },

  investor: {
    '/home': 'full',
    '/operativa': 'blocked',
    '/crm': 'blocked',
    '/crm/investor': 'hidden',
    '/pagamenti': 'blocked',
    '/marketing': 'blocked',
    '/comunicazioni': 'blocked',
    '/comunicazioni/investor': 'hidden',
    '/budget': 'full',
    '/budget/business-line': 'hidden',
    '/pitch-deck': 'full',
    '/trattative': 'full',
    '/data-room': 'full',
    '/esg-impact': 'full',
    '/board-reporting': 'full',
    '/comparables': 'full',
    '/simulatore': 'full',
    '/analytics': 'blocked',
    '/analytics/investor-portal': 'hidden',
    '/impostazioni': 'blocked',
    '/impostazioni/utenti': 'hidden',
    '/impostazioni/integrazioni': 'hidden',
    '/impostazioni/sistema': 'hidden',
    '/impostazioni/backup': 'hidden',
  },

  advisor: {
    '/home': 'full',
    '/operativa': 'hidden',
    '/crm': 'hidden',
    '/pagamenti': 'hidden',
    '/marketing': 'hidden',
    '/comunicazioni': 'hidden',
    '/budget': 'full',
    '/trattative': 'hidden',
    '/data-room': 'hidden',
    '/data-room/finanziario': 'full',
    '/esg-impact': 'hidden',
    '/board-reporting': 'hidden',
    '/comparables': 'hidden',
    '/simulatore': 'hidden',
    '/analytics': 'full',
    '/analytics/investor-portal': 'hidden',
    '/impostazioni': 'full',
    '/impostazioni/utenti': 'hidden',
    '/impostazioni/integrazioni': 'hidden',
    '/impostazioni/sistema': 'hidden',
    '/impostazioni/backup': 'hidden',
  },

  financial_advisor: {
    '/home': 'full',
    '/operativa': 'blocked',
    '/crm': 'blocked',
    '/pagamenti': 'blocked',
    '/marketing': 'blocked',
    '/comunicazioni': 'blocked',
    '/budget': 'full',
    '/trattative': 'blocked',
    '/data-room': 'blocked',
    '/esg-impact': 'blocked',
    '/board-reporting': 'blocked',
    '/comparables': 'blocked',
    '/simulatore': 'blocked',
    '/analytics': 'blocked',
    '/impostazioni': 'blocked',
  },

  auditor: {
    '/home': 'full',
    '/operativa': 'full',
    '/crm': 'full',
    '/pagamenti': 'full',
    '/marketing': 'full',
    '/comunicazioni': 'full',
    '/budget': 'full',
    '/pitch-deck': 'full',
    '/trattative': 'full',
    '/data-room': 'full',
    '/esg-impact': 'full',
    '/board-reporting': 'full',
    '/comparables': 'full',
    '/simulatore': 'full',
    '/analytics': 'full',
    '/impostazioni': 'full',
  },

  partner: {
    '/home': 'full',
    '/operativa': 'hidden',
    '/crm': 'hidden',
    '/crm/b2b': 'full',
    '/pagamenti': 'hidden',
    '/marketing': 'hidden',
    '/comunicazioni': 'hidden',
    '/budget': 'full',
    '/budget/business-line': 'hidden',
    '/trattative': 'hidden',
    '/data-room': 'hidden',
    '/esg-impact': 'hidden',
    '/board-reporting': 'hidden',
    '/comparables': 'hidden',
    '/simulatore': 'hidden',
    '/analytics': 'hidden',
    '/impostazioni': 'full',
    '/impostazioni/utenti': 'hidden',
    '/impostazioni/integrazioni': 'hidden',
    '/impostazioni/sistema': 'hidden',
    '/impostazioni/backup': 'hidden',
  },

  guest: {
    '/home': 'hidden',
    '/operativa': 'hidden',
    '/crm': 'hidden',
    '/pagamenti': 'hidden',
    '/marketing': 'hidden',
    '/comunicazioni': 'hidden',
    '/budget': 'hidden',
    '/trattative': 'hidden',
    '/data-room': 'hidden',
    '/esg-impact': 'hidden',
    '/board-reporting': 'hidden',
    '/comparables': 'hidden',
    '/simulatore': 'hidden',
    '/analytics': 'hidden',
    '/impostazioni': 'hidden',
  },
};

// ---------------------------------------------------------------------------
// Investor phases — constant, always the same 7 phases
// ---------------------------------------------------------------------------

const INVESTOR_PHASES = [
  { id: 'pre_nda', name: 'Pre-NDA', order: 1, hasPortalAccess: false },
  { id: 'nda_signed', name: 'NDA Signed', order: 2, hasPortalAccess: true },
  {
    id: 'due_diligence',
    name: 'Due Diligence',
    order: 3,
    hasPortalAccess: true,
    overrides: {
      '/board-reporting': 'blocked',
      '/budget/business-line': 'hidden',
    },
  },
  {
    id: 'term_sheet',
    name: 'Term Sheet',
    order: 4,
    hasPortalAccess: true,
    overrides: {
      '/board-reporting': 'blocked',
      '/budget/business-line': 'hidden',
    },
  },
  { id: 'closing', name: 'Closing', order: 5, hasPortalAccess: true },
  { id: 'follow_on', name: 'Follow-On', order: 6, hasPortalAccess: true },
  { id: 'closed', name: 'Closed', order: 0, hasPortalAccess: false },
];

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/**
 * Collect all routes that belong to modules NOT in the enabled set.
 *
 * @param {string[]} enabledModules - Array of enabled module keys.
 * @returns {Set<string>} Routes that should be forced to "hidden".
 */
function getDisabledRoutes(enabledModules) {
  const enabled = new Set(enabledModules);
  const disabled = new Set();

  for (const [moduleKey, routes] of Object.entries(MODULE_ROUTES)) {
    if (!enabled.has(moduleKey)) {
      for (const route of routes) {
        disabled.add(route);
      }
    }
  }

  return disabled;
}

/**
 * Build the access matrix entry for a single role, applying module
 * enable/disable overrides.
 *
 * @param {string}     role           - Role name.
 * @param {Set<string>} disabledRoutes - Routes to force "hidden".
 * @returns {Record<string, string>} Route -> access level map.
 */
function buildRoleAccess(role, disabledRoutes) {
  const template = ROLE_TEMPLATES[role];
  if (!template) return {};

  const access = {};

  for (const [route, level] of Object.entries(template)) {
    if (disabledRoutes.has(route)) {
      access[route] = 'hidden';
    } else {
      access[route] = level;
    }
  }

  return access;
}

// ---------------------------------------------------------------------------
// Public API
// ---------------------------------------------------------------------------

/**
 * Generate an rbac.yaml configuration string.
 *
 * @param {object}   opts
 * @param {string[]} opts.roles          - Role names to include.
 * @param {string[]} opts.enabledModules - Module keys that are enabled.
 * @returns {string} YAML content for rbac.yaml.
 */
export function generateRbac({
  roles = ['admin', 'team', 'investor', 'advisor', 'financial_advisor', 'auditor', 'partner', 'guest'],
  enabledModules = [],
}) {
  const disabledRoutes = getDisabledRoutes(enabledModules);

  // Build access matrix for each role.
  const accessMatrix = {};
  for (const role of roles) {
    accessMatrix[role] = buildRoleAccess(role, disabledRoutes);
  }

  const data = {
    roles,
    accessMatrix,
  };

  // Include investorPhases if "investor" is among the selected roles.
  if (roles.includes('investor')) {
    data.investorPhases = INVESTOR_PHASES;
  }

  return toYaml(data);
}
