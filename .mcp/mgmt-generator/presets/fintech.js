export default {
  name: 'Fintech',
  description: 'Financial technology with transaction-based revenue, regulatory compliance, and risk management overhead.',
  colors: {
    primary: '#0F172A',
    secondary: '#06B6D4',
    accent: '#F97316',
  },
  budgetCategories: {
    revenue: [
      { id: 'transaction_fees', label: 'Transaction Fees', ceCode: 'A1' },
      { id: 'interchange_revenue', label: 'Interchange Revenue', ceCode: 'A1' },
      { id: 'subscription_revenue', label: 'Subscription Revenue', ceCode: 'A1' },
      { id: 'other_revenue', label: 'Other Revenue', ceCode: 'A5' },
    ],
    variableCosts: [
      { id: 'payment_processing', label: 'Payment Processing', ceCode: 'B7' },
      { id: 'fraud_prevention', label: 'Fraud Prevention', ceCode: 'B7' },
    ],
    fixedCosts: [
      { id: 'compliance_legal', label: 'Compliance & Legal', ceCode: 'B14' },
      { id: 'tech_infrastructure', label: 'Tech Infrastructure', ceCode: 'B7' },
      { id: 'engineering', label: 'Engineering', ceCode: 'B9' },
      { id: 'risk_management', label: 'Risk Management', ceCode: 'B7' },
      { id: 'team_personnel', label: 'Team & Personnel', ceCode: 'B9' },
      { id: 'marketing', label: 'Marketing', ceCode: 'B7' },
      { id: 'general_admin', label: 'General & Admin', ceCode: 'B14' },
      { id: 'depreciation', label: 'Depreciation', ceCode: 'B10' },
      { id: 'risk_provisions', label: 'Risk Provisions', ceCode: 'B12' },
    ],
    financial: [
      { id: 'financial_income', label: 'Financial Income', ceCode: 'C15' },
      { id: 'financial_expenses', label: 'Financial Expenses', ceCode: 'C17' },
    ],
    taxes: [
      { id: 'income_taxes', label: 'Income Taxes', ceCode: '22' },
    ],
  },
  defaultModules: ['crm', 'payments', 'budget', 'investor_relations', 'analytics'],
  defaultRoles: ['admin', 'team', 'investor', 'auditor'],
};
