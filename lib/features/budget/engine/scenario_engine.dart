import 'package:mgmt_template/features/budget/models/budget_scenario.dart';
import 'package:mgmt_template/features/budget/models/fase0_entry.dart';

/// Pure computation engine for Fase 0 + Scenario-based budget projections.
/// No DB access — takes data in, returns results out.
class ScenarioEngine {
  const ScenarioEngine._();

  /// Compute 18-month projection from active scenarios.
  static MonthlyProjection computeProjection({
    required List<BudgetScenario> scenarios,
    required Map<String, List<ScenarioItem>> itemsByScenario,
    int months = 18,
  }) {
    final activeScenarios =
        scenarios.where((s) => s.isActive || s.isBase).toList();

    final rows = <ProjectionRow>[];

    for (var m = 1; m <= months; m++) {
      var revenue = 0.0;
      var cogs = 0.0;
      var fixedCosts = 0.0;

      for (final scenario in activeScenarios) {
        final items = itemsByScenario[scenario.id] ?? [];
        for (final item in items) {
          final amt = item.amountForMonth(m);
          switch (item.type) {
            case ScenarioItemType.revenue:
              revenue += amt;
            case ScenarioItemType.cogs:
              cogs += amt;
            case ScenarioItemType.fixedCost:
              fixedCosts += amt;
          }
        }
      }

      final grossProfit = revenue - cogs;
      final ebitda = grossProfit - fixedCosts;

      rows.add(ProjectionRow(
        month: m,
        revenue: revenue,
        cogs: cogs,
        grossProfit: grossProfit,
        fixedCosts: fixedCosts,
        ebitda: ebitda,
      ));
    }

    return MonthlyProjection(rows: rows);
  }

  /// Compute the total investment requirement (fabbisogno).
  /// = Fase 0 sunk costs + cumulative negative EBITDA months
  static FabbisognoResult computeFabbisogno({
    required List<Fase0Entry> fase0Entries,
    required MonthlyProjection projection,
    double bufferMultiplier = 1.2,
  }) {
    final fase0Total =
        fase0Entries.fold(0.0, (sum, e) => sum + e.amount);

    // Sum of negative EBITDA months = operational cash needed
    var cumulativeCash = 0.0;
    var maxDeficit = 0.0;
    int? breakEvenMonth;

    for (final row in projection.rows) {
      cumulativeCash += row.ebitda;
      if (cumulativeCash < maxDeficit) {
        maxDeficit = cumulativeCash;
      }
      if (breakEvenMonth == null && row.ebitda >= 0) {
        breakEvenMonth = row.month;
      }
    }

    final operationalNeed = maxDeficit.abs();
    final totalNeed = fase0Total + operationalNeed;
    final withBuffer = totalNeed * bufferMultiplier;

    return FabbisognoResult(
      fase0Total: fase0Total,
      operationalNeed: operationalNeed,
      totalNeed: totalNeed,
      withBuffer: withBuffer,
      breakEvenMonth: breakEvenMonth,
      maxDeficit: maxDeficit,
    );
  }

  /// Compute cash runway given initial investment and projection.
  static List<CashRunwayPoint> computeRunway({
    required double initialCash,
    required MonthlyProjection projection,
  }) {
    final points = <CashRunwayPoint>[];
    var cash = initialCash;

    for (final row in projection.rows) {
      cash += row.ebitda;
      points.add(CashRunwayPoint(
        month: row.month,
        cashBalance: cash,
        monthlyBurn: row.ebitda < 0 ? row.ebitda.abs() : 0,
      ));
    }

    return points;
  }

  /// Compute scenario-by-scenario contribution summary.
  static List<ScenarioContribution> computeContributions({
    required List<BudgetScenario> scenarios,
    required Map<String, List<ScenarioItem>> itemsByScenario,
    int months = 18,
  }) {
    final results = <ScenarioContribution>[];

    for (final scenario in scenarios) {
      final items = itemsByScenario[scenario.id] ?? [];
      var totalRevenue = 0.0;
      var totalCosts = 0.0;

      for (var m = 1; m <= months; m++) {
        for (final item in items) {
          final amt = item.amountForMonth(m);
          if (item.type == ScenarioItemType.revenue) {
            totalRevenue += amt;
          } else {
            totalCosts += amt;
          }
        }
      }

      results.add(ScenarioContribution(
        scenarioId: scenario.id!,
        scenarioName: scenario.name,
        isBase: scenario.isBase,
        isActive: scenario.isActive,
        totalRevenue18m: totalRevenue,
        totalCosts18m: totalCosts,
        netImpact18m: totalRevenue - totalCosts,
      ));
    }

    return results;
  }
}

// ══════════════════════════════════════════
//  DATA CLASSES
// ══════════════════════════════════════════

class ProjectionRow {
  const ProjectionRow({
    required this.month,
    required this.revenue,
    required this.cogs,
    required this.grossProfit,
    required this.fixedCosts,
    required this.ebitda,
  });

  final int month; // 1-based
  final double revenue;
  final double cogs;
  final double grossProfit;
  final double fixedCosts;
  final double ebitda;

  double get grossMargin => revenue > 0 ? grossProfit / revenue * 100 : 0;
}

class MonthlyProjection {
  const MonthlyProjection({required this.rows});

  final List<ProjectionRow> rows;

  double get totalRevenue =>
      rows.fold(0.0, (sum, r) => sum + r.revenue);
  double get totalCosts =>
      rows.fold(0.0, (sum, r) => sum + r.cogs + r.fixedCosts);
  double get totalEbitda =>
      rows.fold(0.0, (sum, r) => sum + r.ebitda);
}

class FabbisognoResult {
  const FabbisognoResult({
    required this.fase0Total,
    required this.operationalNeed,
    required this.totalNeed,
    required this.withBuffer,
    this.breakEvenMonth,
    required this.maxDeficit,
  });

  final double fase0Total;
  final double operationalNeed;
  final double totalNeed;
  final double withBuffer;
  final int? breakEvenMonth;
  final double maxDeficit;
}

class CashRunwayPoint {
  const CashRunwayPoint({
    required this.month,
    required this.cashBalance,
    required this.monthlyBurn,
  });

  final int month;
  final double cashBalance;
  final double monthlyBurn;
}

class ScenarioContribution {
  const ScenarioContribution({
    required this.scenarioId,
    required this.scenarioName,
    required this.isBase,
    required this.isActive,
    required this.totalRevenue18m,
    required this.totalCosts18m,
    required this.netImpact18m,
  });

  final String scenarioId;
  final String scenarioName;
  final bool isBase;
  final bool isActive;
  final double totalRevenue18m;
  final double totalCosts18m;
  final double netImpact18m;
}
