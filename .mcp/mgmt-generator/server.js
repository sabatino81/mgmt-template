#!/usr/bin/env node
import { Server } from '@modelcontextprotocol/sdk/server/index.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} from '@modelcontextprotocol/sdk/types.js';

import { listPresets, presets } from './presets/index.js';
import { generateBranding } from './generators/branding.js';
import { generateCompany } from './generators/company.js';
import { generateBudgetCategories } from './generators/budget-categories.js';
import { generateNavigation } from './generators/navigation.js';
import { generateRbac } from './generators/rbac.js';
import { copyTemplate, writeConfigs, renamePackage } from './utils/template-copier.js';

import { fileURLToPath } from 'url';
import path from 'path';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const TEMPLATE_DIR = path.resolve(__dirname, '..', '..');

// ── MCP Server ──

const server = new Server(
  { name: 'mgmt-generator', version: '1.0.0' },
  { capabilities: { tools: {} } },
);

// ── Tool Definitions ──

server.setRequestHandler(ListToolsRequestSchema, async () => ({
  tools: [
    {
      name: 'list_industry_presets',
      description:
        'List available industry presets for the ERP template (SaaS, E-commerce, Food-tech, Fintech, Marketplace, Generic). Each preset includes default colors, budget categories, navigation modules, and roles.',
      inputSchema: { type: 'object', properties: {} },
    },
    {
      name: 'generate_branding',
      description:
        'Generate branding.yaml config from company name and brand color. Auto-generates a full 21-color palette from the primary color using HSL derivation.',
      inputSchema: {
        type: 'object',
        properties: {
          companyName: { type: 'string', description: 'Company name (e.g. "CloudFlow")' },
          shortName: { type: 'string', description: 'Short name / acronym (e.g. "CF")' },
          primaryColor: { type: 'string', description: 'Primary brand color as #RRGGBB hex' },
          secondaryColor: { type: 'string', description: 'Optional secondary color hex. Auto-derived if omitted.' },
          accentColor: { type: 'string', description: 'Optional accent color hex. Auto-derived if omitted.' },
          brandIcon: { type: 'string', description: 'Material Design icon name (default: rocket_launch)' },
          pdfBrandName: { type: 'string', description: 'Brand name for PDF exports (default: companyName)' },
        },
        required: ['companyName', 'shortName', 'primaryColor'],
      },
    },
    {
      name: 'generate_company',
      description:
        'Generate company.yaml config with company ID, locale, currency, and initial cash settings.',
      inputSchema: {
        type: 'object',
        properties: {
          companyId: { type: 'string', description: 'Kebab-case company identifier (e.g. "cloud-flow")' },
          defaultLocale: { type: 'string', description: 'Default locale code (en, it, de, fr, es)' },
          supportedLocales: {
            type: 'array',
            items: { type: 'string' },
            description: 'Supported locale codes array',
          },
          currency: { type: 'string', description: 'ISO 4217 currency code (EUR, USD, GBP, CHF)' },
          initialCash: { type: 'number', description: 'Starting cash in currency units' },
          fiscalYearStart: { type: 'string', description: 'Fiscal year start as MM-DD (default: 01-01)' },
        },
        required: ['companyId', 'defaultLocale', 'supportedLocales', 'currency', 'initialCash'],
      },
    },
    {
      name: 'generate_budget_categories',
      description:
        'Generate budget_categories.yaml from an industry preset or custom category definitions. Includes auto-generated CE code labels (Italian accounting standard art. 2425).',
      inputSchema: {
        type: 'object',
        properties: {
          industryPreset: {
            type: 'string',
            description: 'Preset key: saas, ecommerce, foodtech, fintech, marketplace, generic',
          },
          customCategories: {
            type: 'object',
            description: 'Custom categories object with revenue[], variableCosts[], fixedCosts[], financial[], taxes[] arrays. Each item: {id, label, ceCode}.',
          },
        },
      },
    },
    {
      name: 'generate_navigation',
      description:
        'Generate navigation.yaml from enabled modules. Home and Settings are always included. Choose which optional modules to enable.',
      inputSchema: {
        type: 'object',
        properties: {
          enabledModules: {
            type: 'array',
            items: { type: 'string' },
            description:
              'Modules to enable. Values: operations, crm, payments, marketing, communications, budget, investor_relations, analytics',
          },
        },
        required: ['enabledModules'],
      },
    },
    {
      name: 'generate_rbac',
      description:
        'Generate rbac.yaml with roles, access matrix, and investor phases. The access matrix is auto-generated based on selected roles and enabled modules.',
      inputSchema: {
        type: 'object',
        properties: {
          roles: {
            type: 'array',
            items: { type: 'string' },
            description:
              'Roles to include. Values: admin, team, investor, advisor, financial_advisor, auditor, partner, guest',
          },
          enabledModules: {
            type: 'array',
            items: { type: 'string' },
            description: 'Same module list as generate_navigation',
          },
        },
        required: ['roles', 'enabledModules'],
      },
    },
    {
      name: 'preview_project',
      description:
        'Preview a project before creation. Shows a summary of all generated configs: enabled modules, roles, categories, color palette.',
      inputSchema: {
        type: 'object',
        properties: {
          projectName: { type: 'string' },
          branding: { type: 'string', description: 'Generated branding.yaml content' },
          company: { type: 'string', description: 'Generated company.yaml content' },
          budgetCategories: { type: 'string', description: 'Generated budget_categories.yaml content' },
          navigation: { type: 'string', description: 'Generated navigation.yaml content' },
          rbac: { type: 'string', description: 'Generated rbac.yaml content' },
        },
        required: ['projectName', 'branding', 'company', 'budgetCategories', 'navigation', 'rbac'],
      },
    },
    {
      name: 'create_project',
      description:
        'Create the project: copy template, write YAML configs, rename Dart package. Returns next steps for the user.',
      inputSchema: {
        type: 'object',
        properties: {
          projectPath: { type: 'string', description: 'Absolute path for the new project directory' },
          projectName: { type: 'string', description: 'Project name (used for Dart package, snake_case)' },
          branding: { type: 'string' },
          company: { type: 'string' },
          budgetCategories: { type: 'string' },
          navigation: { type: 'string' },
          rbac: { type: 'string' },
        },
        required: ['projectPath', 'projectName', 'branding', 'company', 'budgetCategories', 'navigation', 'rbac'],
      },
    },
  ],
}));

// ── Tool Handlers ──

server.setRequestHandler(CallToolRequestSchema, async (request) => {
  const { name, arguments: args } = request.params;

  try {
    switch (name) {
      case 'list_industry_presets': {
        const result = listPresets();
        return ok(JSON.stringify(result, null, 2));
      }

      case 'generate_branding': {
        const yaml = generateBranding(args);
        return ok(yaml);
      }

      case 'generate_company': {
        const yaml = generateCompany(args);
        return ok(yaml);
      }

      case 'generate_budget_categories': {
        const yaml = generateBudgetCategories({ ...args, presets });
        return ok(yaml);
      }

      case 'generate_navigation': {
        const yaml = generateNavigation(args);
        return ok(yaml);
      }

      case 'generate_rbac': {
        const yaml = generateRbac(args);
        return ok(yaml);
      }

      case 'preview_project': {
        const lines = [
          `# Project Preview: ${args.projectName}`,
          '',
          `## branding.yaml (${args.branding.split('\n').length} lines)`,
          args.branding.slice(0, 500) + (args.branding.length > 500 ? '\n...' : ''),
          '',
          `## company.yaml (${args.company.split('\n').length} lines)`,
          args.company,
          '',
          `## budget_categories.yaml (${args.budgetCategories.split('\n').length} lines)`,
          args.budgetCategories.slice(0, 600) + (args.budgetCategories.length > 600 ? '\n...' : ''),
          '',
          `## navigation.yaml (${args.navigation.split('\n').length} lines)`,
          `(${args.navigation.split('\n').length} lines — showing first 20)`,
          args.navigation.split('\n').slice(0, 20).join('\n'),
          '...',
          '',
          `## rbac.yaml (${args.rbac.split('\n').length} lines)`,
          args.rbac.slice(0, 600) + (args.rbac.length > 600 ? '\n...' : ''),
        ];
        return ok(lines.join('\n'));
      }

      case 'create_project': {
        const { projectPath, projectName, branding, company, budgetCategories, navigation, rbac } = args;

        // 1. Copy template
        await copyTemplate(TEMPLATE_DIR, projectPath);

        // 2. Write configs
        await writeConfigs(projectPath, {
          'branding.yaml': branding,
          'company.yaml': company,
          'budget_categories.yaml': budgetCategories,
          'navigation.yaml': navigation,
          'rbac.yaml': rbac,
        });

        // 3. Rename package
        const snakeName = projectName.replace(/[- ]/g, '_').toLowerCase();
        const filesModified = await renamePackage(projectPath, snakeName);

        return ok(
          [
            `Project created successfully at: ${projectPath}`,
            `Package renamed: mgmt_template → ${snakeName} (${filesModified} files updated)`,
            '',
            '## Next Steps',
            `1. cd "${projectPath}"`,
            '2. flutter pub get',
            '3. Configure Supabase: edit assets/env/.env.dev',
            '4. flutter run -d chrome',
            '',
            'To customize further, edit the YAML files in config/ and rebuild.',
          ].join('\n'),
        );
      }

      default:
        throw new Error(`Unknown tool: ${name}`);
    }
  } catch (err) {
    return {
      content: [{ type: 'text', text: `Error: ${err.message}` }],
      isError: true,
    };
  }
});

function ok(text) {
  return { content: [{ type: 'text', text }] };
}

// ── Start ──

async function main() {
  const transport = new StdioServerTransport();
  await server.connect(transport);
  console.error('mgmt-generator MCP server running on stdio');
}

main().catch((err) => {
  console.error('Fatal:', err);
  process.exit(1);
});
