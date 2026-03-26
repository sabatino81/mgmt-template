export default {
  name: 'Food-tech / AgriTech',
  description: 'Food technology and agriculture with D2C and B2B channels, production costs, and partnership-driven growth.',
  colors: {
    primary: '#2D6A4F',
    secondary: '#D4A373',
    accent: '#E63946',
  },
  budgetCategories: {
    revenue: [
      { id: 'ricavi_d2c', label: 'Ricavi D2C', ceCode: 'A1' },
      { id: 'ricavi_b2b', label: 'Ricavi B2B', ceCode: 'A1' },
      { id: 'altri_ricavi', label: 'Altri Ricavi', ceCode: 'A5' },
    ],
    variableCosts: [
      { id: 'costo_prodotto', label: 'Costo Prodotto', ceCode: 'B6' },
      { id: 'logistica_spedizioni', label: 'Logistica & Spedizioni', ceCode: 'B7' },
    ],
    fixedCosts: [
      { id: 'sviluppo_tech', label: 'Sviluppo Tech', ceCode: 'B7' },
      { id: 'marketing_acquisizione', label: 'Marketing & Acquisizione', ceCode: 'B7' },
      { id: 'team_personale', label: 'Team & Personale', ceCode: 'B9' },
      { id: 'advisory_partnership', label: 'Advisory & Partnership', ceCode: 'B7' },
      { id: 'legale_admin', label: 'Legale & Admin', ceCode: 'B14' },
      { id: 'saas_hosting', label: 'SaaS & Hosting', ceCode: 'B14' },
      { id: 'collaborazioni', label: 'Collaborazioni', ceCode: 'B14' },
      { id: 'ammortamenti', label: 'Ammortamenti', ceCode: 'B10' },
      { id: 'accantonamenti', label: 'Accantonamenti', ceCode: 'B12' },
      { id: 'spese_generali', label: 'Spese Generali', ceCode: 'B14' },
    ],
    financial: [
      { id: 'financial_income', label: 'Financial Income', ceCode: 'C15' },
      { id: 'financial_expenses', label: 'Financial Expenses', ceCode: 'C17' },
    ],
    taxes: [
      { id: 'income_taxes', label: 'Income Taxes', ceCode: '22' },
    ],
  },
  defaultModules: ['operations', 'crm', 'payments', 'marketing', 'communications', 'budget', 'investor_relations', 'analytics'],
  defaultRoles: ['admin', 'team', 'investor', 'advisor', 'partner'],
};
