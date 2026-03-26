/// A milestone linked to a budget phase.
class BudgetMilestone {
  const BudgetMilestone({
    this.id,
    required this.simulationId,
    required this.phaseNumber,
    required this.description,
    required this.metricKey,
    this.targetValue = 0,
    this.actualValue = 0,
    this.targetDate,
    this.status = MilestoneStatus.notStarted,
  });

  factory BudgetMilestone.fromRow(Map<String, dynamic> row) =>
      BudgetMilestone(
        id: row['id'] as String?,
        simulationId: row['simulation_id'] as String,
        phaseNumber: (row['phase_number'] as num?)?.toInt() ?? 1,
        description: row['description'] as String,
        metricKey: row['metric_key'] as String,
        targetValue: (row['target_value'] as num?)?.toDouble() ?? 0,
        actualValue: (row['actual_value'] as num?)?.toDouble() ?? 0,
        targetDate: row['target_date'] != null
            ? DateTime.parse(row['target_date'] as String)
            : null,
        status: MilestoneStatus.values.firstWhere(
          (e) => e.name == row['status'],
          orElse: () => MilestoneStatus.notStarted,
        ),
      );

  final String? id;
  final String simulationId;
  final int phaseNumber;
  final String description;
  final String metricKey;
  final double targetValue;
  final double actualValue;
  final DateTime? targetDate;
  final MilestoneStatus status;

  double get progress =>
      targetValue > 0 ? (actualValue / targetValue).clamp(0, 1) : 0;
  bool get isAchieved => status == MilestoneStatus.achieved;
  bool get isAtRisk => status == MilestoneStatus.atRisk;

  Map<String, dynamic> toRow() => {
    'simulation_id': simulationId,
    'phase_number': phaseNumber,
    'description': description,
    'metric_key': metricKey,
    'target_value': targetValue,
    'actual_value': actualValue,
    if (targetDate != null)
      'target_date': targetDate!.toIso8601String().split('T').first,
    'status': status.name,
  };
}

enum MilestoneStatus { notStarted, inProgress, achieved, atRisk }

/// Default milestone templates per phase.
abstract final class DefaultMilestones {
  static const phase1 = [
    (desc: '500 utenti paganti', metric: 'paying_users', target: 500.0),
    (desc: '3 contratti corporate', metric: 'corporate_contracts', target: 3.0),
    (desc: 'Team 3 persone', metric: 'team_size', target: 3.0),
    (desc: 'CAC sotto \u20AC35', metric: 'cac', target: 35.0),
    (desc: 'Churn sotto 7%', metric: 'churn_rate', target: 0.07),
  ];

  static const phase2 = [
    (desc: '2.000 utenti paganti', metric: 'paying_users', target: 2000.0),
    (desc: '8 contratti corporate', metric: 'corporate_contracts', target: 8.0),
    (desc: 'Team 5 persone', metric: 'team_size', target: 5.0),
    (desc: 'Revenue \u20AC100K/mese', metric: 'monthly_revenue', target: 100000.0),
    (desc: 'Preparazione seed deck', metric: 'seed_deck_ready', target: 1.0),
  ];

  static const phase3 = [
    (desc: '5.000 utenti paganti', metric: 'paying_users', target: 5000.0),
    (desc: '15 contratti corporate', metric: 'corporate_contracts', target: 15.0),
    (desc: 'Seed round chiuso', metric: 'seed_closed', target: 1.0),
    (desc: 'Breakeven operativo in vista', metric: 'near_breakeven', target: 1.0),
  ];
}
