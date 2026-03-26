export default {
  name: 'Marketplace',
  description: 'Two-sided marketplace with commission-based revenue, trust & safety costs, and dual acquisition funnels.',
  colors: {
    primary: '#7C3AED',
    secondary: '#EC4899',
    accent: '#10B981',
  },
  budgetCategories: {
    revenue: [
      { id: 'commission_revenue', label: 'Commission Revenue', ceCode: 'A1' },
      { id: 'premium_listings', label: 'Premium Listings', ceCode: 'A1' },
      { id: 'advertising_revenue', label: 'Advertising Revenue', ceCode: 'A1' },
      { id: 'other_revenue', label: 'Other Revenue', ceCode: 'A5' },
    ],
    variableCosts: [
      { id: 'payment_processing', label: 'Payment Processing', ceCode: 'B7' },
      { id: 'trust_safety', label: 'Trust & Safety', ceCode: 'B7' },
    ],
    fixedCosts: [
      { id: 'seller_acquisition', label: 'Seller Acquisition', ceCode: 'B7' },
      { id: 'buyer_acquisition', label: 'Buyer Acquisition', ceCode: 'B7' },
      { id: 'tech_platform', label: 'Tech Platform', ceCode: 'B7' },
      { id: 'customer_support', label: 'Customer Support', ceCode: 'B9' },
      { id: 'team_personnel', label: 'Team & Personnel', ceCode: 'B9' },
      { id: 'legal_compliance', label: 'Legal & Compliance', ceCode: 'B14' },
      { id: 'general_admin', label: 'General & Admin', ceCode: 'B14' },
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
  defaultModules: ['crm', 'marketing', 'payments', 'budget', 'analytics'],
  defaultRoles: ['admin', 'team', 'investor'],
};
