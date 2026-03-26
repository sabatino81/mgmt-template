/**
 * Generator: navigation.yaml
 *
 * Produces a config file matching NavigationConfig in the Flutter app.
 * Root keys: sections, settings.
 *
 * The full navigation tree is encoded as JS data, organised by module.
 * The generator selects modules based on enabledModules and always
 * includes "home" and "settings".
 */

import { toYaml } from '../utils/yaml-builder.js';

// ---------------------------------------------------------------------------
// Navigation data — one entry per module
// ---------------------------------------------------------------------------

const HOME = {
  id: 'home',
  route: '/home',
  icon: 'dashboard_outlined',
  activeIcon: 'dashboard_rounded',
  labelKey: 'dashboard',
  page: 'dashboard',
};

const OPERATIONS = {
  id: 'operativa',
  route: '/operativa/ordini',
  icon: 'agriculture_outlined',
  activeIcon: 'agriculture_rounded',
  labelKey: 'sidebarOperativa',
  children: [
    {
      id: 'ordini',
      route: '/operativa/ordini',
      icon: 'local_shipping_outlined',
      activeIcon: 'local_shipping_rounded',
      labelKey: 'sidebarOrdini',
      page: 'placeholder',
      placeholderTitle: 'Orders & Fulfillment',
      placeholderSubtitle: 'Customer orders, tracking and logistics',
    },
    {
      id: 'fornitori',
      route: '/operativa/fornitori',
      icon: 'eco_outlined',
      activeIcon: 'eco_rounded',
      labelKey: 'sidebarFornitori',
      page: 'placeholder',
      placeholderTitle: 'Suppliers',
      placeholderSubtitle: 'Supplier registry, purchase orders and contracts',
    },
    {
      id: 'magazzino',
      route: '/operativa/magazzino',
      icon: 'warehouse_outlined',
      activeIcon: 'warehouse_rounded',
      labelKey: 'sidebarMagazzino',
      page: 'placeholder',
      placeholderTitle: 'Warehouse & Inventory',
      placeholderSubtitle: 'Stock, movements and inventory thresholds',
    },
    {
      id: 'logistica',
      route: '/operativa/logistica',
      icon: 'fire_truck_outlined',
      activeIcon: 'fire_truck_rounded',
      labelKey: 'sidebarLogistica',
      page: 'placeholder',
      placeholderTitle: 'Logistics',
      placeholderSubtitle: 'Shipments, carriers and tracking',
    },
  ],
};

const CRM = {
  id: 'crm',
  route: '/crm/d2c',
  icon: 'people_alt_outlined',
  activeIcon: 'people_alt_rounded',
  labelKey: 'sidebarCrm',
  children: [
    {
      id: 'd2c',
      route: '/crm/d2c',
      icon: 'person_outlined',
      activeIcon: 'person_rounded',
      labelKey: 'sidebarD2c',
      page: 'placeholder',
      placeholderTitle: 'D2C Customers',
      placeholderSubtitle: 'Direct customers and subscribers',
    },
    {
      id: 'b2b',
      route: '/crm/b2b',
      icon: 'business_outlined',
      activeIcon: 'business_rounded',
      labelKey: 'sidebarB2b',
      page: 'placeholder',
      placeholderTitle: 'B2B Corporate Clients',
      placeholderSubtitle: 'Corporate contracts and partnerships',
    },
    {
      id: 'pipeline',
      route: '/crm/pipeline',
      icon: 'filter_alt_outlined',
      activeIcon: 'filter_alt_rounded',
      labelKey: 'sidebarPipeline',
      page: 'placeholder',
      placeholderTitle: 'Prospect & Pipeline',
      placeholderSubtitle: 'Leads, prospects and sales pipeline',
    },
    {
      id: 'investor_crm',
      route: '/crm/investor',
      icon: 'manage_accounts_outlined',
      activeIcon: 'manage_accounts_rounded',
      labelKey: 'sidebarCrmInvestor',
      page: 'placeholder',
      placeholderTitle: 'Investor CRM',
      placeholderSubtitle: 'Investor behavior tracking in portal',
    },
  ],
};

const PAYMENTS = {
  id: 'pagamenti',
  route: '/pagamenti/entrate',
  icon: 'payments_outlined',
  activeIcon: 'payments_rounded',
  labelKey: 'sidebarPagamenti',
  children: [
    {
      id: 'entrate',
      route: '/pagamenti/entrate',
      icon: 'arrow_downward_outlined',
      activeIcon: 'arrow_downward_rounded',
      labelKey: 'sidebarEntrate',
      page: 'placeholder',
      placeholderTitle: 'Revenue',
      placeholderSubtitle: 'Payments received and collections',
    },
    {
      id: 'uscite',
      route: '/pagamenti/uscite',
      icon: 'arrow_upward_outlined',
      activeIcon: 'arrow_upward_rounded',
      labelKey: 'sidebarUscite',
      page: 'placeholder',
      placeholderTitle: 'Expenses',
      placeholderSubtitle: 'Payments made and costs',
    },
    {
      id: 'fatturazione',
      route: '/pagamenti/fatturazione',
      icon: 'receipt_long_outlined',
      activeIcon: 'receipt_long_rounded',
      labelKey: 'sidebarFatturazione',
      page: 'placeholder',
      placeholderTitle: 'Invoicing',
      placeholderSubtitle: 'Issued invoices and credit notes',
    },
    {
      id: 'riconciliazione',
      route: '/pagamenti/riconciliazione',
      icon: 'account_balance_outlined',
      activeIcon: 'account_balance_rounded',
      labelKey: 'sidebarRiconciliazione',
      page: 'placeholder',
      placeholderTitle: 'Bank Reconciliation',
      placeholderSubtitle: 'Bank statement matching',
    },
  ],
};

const MARKETING = {
  id: 'marketing',
  route: '/marketing/campagne',
  icon: 'campaign_outlined',
  activeIcon: 'campaign_rounded',
  labelKey: 'sidebarMarketing',
  children: [
    {
      id: 'campagne',
      route: '/marketing/campagne',
      icon: 'ads_click_outlined',
      activeIcon: 'ads_click',
      labelKey: 'sidebarCampagne',
      page: 'placeholder',
      placeholderTitle: 'Ad Campaigns',
      placeholderSubtitle: 'Advertising campaign management',
    },
    {
      id: 'partnership',
      route: '/marketing/partnership',
      icon: 'handshake_outlined',
      activeIcon: 'handshake_rounded',
      labelKey: 'sidebarPartnership',
      page: 'placeholder',
      placeholderTitle: 'Partnerships',
      placeholderSubtitle: 'Collaborations and commercial partners',
    },
    {
      id: 'contenuti',
      route: '/marketing/contenuti',
      icon: 'photo_library_outlined',
      activeIcon: 'photo_library_rounded',
      labelKey: 'sidebarContenuti',
      page: 'placeholder',
      placeholderTitle: 'Content & Social',
      placeholderSubtitle: 'Content marketing and social media',
    },
    {
      id: 'waitlist',
      route: '/marketing/waitlist',
      icon: 'flag_outlined',
      activeIcon: 'flag_rounded',
      labelKey: 'sidebarWaitlist',
      page: 'placeholder',
      placeholderTitle: 'Waitlist',
      placeholderSubtitle: 'Expansion waitlist',
    },
  ],
};

const COMMUNICATIONS = {
  id: 'comunicazioni',
  route: '/comunicazioni/email',
  icon: 'forum_outlined',
  activeIcon: 'forum_rounded',
  labelKey: 'sidebarComunicazioni',
  children: [
    {
      id: 'email_marketing',
      route: '/comunicazioni/email',
      icon: 'email_outlined',
      activeIcon: 'email_rounded',
      labelKey: 'sidebarEmailMarketing',
      page: 'placeholder',
      placeholderTitle: 'Email Marketing',
      placeholderSubtitle: 'Email campaigns and automations',
    },
    {
      id: 'notifiche',
      route: '/comunicazioni/notifiche',
      icon: 'notifications_active_outlined',
      activeIcon: 'notifications_active_rounded',
      labelKey: 'sidebarNotifiche',
      page: 'placeholder',
      placeholderTitle: 'App Notifications',
      placeholderSubtitle: 'Push notifications and segmentation',
    },
    {
      id: 'com_investor',
      route: '/comunicazioni/investor',
      icon: 'mark_email_read_outlined',
      activeIcon: 'mark_email_read_rounded',
      labelKey: 'sidebarComInvestor',
      page: 'placeholder',
      placeholderTitle: 'Investor Communications',
      placeholderSubtitle: 'Dedicated investor communications',
    },
  ],
};

const BUDGET = {
  id: 'budget',
  route: '/budget/dashboard',
  icon: 'account_balance_wallet_outlined',
  activeIcon: 'account_balance_wallet_rounded',
  labelKey: 'sidebarBudget',
  children: [
    {
      id: 'business_model',
      route: '/budget/business-model',
      icon: 'hub_outlined',
      activeIcon: 'hub_rounded',
      labelKey: 'sidebarBusinessModel',
      page: 'business_model',
    },
    {
      id: 'income_statement',
      route: '/budget/ce',
      icon: 'receipt_outlined',
      activeIcon: 'receipt_rounded',
      labelKey: 'sidebarCe',
      page: 'income_statement',
    },
    {
      id: 'cash_flow',
      route: '/budget/dashboard',
      icon: 'space_dashboard_outlined',
      activeIcon: 'space_dashboard_rounded',
      labelKey: 'sidebarCashFlow',
      page: 'budget_dashboard',
    },
    {
      id: 'balance_sheet',
      route: '/budget/sp',
      icon: 'balance_outlined',
      activeIcon: 'balance_rounded',
      labelKey: 'sidebarSp',
      page: 'balance_sheet',
    },
    {
      id: 'assumptions',
      route: '/budget/assunzioni',
      icon: 'tune_outlined',
      activeIcon: 'tune_rounded',
      labelKey: 'sidebarAssunzioni',
      page: 'assumptions',
    },
    {
      id: 'milestone',
      route: '/budget/milestone',
      icon: 'flag_outlined',
      activeIcon: 'flag_rounded',
      labelKey: 'sidebarMilestone',
      page: 'milestone_tracker',
    },
    {
      id: 'strumenti',
      route: '/budget/strumenti',
      icon: 'insights_outlined',
      activeIcon: 'insights_rounded',
      labelKey: 'sidebarStrumenti',
      children: [
        {
          id: 'break_even',
          route: '/budget/strumenti/break-even',
          icon: 'show_chart_outlined',
          activeIcon: 'show_chart_rounded',
          labelKey: 'sidebarBreakEven',
          page: 'placeholder',
          placeholderTitle: 'Break-Even Analysis',
        },
        {
          id: 'unit_economics',
          route: '/budget/strumenti/unit-economics',
          icon: 'pie_chart_outline',
          activeIcon: 'pie_chart_rounded',
          labelKey: 'sidebarUnitEconomics',
          page: 'placeholder',
          placeholderTitle: 'Unit Economics',
        },
        {
          id: 'cohort',
          route: '/budget/strumenti/cohort',
          icon: 'group_work_outlined',
          activeIcon: 'group_work_rounded',
          labelKey: 'sidebarCohort',
          page: 'placeholder',
          placeholderTitle: 'Cohort Analysis',
        },
        {
          id: 'waterfall',
          route: '/budget/strumenti/waterfall',
          icon: 'waterfall_chart_outlined',
          activeIcon: 'waterfall_chart_rounded',
          labelKey: 'sidebarWaterfall',
          page: 'placeholder',
          placeholderTitle: 'Revenue Waterfall',
        },
        {
          id: 'seed_readiness',
          route: '/budget/strumenti/seed-readiness',
          icon: 'check_circle_outline',
          activeIcon: 'check_circle_rounded',
          labelKey: 'sidebarSeedReadiness',
          page: 'placeholder',
          placeholderTitle: 'Seed Readiness',
        },
      ],
    },
  ],
};

const INVESTOR_RELATIONS = {
  id: 'investor_relations',
  route: '/trattative',
  icon: 'trending_up_outlined',
  activeIcon: 'trending_up_rounded',
  labelKey: 'sidebarInvestor',
  children: [
    {
      id: 'pitch_deck',
      route: '/pitch-deck',
      icon: 'slideshow_outlined',
      activeIcon: 'slideshow_rounded',
      labelKey: 'sidebarPitchDeck',
      page: 'pitch_deck',
    },
    {
      id: 'trattative',
      route: '/trattative',
      icon: 'handshake_outlined',
      activeIcon: 'handshake_rounded',
      labelKey: 'sidebarAnalisiDeal',
      page: 'trattative_router',
    },
    {
      id: 'data_room',
      route: '/data-room',
      icon: 'folder_special_outlined',
      activeIcon: 'folder_special_rounded',
      labelKey: 'sidebarDataRoom',
      page: 'data_room',
      children: [
        {
          id: 'legale',
          route: '/data-room/legale',
          icon: 'gavel_outlined',
          activeIcon: 'gavel_rounded',
          labelKey: 'sidebarLegale',
          page: 'data_room_legal',
        },
        {
          id: 'finanziario',
          route: '/data-room/finanziario',
          icon: 'account_balance_outlined',
          activeIcon: 'account_balance_rounded',
          labelKey: 'sidebarFinanziario',
          page: 'data_room_financial',
        },
        {
          id: 'team',
          route: '/data-room/team',
          icon: 'group_outlined',
          activeIcon: 'group_rounded',
          labelKey: 'sidebarTeam',
          page: 'data_room_team',
        },
        {
          id: 'prodotto',
          route: '/data-room/prodotto',
          icon: 'devices_outlined',
          activeIcon: 'devices_rounded',
          labelKey: 'sidebarProdotto',
          page: 'data_room_product',
        },
        {
          id: 'mercato',
          route: '/data-room/mercato',
          icon: 'store_outlined',
          activeIcon: 'store_rounded',
          labelKey: 'sidebarMercato',
          page: 'data_room_market',
        },
        {
          id: 'traction',
          route: '/data-room/traction',
          icon: 'rocket_launch_outlined',
          activeIcon: 'rocket_launch_rounded',
          labelKey: 'sidebarTraction',
          page: 'data_room_traction',
        },
      ],
    },
    {
      id: 'board_reporting',
      route: '/board-reporting',
      icon: 'assessment_outlined',
      activeIcon: 'assessment_rounded',
      labelKey: 'sidebarBoardReporting',
      page: 'board_reporting',
      children: [
        {
          id: 'monthly',
          route: '/board-reporting/monthly',
          icon: 'calendar_today_outlined',
          activeIcon: 'calendar_today_rounded',
          labelKey: 'sidebarMonthly',
          page: 'placeholder',
          placeholderTitle: 'Monthly Report',
        },
        {
          id: 'board_pack',
          route: '/board-reporting/board-pack',
          icon: 'library_books_outlined',
          activeIcon: 'library_books_rounded',
          labelKey: 'sidebarBoardPack',
          page: 'placeholder',
          placeholderTitle: 'Quarterly Board Pack',
        },
        {
          id: 'alert',
          route: '/board-reporting/alert',
          icon: 'notifications_outlined',
          activeIcon: 'notifications_rounded',
          labelKey: 'sidebarAlert',
          page: 'placeholder',
          placeholderTitle: 'Alerts & Notifications',
        },
        {
          id: 'archivio',
          route: '/board-reporting/archivio',
          icon: 'archive_outlined',
          activeIcon: 'archive_rounded',
          labelKey: 'sidebarArchivio',
          page: 'placeholder',
          placeholderTitle: 'Archive',
        },
      ],
    },
    {
      id: 'comparables',
      route: '/comparables',
      icon: 'compare_arrows_outlined',
      activeIcon: 'compare_arrows_rounded',
      labelKey: 'sidebarComparables',
      page: 'comparables',
      children: [
        {
          id: 'timeline',
          route: '/comparables/timeline',
          icon: 'timeline_outlined',
          activeIcon: 'timeline_rounded',
          labelKey: 'sidebarTimeline',
          page: 'placeholder',
          placeholderTitle: 'Timeline',
        },
        {
          id: 'successo',
          route: '/comparables/successo',
          icon: 'emoji_events_outlined',
          activeIcon: 'emoji_events_rounded',
          labelKey: 'sidebarSuccesso',
          page: 'placeholder',
          placeholderTitle: 'Success Stories',
        },
        {
          id: 'fallimento',
          route: '/comparables/fallimento',
          icon: 'warning_outlined',
          activeIcon: 'warning_rounded',
          labelKey: 'sidebarFallimento',
          page: 'placeholder',
          placeholderTitle: 'Failure Stories',
        },
        {
          id: 'multipli',
          route: '/comparables/multipli',
          icon: 'bar_chart_outlined',
          activeIcon: 'bar_chart_rounded',
          labelKey: 'sidebarMultipli',
          page: 'placeholder',
          placeholderTitle: 'Industry Multiples',
        },
      ],
    },
  ],
};

const ANALYTICS = {
  id: 'analytics',
  route: '/analytics/piattaforma',
  icon: 'bar_chart_outlined',
  activeIcon: 'bar_chart_rounded',
  labelKey: 'sidebarAnalytics',
  children: [
    {
      id: 'piattaforma',
      route: '/analytics/piattaforma',
      icon: 'analytics_outlined',
      activeIcon: 'analytics_rounded',
      labelKey: 'sidebarAnalyticsPiattaforma',
      page: 'placeholder',
      placeholderTitle: 'Platform Analytics',
    },
    {
      id: 'investor_portal',
      route: '/analytics/investor-portal',
      icon: 'person_search_outlined',
      activeIcon: 'person_search_rounded',
      labelKey: 'sidebarAnalyticsInvestor',
      page: 'placeholder',
      placeholderTitle: 'Investor Portal Analytics',
    },
    {
      id: 'report',
      route: '/analytics/report',
      icon: 'description_outlined',
      activeIcon: 'description_rounded',
      labelKey: 'sidebarReportGenerator',
      page: 'placeholder',
      placeholderTitle: 'Report Generator',
    },
    {
      id: 'export',
      route: '/analytics/export',
      icon: 'file_download_outlined',
      activeIcon: 'file_download_rounded',
      labelKey: 'sidebarExport',
      page: 'placeholder',
      placeholderTitle: 'Export',
    },
  ],
};

const SETTINGS = {
  id: 'impostazioni',
  route: '/impostazioni',
  icon: 'settings_outlined',
  activeIcon: 'settings_rounded',
  labelKey: 'sidebarImpostazioni',
  page: 'settings',
  children: [
    {
      id: 'utenti',
      route: '/impostazioni/utenti',
      icon: 'admin_panel_settings_outlined',
      activeIcon: 'admin_panel_settings_rounded',
      labelKey: 'sidebarUtenti',
      page: 'invita',
    },
    {
      id: 'business_line',
      route: '/impostazioni/business-line',
      icon: 'category_outlined',
      activeIcon: 'category_rounded',
      labelKey: 'sidebarBusinessLine',
      page: 'placeholder',
      placeholderTitle: 'Business Line',
    },
    {
      id: 'chiavi',
      route: '/impostazioni/chiavi',
      icon: 'percent_outlined',
      activeIcon: 'percent_rounded',
      labelKey: 'sidebarChiavi',
      page: 'placeholder',
      placeholderTitle: 'Allocation Keys',
    },
    {
      id: 'lingua',
      route: '/impostazioni/lingua',
      icon: 'language_outlined',
      activeIcon: 'language_rounded',
      labelKey: 'sidebarLingua',
      page: 'placeholder',
      placeholderTitle: 'Language',
    },
    {
      id: 'notifiche',
      route: '/impostazioni/notifiche',
      icon: 'notifications_outlined',
      activeIcon: 'notifications_rounded',
      labelKey: 'sidebarNotificheAlert',
      page: 'placeholder',
      placeholderTitle: 'Notifications & Alerts',
    },
    {
      id: 'integrazioni',
      route: '/impostazioni/integrazioni',
      icon: 'extension_outlined',
      activeIcon: 'extension_rounded',
      labelKey: 'sidebarIntegrazioni',
      page: 'placeholder',
      placeholderTitle: 'Integrations',
    },
    {
      id: 'sistema',
      route: '/impostazioni/sistema',
      icon: 'tune_outlined',
      activeIcon: 'tune_rounded',
      labelKey: 'sidebarSistema',
      page: 'placeholder',
      placeholderTitle: 'System Settings',
    },
    {
      id: 'backup',
      route: '/impostazioni/backup',
      icon: 'security_outlined',
      activeIcon: 'security_rounded',
      labelKey: 'sidebarBackup',
      page: 'placeholder',
      placeholderTitle: 'Backup & Security',
    },
  ],
};

// ---------------------------------------------------------------------------
// Module key -> navigation data mapping
// ---------------------------------------------------------------------------

const MODULE_MAP = {
  operations: OPERATIONS,
  crm: CRM,
  payments: PAYMENTS,
  marketing: MARKETING,
  communications: COMMUNICATIONS,
  budget: BUDGET,
  investor_relations: INVESTOR_RELATIONS,
  analytics: ANALYTICS,
};

// ---------------------------------------------------------------------------
// Public API
// ---------------------------------------------------------------------------

/**
 * Generate a navigation.yaml configuration string.
 *
 * Home and settings are always included.  Additional modules are added
 * based on the enabledModules array.
 *
 * @param {object}   opts
 * @param {string[]} opts.enabledModules - Module keys to include, e.g.
 *   ["operations", "crm", "payments", "marketing", "communications",
 *    "budget", "investor_relations", "analytics"].
 * @returns {string} YAML content for navigation.yaml.
 */
export function generateNavigation({ enabledModules = [] }) {
  const sections = [HOME];

  for (const moduleKey of enabledModules) {
    const moduleData = MODULE_MAP[moduleKey];
    if (moduleData) {
      sections.push(moduleData);
    }
  }

  const data = {
    sections,
    settings: SETTINGS,
  };

  return toYaml(data);
}
