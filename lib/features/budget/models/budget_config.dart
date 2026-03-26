/// Configuration for a deal's budget (one per simulation).
class BudgetConfig {
  BudgetConfig({
    this.id,
    required this.simulationId,
    this.phase = BudgetPhase.preRound,
    this.closingDate,
    this.initialCash = 500000,
    this.fiscalYearStart,
    this.burnRateAlertThreshold = 1.2,
    this.runwayAlertMonths = 9,
    this.runwayCriticalMonths = 6,
    this.churnAlertThreshold = 0.08,
    this.createdAt,
    this.updatedAt,
  });

  factory BudgetConfig.fromRow(Map<String, dynamic> row) => BudgetConfig(
    id: row['id'] as String?,
    simulationId: row['simulation_id'] as String,
    phase: BudgetPhase.values.firstWhere(
      (e) => e.name == row['phase'],
      orElse: () => BudgetPhase.preRound,
    ),
    closingDate: row['closing_date'] != null
        ? DateTime.parse(row['closing_date'] as String)
        : null,
    initialCash: (row['initial_cash'] as num?)?.toDouble() ?? 500000,
    fiscalYearStart: row['fiscal_year_start'] != null
        ? DateTime.parse(row['fiscal_year_start'] as String)
        : null,
    burnRateAlertThreshold:
        (row['burn_rate_alert_threshold'] as num?)?.toDouble() ?? 1.2,
    runwayAlertMonths: (row['runway_alert_months'] as num?)?.toInt() ?? 9,
    runwayCriticalMonths:
        (row['runway_critical_months'] as num?)?.toInt() ?? 6,
    churnAlertThreshold:
        (row['churn_alert_threshold'] as num?)?.toDouble() ?? 0.08,
    createdAt: row['created_at'] != null
        ? DateTime.parse(row['created_at'] as String)
        : null,
    updatedAt: row['updated_at'] != null
        ? DateTime.parse(row['updated_at'] as String)
        : null,
  );

  final String? id;
  final String simulationId;
  BudgetPhase phase;
  DateTime? closingDate;
  double initialCash;
  DateTime? fiscalYearStart;
  double burnRateAlertThreshold;
  int runwayAlertMonths;
  int runwayCriticalMonths;
  double churnAlertThreshold;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get hasClosing => closingDate != null;

  Map<String, dynamic> toRow() => {
    'simulation_id': simulationId,
    'phase': phase.name,
    if (closingDate != null) 'closing_date': closingDate!.toIso8601String(),
    'initial_cash': initialCash,
    if (fiscalYearStart != null)
      'fiscal_year_start': fiscalYearStart!.toIso8601String(),
    'burn_rate_alert_threshold': burnRateAlertThreshold,
    'runway_alert_months': runwayAlertMonths,
    'runway_critical_months': runwayCriticalMonths,
    'churn_alert_threshold': churnAlertThreshold,
  };
}

enum BudgetPhase { preRound, postRound }
