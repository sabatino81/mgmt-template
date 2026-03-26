import saas from './saas.js';
import ecommerce from './ecommerce.js';
import foodtech from './foodtech.js';
import fintech from './fintech.js';
import marketplace from './marketplace.js';
import generic from './generic.js';

export const presets = new Map([
  ['saas', saas],
  ['ecommerce', ecommerce],
  ['foodtech', foodtech],
  ['fintech', fintech],
  ['marketplace', marketplace],
  ['generic', generic],
]);

export function listPresets() {
  return [...presets.entries()].map(([key, p]) => ({
    key,
    name: p.name,
    description: p.description,
    colors: p.colors,
    defaultModules: p.defaultModules,
    defaultRoles: p.defaultRoles,
    categoryCount: {
      revenue: p.budgetCategories.revenue.length,
      costs: p.budgetCategories.variableCosts.length + p.budgetCategories.fixedCosts.length,
    },
  }));
}
