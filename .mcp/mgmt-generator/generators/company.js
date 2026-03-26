/**
 * Generator: company.yaml
 *
 * Produces a config file matching CompanyConfig.fromYaml() in the Flutter app.
 * Root key: "company" with id, defaultLocale, supportedLocales, fiscalYearStart,
 * currency, and initialCash.
 */

import { toYaml } from '../utils/yaml-builder.js';

/**
 * Generate a company.yaml configuration string.
 *
 * @param {object}   opts
 * @param {string}   opts.companyId        - Slug identifier, e.g. "my-company".
 * @param {string}   opts.defaultLocale    - Primary locale, e.g. "en".
 * @param {string[]} opts.supportedLocales - List of locale codes, e.g. ["en","it"].
 * @param {string}   opts.currency         - ISO 4217 currency code, e.g. "EUR".
 * @param {number}   opts.initialCash      - Opening cash balance in minor-free units.
 * @param {string}   opts.fiscalYearStart  - MM-DD string, e.g. "01-01".
 * @returns {string} YAML content for company.yaml.
 */
export function generateCompany({
  companyId,
  defaultLocale = 'en',
  supportedLocales = ['en', 'it'],
  currency = 'EUR',
  initialCash = 500000,
  fiscalYearStart = '01-01',
}) {
  const data = {
    company: {
      id: companyId,
      defaultLocale,
      supportedLocales,
      fiscalYearStart,
      currency,
      initialCash,
    },
  };

  return toYaml(data);
}
