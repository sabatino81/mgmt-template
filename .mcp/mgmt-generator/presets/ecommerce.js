export default {
  name: 'E-commerce',
  description: 'Online retail with product sales, marketplace fees, and logistics-heavy cost structure.',
  colors: {
    primary: '#EA580C',
    secondary: '#0D9488',
    accent: '#DC2626',
  },
  budgetCategories: {
    revenue: [
      { id: 'product_sales', label: 'Product Sales', ceCode: 'A1' },
      { id: 'marketplace_fees', label: 'Marketplace Fees', ceCode: 'A1' },
      { id: 'other_revenue', label: 'Other Revenue', ceCode: 'A5' },
    ],
    variableCosts: [
      { id: 'cost_of_goods', label: 'Cost of Goods', ceCode: 'B6' },
      { id: 'shipping_logistics', label: 'Shipping & Logistics', ceCode: 'B7' },
      { id: 'payment_fees', label: 'Payment Fees', ceCode: 'B7' },
    ],
    fixedCosts: [
      { id: 'warehouse_ops', label: 'Warehouse Operations', ceCode: 'B7' },
      { id: 'marketing_acquisition', label: 'Marketing & Acquisition', ceCode: 'B7' },
      { id: 'tech_platform', label: 'Tech Platform', ceCode: 'B7' },
      { id: 'team_personnel', label: 'Team & Personnel', ceCode: 'B9' },
      { id: 'customer_service', label: 'Customer Service', ceCode: 'B9' },
      { id: 'general_expenses', label: 'General Expenses', ceCode: 'B14' },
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
  defaultModules: ['operations', 'crm', 'payments', 'marketing', 'budget', 'analytics'],
  defaultRoles: ['admin', 'team'],
};
