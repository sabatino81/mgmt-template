export default {
  name: 'Generic Startup',
  description: 'General-purpose startup template with flexible revenue streams and a lean cost structure.',
  colors: {
    primary: '#3B82F6',
    secondary: '#F59E0B',
    accent: '#EF4444',
  },
  budgetCategories: {
    revenue: [
      { id: 'primary_revenue', label: 'Primary Revenue', ceCode: 'A1' },
      { id: 'secondary_revenue', label: 'Secondary Revenue', ceCode: 'A1' },
      { id: 'other_revenue', label: 'Other Revenue', ceCode: 'A5' },
    ],
    variableCosts: [
      { id: 'direct_costs', label: 'Direct Costs', ceCode: 'B6' },
      { id: 'service_costs', label: 'Service Costs', ceCode: 'B7' },
    ],
    fixedCosts: [
      { id: 'team_personnel', label: 'Team & Personnel', ceCode: 'B9' },
      { id: 'marketing', label: 'Marketing', ceCode: 'B7' },
      { id: 'tech_development', label: 'Tech & Development', ceCode: 'B7' },
      { id: 'legal_admin', label: 'Legal & Admin', ceCode: 'B14' },
      { id: 'office_operations', label: 'Office & Operations', ceCode: 'B14' },
      { id: 'depreciation', label: 'Depreciation', ceCode: 'B10' },
    ],
    financial: [
      { id: 'financial_income', label: 'Financial Income', ceCode: 'C15' },
      { id: 'financial_expenses', label: 'Financial Expenses', ceCode: 'C17' },
    ],
    taxes: [
      { id: 'income_taxes', label: 'Income Taxes', ceCode: '22' },
    ],
  },
  defaultModules: ['budget', 'investor_relations', 'analytics'],
  defaultRoles: ['admin', 'team', 'investor'],
};
