import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:mgmt_template/core/config/config_providers.dart';
import 'package:mgmt_template/features/budget/data/budget_repository.dart';
import 'package:mgmt_template/features/budget/engine/budget_engine.dart';
import 'package:mgmt_template/features/budget/engine/scenario_engine.dart';
import 'package:mgmt_template/features/budget/models/budget_config.dart';
import 'package:mgmt_template/features/budget/models/budget_entry.dart';
import 'package:mgmt_template/features/budget/models/growth_metrics.dart';
import 'package:mgmt_template/features/budget/models/budget_scenario.dart';
import 'package:mgmt_template/features/budget/models/cashflow_entry.dart';
import 'package:mgmt_template/features/budget/models/balance_sheet.dart';
import 'package:mgmt_template/features/budget/models/budget_assumption.dart';
import 'package:mgmt_template/features/budget/models/budget_milestone.dart';
import 'package:mgmt_template/features/budget/models/fase0_entry.dart';

// ══════════════════════════════════════════
//  COMPANY ID (from config)
// ══════════════════════════════════════════

/// Company budget ID — reads from company config.
final companyBudgetIdProvider = Provider<String>((ref) {
  return ref.watch(companyConfigProvider).id;
});

// ══════════════════════════════════════════
//  REPOSITORY
// ══════════════════════════════════════════

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepository(Supabase.instance.client);
});

// ══════════════════════════════════════════
//  UI STATE
// ══════════════════════════════════════════

enum CeViewMode { gestionale, civilistica }
enum BudgetTimeView { mensile, trimestrale }

/// Which budget view phase is selected: preRound, postRound, or null (all).
class BudgetPhaseFilterNotifier extends Notifier<BudgetPhase?> {
  @override
  BudgetPhase? build() => null;
  // ignore: use_setters_to_change_properties
  void set(BudgetPhase? value) => state = value;
}

final budgetPhaseFilterProvider =
    NotifierProvider<BudgetPhaseFilterNotifier, BudgetPhase?>(
  BudgetPhaseFilterNotifier.new,
);

/// CE view mode: gestionale or civilistica.
class CeViewModeNotifier extends Notifier<CeViewMode> {
  @override
  CeViewMode build() => CeViewMode.gestionale;
  // ignore: use_setters_to_change_properties
  void set(CeViewMode mode) => state = mode;
  void toggle() => state = state == CeViewMode.gestionale
      ? CeViewMode.civilistica
      : CeViewMode.gestionale;
}

final ceViewModeProvider =
    NotifierProvider<CeViewModeNotifier, CeViewMode>(CeViewModeNotifier.new);

/// Override for initial cash — when user edits M0 in Cash Flow page.
class InitialCashOverrideNotifier extends Notifier<double?> {
  @override
  double? build() => null;
  // ignore: use_setters_to_change_properties
  void set(double? value) => state = value;
}

final initialCashOverrideProvider =
    NotifierProvider<InitialCashOverrideNotifier, double?>(
  InitialCashOverrideNotifier.new,
);

/// Mensile vs Trimestrale toggle (shared CE + Cash Flow).
class BudgetTimeViewNotifier extends Notifier<BudgetTimeView> {
  @override
  BudgetTimeView build() => BudgetTimeView.mensile;
  // ignore: use_setters_to_change_properties
  void set(BudgetTimeView v) => state = v;
  void toggle() => state = state == BudgetTimeView.mensile
      ? BudgetTimeView.trimestrale
      : BudgetTimeView.mensile;
}

final budgetTimeViewProvider =
    NotifierProvider<BudgetTimeViewNotifier, BudgetTimeView>(
  BudgetTimeViewNotifier.new,
);

// ══════════════════════════════════════════
//  CONFIG
// ══════════════════════════════════════════

final budgetConfigProvider =
    FutureProvider.family<BudgetConfig?, String>((ref, simulationId) async {
  final repo = ref.watch(budgetRepositoryProvider);
  return repo.getConfig(simulationId);
});

// ══════════════════════════════════════════
//  GROWTH METRICS (driver table)
// ══════════════════════════════════════════

final growthMetricsProvider =
    FutureProvider.family<List<GrowthMetrics>, String>(
        (ref, simulationId) async {
  final repo = ref.watch(budgetRepositoryProvider);
  return repo.getGrowthMetrics(simulationId);
});

// ══════════════════════════════════════════
//  BUDGET ENTRIES (CE)
// ══════════════════════════════════════════

final budgetEntriesProvider =
    FutureProvider.family<List<BudgetEntry>, String>(
        (ref, simulationId) async {
  final repo = ref.watch(budgetRepositoryProvider);
  final phase = ref.watch(budgetPhaseFilterProvider);
  return repo.getEntries(simulationId, phase: phase?.name);
});

// ══════════════════════════════════════════
//  CASH FLOW ENTRIES
// ══════════════════════════════════════════

final cashFlowEntriesProvider =
    FutureProvider.family<List<CashFlowEntry>, String>(
        (ref, simulationId) async {
  final repo = ref.watch(budgetRepositoryProvider);
  final phase = ref.watch(budgetPhaseFilterProvider);
  return repo.getCashFlowEntries(simulationId, phase: phase?.name);
});

// ══════════════════════════════════════════
//  BALANCE SHEETS
// ══════════════════════════════════════════

final balanceSheetsProvider =
    FutureProvider.family<List<BalanceSheetSnapshot>, String>(
        (ref, simulationId) async {
  final repo = ref.watch(budgetRepositoryProvider);
  return repo.getBalanceSheets(simulationId);
});

// ══════════════════════════════════════════
//  ASSUMPTIONS
// ══════════════════════════════════════════

final budgetAssumptionsProvider =
    FutureProvider.family<List<BudgetAssumption>, String>(
        (ref, simulationId) async {
  final repo = ref.watch(budgetRepositoryProvider);
  return repo.getAssumptions(simulationId);
});

// ══════════════════════════════════════════
//  MILESTONES
// ══════════════════════════════════════════

final budgetMilestonesProvider =
    FutureProvider.family<List<BudgetMilestone>, String>(
        (ref, simulationId) async {
  final repo = ref.watch(budgetRepositoryProvider);
  return repo.getMilestones(simulationId);
});

// ══════════════════════════════════════════
//  COMPUTED: P&L
// ══════════════════════════════════════════

final monthlyPnLProvider =
    Provider.family<List<MonthlyPnL>, String>((ref, simulationId) {
  final entriesAsync = ref.watch(budgetEntriesProvider(simulationId));
  final categories = ref.watch(budgetCategoriesProvider);
  return entriesAsync.whenOrNull(
        data: (entries) => BudgetEngine.computeAllPnL(entries, categories),
      ) ??
      [];
});

// ══════════════════════════════════════════
//  COMPUTED: CASH TRAJECTORY
// ══════════════════════════════════════════

/// Cash trajectory derived from P&L — always in sync with budget_entries.
final cashTrajectoryProvider =
    Provider.family<List<MonthlyCash>, String>((ref, simulationId) {
  final pnls = ref.watch(monthlyPnLProvider(simulationId));
  final entriesAsync = ref.watch(budgetEntriesProvider(simulationId));
  final configAsync = ref.watch(budgetConfigProvider(simulationId));
  final companyConfig = ref.watch(companyConfigProvider);
  final categories = ref.watch(budgetCategoriesProvider);
  final override = ref.watch(initialCashOverrideProvider);
  final initialCash = override ??
      configAsync.whenOrNull(data: (c) => c?.initialCash) ??
      companyConfig.initialCash;
  final entries = entriesAsync.whenOrNull(data: (d) => d) ?? [];
  if (pnls.isEmpty) return [];
  return BudgetEngine.computeCashTrajectoryFromPnL(
      pnls, entries, initialCash, categories);
});

// ══════════════════════════════════════════
//  COMPUTED: RUNWAY & BURN
// ══════════════════════════════════════════

final burnRateProvider =
    Provider.family<double, String>((ref, simulationId) {
  final trajectory = ref.watch(cashTrajectoryProvider(simulationId));
  return BudgetEngine.avgBurnRate(trajectory);
});

final runwayProvider =
    Provider.family<double, String>((ref, simulationId) {
  final trajectory = ref.watch(cashTrajectoryProvider(simulationId));
  final burn = ref.watch(burnRateProvider(simulationId));
  final currentCash =
      trajectory.isNotEmpty ? trajectory.last.cashEnd : 500000.0;
  return BudgetEngine.runwayMonths(currentCash, burn);
});

final breakEvenBudgetMonthProvider =
    Provider.family<int?, String>((ref, simulationId) {
  final pnls = ref.watch(monthlyPnLProvider(simulationId));
  return BudgetEngine.breakEvenMonth(pnls);
});

// ══════════════════════════════════════════
//  COMPUTED: DASHBOARD KPI
// ══════════════════════════════════════════

final budgetDashboardKpiProvider =
    Provider.family<BudgetDashboardKpi, String>((ref, simulationId) {
  final pnls = ref.watch(monthlyPnLProvider(simulationId));
  final trajectory = ref.watch(cashTrajectoryProvider(simulationId));
  final burn = ref.watch(burnRateProvider(simulationId));
  final runway = ref.watch(runwayProvider(simulationId));

  if (pnls.isEmpty) {
    return BudgetDashboardKpi.empty();
  }

  final current = pnls.last;
  final previous = pnls.length > 1 ? pnls[pnls.length - 2] : null;
  final currentCash =
      trajectory.isNotEmpty ? trajectory.last.cashEnd : 0.0;

  return BudgetDashboardKpi(
    mrr: current.revenueActual ?? current.revenueBudget,
    mrrPrev: previous?.revenueActual ?? previous?.revenueBudget,
    mrrBudget: current.revenueBudget,
    totalRevenue: current.revenueActual ?? current.revenueBudget,
    totalCosts: (current.cogsActual ?? current.cogsBudget) +
        (current.opexActual ?? current.opexBudget),
    totalCostsBudget: current.cogsBudget + current.opexBudget,
    ebitda: current.ebitdaActual ?? current.ebitdaBudget,
    ebitdaBudget: current.ebitdaBudget,
    cashBurn: burn,
    currentCash: currentCash,
    runwayMonths: runway,
  );
});

/// Dashboard KPI data class.
class BudgetDashboardKpi {
  const BudgetDashboardKpi({
    required this.mrr,
    this.mrrPrev,
    required this.mrrBudget,
    required this.totalRevenue,
    required this.totalCosts,
    required this.totalCostsBudget,
    required this.ebitda,
    required this.ebitdaBudget,
    required this.cashBurn,
    required this.currentCash,
    required this.runwayMonths,
  });

  factory BudgetDashboardKpi.empty() => const BudgetDashboardKpi(
    mrr: 0,
    mrrBudget: 0,
    totalRevenue: 0,
    totalCosts: 0,
    totalCostsBudget: 0,
    ebitda: 0,
    ebitdaBudget: 0,
    cashBurn: 0,
    currentCash: 0,
    runwayMonths: 0,
  );

  final double mrr;
  final double? mrrPrev;
  final double mrrBudget;
  final double totalRevenue;
  final double totalCosts;
  final double totalCostsBudget;
  final double ebitda;
  final double ebitdaBudget;
  final double cashBurn;
  final double currentCash;
  final double runwayMonths;

  double get arr => mrr * 12;
  double get mrrDelta =>
      mrrPrev != null && mrrPrev! > 0
          ? (mrr - mrrPrev!) / mrrPrev! * 100
          : 0;
  double get revenueDeltaVsBudget =>
      mrrBudget > 0 ? (mrr - mrrBudget) / mrrBudget * 100 : 0;
  double get costsDeltaVsBudget => totalCostsBudget > 0
      ? (totalCosts - totalCostsBudget) / totalCostsBudget * 100
      : 0;
  double get ebitdaDeltaVsBudget => ebitdaBudget != 0
      ? (ebitda - ebitdaBudget) / ebitdaBudget.abs() * 100
      : 0;

  String get runwayStatus {
    if (runwayMonths > 12) return 'green';
    if (runwayMonths > 6) return 'yellow';
    return 'red';
  }
}

// ══════════════════════════════════════════
//  FASE 0
// ══════════════════════════════════════════

final fase0EntriesProvider =
    FutureProvider.family<List<Fase0Entry>, String>(
        (ref, simulationId) async {
  final repo = ref.watch(budgetRepositoryProvider);
  return repo.getFase0Entries(simulationId);
});

final fase0TotalProvider =
    Provider.family<double, String>((ref, simulationId) {
  final entries = ref.watch(fase0EntriesProvider(simulationId));
  return entries.whenOrNull(
        data: (list) => list.fold<double>(0.0, (sum, e) => sum + e.amount),
      ) ??
      0;
});

// ══════════════════════════════════════════
//  SCENARIOS
// ══════════════════════════════════════════

final budgetScenariosProvider =
    FutureProvider.family<List<BudgetScenario>, String>(
        (ref, simulationId) async {
  final repo = ref.watch(budgetRepositoryProvider);
  return repo.getScenarios(simulationId);
});

final scenarioItemsProvider =
    FutureProvider.family<Map<String, List<ScenarioItem>>, String>(
        (ref, simulationId) async {
  final repo = ref.watch(budgetRepositoryProvider);
  final scenariosAsync = ref.watch(budgetScenariosProvider(simulationId));
  final scenarios = scenariosAsync.whenOrNull(data: (s) => s) ?? [];
  final ids = scenarios.map((s) => s.id!).toList();
  return repo.getAllScenarioItems(ids);
});

// ══════════════════════════════════════════
//  COMPUTED: PROJECTION
// ══════════════════════════════════════════

final scenarioProjectionProvider =
    Provider.family<MonthlyProjection?, String>((ref, simulationId) {
  final scenariosAsync = ref.watch(budgetScenariosProvider(simulationId));
  final itemsAsync = ref.watch(scenarioItemsProvider(simulationId));

  final scenarios = scenariosAsync.whenOrNull(data: (s) => s);
  final items = itemsAsync.whenOrNull(data: (i) => i);

  if (scenarios == null || items == null) return null;

  return ScenarioEngine.computeProjection(
    scenarios: scenarios,
    itemsByScenario: items,
  );
});

final fabbisognoProvider =
    Provider.family<FabbisognoResult?, String>((ref, simulationId) {
  final projection = ref.watch(scenarioProjectionProvider(simulationId));
  final fase0Async = ref.watch(fase0EntriesProvider(simulationId));
  final fase0 = fase0Async.whenOrNull(data: (e) => e);

  if (projection == null || fase0 == null) return null;

  return ScenarioEngine.computeFabbisogno(
    fase0Entries: fase0,
    projection: projection,
  );
});

final scenarioContributionsProvider =
    Provider.family<List<ScenarioContribution>, String>(
        (ref, simulationId) {
  final scenariosAsync = ref.watch(budgetScenariosProvider(simulationId));
  final itemsAsync = ref.watch(scenarioItemsProvider(simulationId));

  final scenarios = scenariosAsync.whenOrNull(data: (s) => s);
  final items = itemsAsync.whenOrNull(data: (i) => i);

  if (scenarios == null || items == null) return [];

  return ScenarioEngine.computeContributions(
    scenarios: scenarios,
    itemsByScenario: items,
  );
});

// ══════════════════════════════════════════
//  STRESS TEST
// ══════════════════════════════════════════

final stressTestProvider =
    Provider.family<List<StressResult>, String>((ref, simulationId) {
  final entriesAsync = ref.watch(budgetEntriesProvider(simulationId));
  final configAsync = ref.watch(budgetConfigProvider(simulationId));
  final companyConfig = ref.watch(companyConfigProvider);
  final categories = ref.watch(budgetCategoriesProvider);

  final entries = entriesAsync.whenOrNull(data: (d) => d) ?? [];
  final initialCash =
      configAsync.whenOrNull(data: (c) => c?.initialCash) ??
      companyConfig.initialCash;

  if (entries.isEmpty) return [];

  return [
    BudgetEngine.stressTest(entries, initialCash, categories,
        revenueMultiplier: 1.0, label: 'Caso Base'),
    BudgetEngine.stressTest(entries, initialCash, categories,
        revenueMultiplier: 0.5, label: 'Revenue -50%'),
    BudgetEngine.stressTest(entries, initialCash, categories,
        revenueMultiplier: 0.7, label: 'Revenue -30%'),
  ];
});
