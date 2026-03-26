import 'package:mgmt_template/core/config/models/budget_categories_config.dart';
import 'package:mgmt_template/features/budget/models/budget_entry.dart';
import 'package:mgmt_template/features/budget/models/cashflow_entry.dart';

/// Pure computation engine for budget analytics.
/// No DB access — takes data in, returns results out.
class BudgetEngine {
  const BudgetEngine._();

  // ══════════════════════════════════════════
  //  CE AGGREGATIONS
  // ══════════════════════════════════════════

  /// Sum budget amounts for a list of categories in a given month.
  static double sumBudget(
    List<BudgetEntry> entries,
    DateTime month,
    List<String> categories,
  ) {
    return entries
        .where((e) =>
            e.month.year == month.year &&
            e.month.month == month.month &&
            categories.contains(e.category))
        .fold(0.0, (sum, e) => sum + e.budgetAmount);
  }

  /// Sum actual amounts (returns null if no actuals exist for the month).
  static double? sumActual(
    List<BudgetEntry> entries,
    DateTime month,
    List<String> categories,
  ) {
    final relevant = entries.where((e) =>
        e.month.year == month.year &&
        e.month.month == month.month &&
        categories.contains(e.category));
    if (relevant.every((e) => !e.hasActual)) return null;
    return relevant.fold<double>(0, (sum, e) => sum + (e.actualAmount ?? 0));
  }

  /// Calculate monthly P&L summary from entries.
  static MonthlyPnL computeMonthlyPnL(
    List<BudgetEntry> entries,
    DateTime month,
    BudgetCategoriesConfig categories,
  ) {
    final revBudget =
        sumBudget(entries, month, categories.revenueIds);
    final revActual =
        sumActual(entries, month, categories.revenueIds);
    final cogsBudget =
        sumBudget(entries, month, categories.variableCostIds);
    final cogsActual =
        sumActual(entries, month, categories.variableCostIds);
    final opexBudget =
        sumBudget(entries, month, categories.fixedCostIds);
    final opexActual =
        sumActual(entries, month, categories.fixedCostIds);
    final finBudget =
        sumBudget(entries, month, categories.financialIds);
    final finActual =
        sumActual(entries, month, categories.financialIds);
    final taxBudget =
        sumBudget(entries, month, categories.taxIds);
    final taxActual =
        sumActual(entries, month, categories.taxIds);

    return MonthlyPnL(
      month: month,
      revenueBudget: revBudget,
      revenueActual: revActual,
      cogsBudget: cogsBudget,
      cogsActual: cogsActual,
      opexBudget: opexBudget,
      opexActual: opexActual,
      financialBudget: finBudget,
      financialActual: finActual,
      taxBudget: taxBudget,
      taxActual: taxActual,
    );
  }

  /// Compute P&L for all months with data.
  static List<MonthlyPnL> computeAllPnL(
    List<BudgetEntry> entries,
    BudgetCategoriesConfig categories,
  ) {
    final months = <DateTime>{};
    for (final e in entries) {
      months.add(DateTime(e.month.year, e.month.month));
    }
    final sorted = months.toList()..sort();
    return sorted
        .map((m) => computeMonthlyPnL(entries, m, categories))
        .toList();
  }

  // ══════════════════════════════════════════
  //  CASH FLOW
  // ══════════════════════════════════════════

  /// Compute cash trajectory derived directly from P&L (Conto Economico).
  ///
  /// This ensures cash flow is always in sync with budget_entries — no
  /// separate cashflow_entries table needed.
  ///
  /// Operating cash = net income + ammortamenti (non-cash addback).
  /// Investing = CAPEX in M1 only (ammort base 4000 / 60 mesi).
  static List<MonthlyCash> computeCashTrajectoryFromPnL(
    List<MonthlyPnL> pnls,
    List<BudgetEntry> entries,
    double initialCash,
    BudgetCategoriesConfig categories,
  ) {
    // Find the ammortamenti category ID from fixed costs.
    // Convention: the category whose id contains 'ammortamenti'.
    final ammortIds = categories.fixedCosts
        .where((c) => c.id.contains('ammortamenti'))
        .map((c) => c.id)
        .toList();

    var cashStart = initialCash;
    final result = <MonthlyCash>[];

    for (var i = 0; i < pnls.length; i++) {
      final p = pnls[i];
      final ammort = sumBudget(entries, p.month, ammortIds);

      // Operating = net income + ammortamenti addback (non-cash)
      final opBudget = p.netIncomeBudget + ammort;

      // CAPEX in M1 only
      final invBudget = i == 0 ? -4000.0 : 0.0;
      const finBudget = 0.0;
      final netChange = opBudget + invBudget + finBudget;

      // Actual amounts when available
      double? opActual;
      if (p.netIncomeActual != null) {
        final ammortAct = sumActual(entries, p.month, ammortIds);
        opActual = p.netIncomeActual! + (ammortAct ?? ammort);
      }
      final netChangeActual = opActual != null ? opActual + invBudget : null;

      result.add(MonthlyCash(
        month: p.month,
        cashStart: cashStart,
        operatingBudget: opBudget,
        investingBudget: invBudget,
        financingBudget: finBudget,
        netChangeBudget: netChange,
        cashEndBudget: cashStart + netChange,
        operatingActual: opActual,
        investingActual: opActual != null ? invBudget : null,
        financingActual: opActual != null ? finBudget : null,
        netChangeActual: netChangeActual,
        cashEndActual:
            netChangeActual != null ? cashStart + netChangeActual : null,
      ));

      cashStart += netChangeActual ?? netChange;
    }

    return result;
  }

  /// Legacy: compute from cashflow_entries (kept for backward compat).
  static List<MonthlyCash> computeCashTrajectory(
    List<CashFlowEntry> entries,
    double initialCash,
  ) {
    final months = <DateTime>{};
    for (final e in entries) {
      months.add(DateTime(e.month.year, e.month.month));
    }
    final sorted = months.toList()..sort();

    final result = <MonthlyCash>[];
    var cashStart = initialCash;

    for (final m in sorted) {
      final monthEntries = entries.where(
          (e) => e.month.year == m.year && e.month.month == m.month);

      double sectionSum(String section, {bool useActual = false}) {
        return monthEntries
            .where((e) => e.section == section)
            .fold(0.0, (sum, e) =>
                sum + (useActual && e.hasActual ? e.actualAmount! : e.budgetAmount));
      }

      final opBudget = sectionSum(CfSection.operating);
      final invBudget = sectionSum(CfSection.investing);
      final finBudget = sectionSum(CfSection.financing);
      final totalBudget = opBudget + invBudget + finBudget;

      final hasActuals = monthEntries.any((e) => e.hasActual);
      double? opActual, invActual, finActual, totalActual;
      if (hasActuals) {
        opActual = sectionSum(CfSection.operating, useActual: true);
        invActual = sectionSum(CfSection.investing, useActual: true);
        finActual = sectionSum(CfSection.financing, useActual: true);
        totalActual = opActual + invActual + finActual;
      }

      result.add(MonthlyCash(
        month: m,
        cashStart: cashStart,
        operatingBudget: opBudget,
        investingBudget: invBudget,
        financingBudget: finBudget,
        netChangeBudget: totalBudget,
        cashEndBudget: cashStart + totalBudget,
        operatingActual: opActual,
        investingActual: invActual,
        financingActual: finActual,
        netChangeActual: totalActual,
        cashEndActual:
            totalActual != null ? cashStart + totalActual : null,
      ));

      cashStart += totalActual ?? totalBudget;
    }

    return result;
  }

  // ══════════════════════════════════════════
  //  KPI / RUNWAY
  // ══════════════════════════════════════════

  /// Calculate runway in months from current cash and burn rate.
  static double runwayMonths(double currentCash, double monthlyBurn) {
    if (monthlyBurn <= 0) return double.infinity;
    return currentCash / monthlyBurn;
  }

  /// Average burn rate over the last N months (actuals, then budget fallback).
  static double avgBurnRate(List<MonthlyCash> trajectory, {int months = 3}) {
    // Try actuals first
    var relevant = trajectory
        .where((m) => m.netChangeActual != null && m.netChangeActual! < 0)
        .toList();
    if (relevant.isNotEmpty) {
      final recent = relevant.length > months
          ? relevant.sublist(relevant.length - months)
          : relevant;
      return recent.fold(0.0, (sum, m) => sum + m.netChangeActual!.abs()) /
          recent.length;
    }
    // Fall back to budget
    relevant = trajectory.where((m) => m.netChangeBudget < 0).toList();
    if (relevant.isEmpty) return 0;
    final recent = relevant.length > months
        ? relevant.sublist(relevant.length - months)
        : relevant;
    return recent.fold(0.0, (sum, m) => sum + m.netChangeBudget.abs()) /
        recent.length;
  }

  /// Find breakeven month (first month where revenue >= total costs).
  static int? breakEvenMonth(List<MonthlyPnL> pnls) {
    for (var i = 0; i < pnls.length; i++) {
      if (pnls[i].ebitdaBudget >= 0) return i + 1;
    }
    return null;
  }

  /// DSO: Days Sales Outstanding (average collection days for B2B).
  static double dso(double receivables, double revenueB2B, int daysInPeriod) {
    if (revenueB2B <= 0) return 0;
    return receivables / (revenueB2B / daysInPeriod);
  }

  /// DPO: Days Payable Outstanding.
  static double dpo(double payables, double cogs, int daysInPeriod) {
    if (cogs <= 0) return 0;
    return payables / (cogs / daysInPeriod);
  }

  /// Cash Conversion Cycle.
  static double ccc(double dsoVal, double dpoVal) => dsoVal - dpoVal;

  // ══════════════════════════════════════════
  //  STRESS TEST
  // ══════════════════════════════════════════

  /// Run a stress scenario by scaling revenue and computing new runway.
  /// Uses PnL-derived cash trajectory so stress results stay in sync with CE.
  static StressResult stressTest(
    List<BudgetEntry> entries,
    double initialCash,
    BudgetCategoriesConfig categories, {
    double revenueMultiplier = 0.5,
    String label = 'Revenue -50%',
  }) {
    final revenueIds = categories.revenueIds;

    // Scale revenue entries
    final stressed = entries.map((e) {
      if (revenueIds.contains(e.category)) {
        return e.copyWith(budgetAmount: e.budgetAmount * revenueMultiplier);
      }
      return e;
    }).toList();

    final pnls = computeAllPnL(stressed, categories);
    final trajectory =
        computeCashTrajectoryFromPnL(pnls, stressed, initialCash, categories);
    final burnRate = avgBurnRate(trajectory);
    final runway = runwayMonths(
      trajectory.isNotEmpty ? trajectory.last.cashEnd : initialCash,
      burnRate,
    );

    return StressResult(
      label: label,
      revenueMultiplier: revenueMultiplier,
      adjustedBurn: burnRate,
      runwayMonths: runway,
      cashTrajectory: trajectory,
    );
  }
}

// ══════════════════════════════════════════
//  DATA CLASSES
// ══════════════════════════════════════════

class MonthlyPnL {
  const MonthlyPnL({
    required this.month,
    required this.revenueBudget,
    this.revenueActual,
    required this.cogsBudget,
    this.cogsActual,
    required this.opexBudget,
    this.opexActual,
    required this.financialBudget,
    this.financialActual,
    required this.taxBudget,
    this.taxActual,
  });

  final DateTime month;
  final double revenueBudget;
  final double? revenueActual;
  final double cogsBudget;
  final double? cogsActual;
  final double opexBudget;
  final double? opexActual;
  final double financialBudget;
  final double? financialActual;
  final double taxBudget;
  final double? taxActual;

  double get grossProfitBudget => revenueBudget - cogsBudget;
  double? get grossProfitActual =>
      revenueActual != null && cogsActual != null
          ? revenueActual! - cogsActual!
          : null;

  double get grossMarginBudget =>
      revenueBudget > 0 ? grossProfitBudget / revenueBudget * 100 : 0;

  double get ebitdaBudget => grossProfitBudget - opexBudget;
  double? get ebitdaActual =>
      grossProfitActual != null && opexActual != null
          ? grossProfitActual! - opexActual!
          : null;

  double get netIncomeBudget =>
      ebitdaBudget + financialBudget - taxBudget;
  double? get netIncomeActual {
    if (ebitdaActual == null) return null;
    return ebitdaActual! +
        (financialActual ?? financialBudget) -
        (taxActual ?? taxBudget);
  }
}

class MonthlyCash {
  const MonthlyCash({
    required this.month,
    required this.cashStart,
    required this.operatingBudget,
    required this.investingBudget,
    required this.financingBudget,
    required this.netChangeBudget,
    required this.cashEndBudget,
    this.operatingActual,
    this.investingActual,
    this.financingActual,
    this.netChangeActual,
    this.cashEndActual,
  });

  final DateTime month;
  final double cashStart;
  final double operatingBudget;
  final double investingBudget;
  final double financingBudget;
  final double netChangeBudget;
  final double cashEndBudget;
  final double? operatingActual;
  final double? investingActual;
  final double? financingActual;
  final double? netChangeActual;
  final double? cashEndActual;

  double get cashEnd => cashEndActual ?? cashEndBudget;
}

class StressResult {
  const StressResult({
    required this.label,
    required this.revenueMultiplier,
    required this.adjustedBurn,
    required this.runwayMonths,
    required this.cashTrajectory,
  });

  final String label;
  final double revenueMultiplier;
  final double adjustedBurn;
  final double runwayMonths;
  final List<MonthlyCash> cashTrajectory;
}
