export default {
  name: 'SaaS B2B',
  description: 'Software-as-a-Service with recurring subscription revenue, low marginal costs, and high R&D investment.',
  colors: {
    primary: '#2563EB',
    secondary: '#7C3AED',
    accent: '#F59E0B',
  },
  budgetCategories: {
    revenue: [
      { id: 'subscription_revenue', label: 'Subscription Revenue (MRR)', ceCode: 'A1' },
      { id: 'professional_services', label: 'Professional Services', ceCode: 'A1' },
      { id: 'other_revenue', label: 'Other Revenue', ceCode: 'A5' },
    ],
    variableCosts: [
      { id: 'hosting_infrastructure', label: 'Hosting & Infrastructure', ceCode: 'B7' },
      { id: 'payment_processing', label: 'Payment Processing', ceCode: 'B7' },
    ],
    fixedCosts: [
      { id: 'engineering', label: 'Engineering', ceCode: 'B9' },
      { id: 'sales_marketing', label: 'Sales & Marketing', ceCode: 'B7' },
      { id: 'customer_success', label: 'Customer Success', ceCode: 'B9' },
      { id: 'general_admin', label: 'General & Admin', ceCode: 'B14' },
      { id: 'office_tools', label: 'Office & Tools', ceCode: 'B14' },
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
  defaultModules: ['operations', 'crm', 'payments', 'budget', 'investor_relations', 'analytics'],
  defaultRoles: ['admin', 'team', 'investor', 'advisor'],
};
