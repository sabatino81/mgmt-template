import 'package:flutter/material.dart';

import 'package:mgmt_template/features/board_reporting/presentation/board_reporting_page.dart';
import 'package:mgmt_template/features/budget/presentation/assunzioni_page.dart';
import 'package:mgmt_template/features/budget/presentation/budget_dashboard_page.dart';
import 'package:mgmt_template/features/budget/presentation/business_model_page.dart';
import 'package:mgmt_template/features/budget/presentation/conto_economico_page.dart';
import 'package:mgmt_template/features/budget/presentation/fase0_page.dart';
import 'package:mgmt_template/features/budget/presentation/milestone_tracker_page.dart';
import 'package:mgmt_template/features/budget/presentation/stato_patrimoniale_page.dart';
import 'package:mgmt_template/features/budget/presentation/stress_test_page.dart';
import 'package:mgmt_template/features/comparables/presentation/comparables_page.dart';
import 'package:mgmt_template/features/dashboard/presentation/dashboard_page.dart';
import 'package:mgmt_template/features/data_room/presentation/data_room_finanziario_page.dart';
import 'package:mgmt_template/features/data_room/presentation/data_room_legale_page.dart';
import 'package:mgmt_template/features/data_room/presentation/data_room_mercato_page.dart';
import 'package:mgmt_template/features/data_room/presentation/data_room_page.dart';
import 'package:mgmt_template/features/data_room/presentation/data_room_prodotto_page.dart';
import 'package:mgmt_template/features/data_room/presentation/data_room_team_page.dart';
import 'package:mgmt_template/features/data_room/presentation/data_room_traction_page.dart';
import 'package:mgmt_template/features/deal_cards/presentation/cards_board_wrapper.dart';
import 'package:mgmt_template/features/esg_impact/presentation/esg_impact_page.dart';
import 'package:mgmt_template/features/impostazioni/presentation/impostazioni_page.dart';
import 'package:mgmt_template/features/invita/presentation/invita_page.dart';
import 'package:mgmt_template/features/pitch_deck/presentation/pitch_deck_page.dart';
import 'package:mgmt_template/features/simulatore/presentation/configurazione_deal_page.dart';
import 'package:mgmt_template/features/simulatore/presentation/esporta_confronta_page.dart';
import 'package:mgmt_template/features/simulatore/presentation/le_mie_simulazioni_page.dart';
import 'package:mgmt_template/features/simulatore/presentation/panoramica_deal_page.dart';
import 'package:mgmt_template/features/simulatore/presentation/simulatore_landing_page.dart';

typedef PageBuilder = Widget Function();

/// Maps page keys (from navigation.yaml) to compiled widget builders.
abstract class PageRegistry {
  static Widget? build(String key) => _pages[key]?.call();

  static final Map<String, PageBuilder> _pages = {
    'dashboard': () => const DashboardPage(),
    // Budget
    'business_model': () => const BusinessModelPage(),
    'budget_dashboard': () => const BudgetDashboardPage(),
    'income_statement': () => const ContoEconomicoPage(),
    'balance_sheet': () => const StatoPatrimonialePage(),
    'assumptions': () => const AssunzioniPage(),
    'stress_test': () => const StressTestPage(),
    'milestone_tracker': () => const MilestoneTrackerPage(),
    'fase0': () => const Fase0Page(),
    // Investor Relations
    'pitch_deck': () => const PitchDeckPage(),
    'deal_overview': () => const PanoramicaDealPage(),
    'my_simulations': () => const LeMieSimulazioniPage(),
    'deal_config': () => const ConfigurazioneDealPage(),
    'simulatore_landing': () => const SimulatoreLandingPage(),
    'export_compare': () => const EsportaConfrontaPage(),
    'cards_board': () => const CardsBoardWrapper(),
    // Data Room
    'data_room': () => const DataRoomPage(),
    'data_room_legal': () => const DataRoomLegalePage(),
    'data_room_financial': () => const DataRoomFinanziarioPage(),
    'data_room_team': () => const DataRoomTeamPage(),
    'data_room_product': () => const DataRoomProdottoPage(),
    'data_room_market': () => const DataRoomMercatoPage(),
    'data_room_traction': () => const DataRoomTractionPage(),
    // Other
    'esg_impact': () => const EsgImpactPage(),
    'board_reporting': () => const BoardReportingPage(),
    'comparables': () => const ComparablesPage(),
    'settings': () => const ImpostazioniPage(),
    'invita': () => const InvitaPage(),
  };
}
