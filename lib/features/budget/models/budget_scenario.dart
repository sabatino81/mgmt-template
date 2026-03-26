/// A toggleable budget scenario (base plan or expansion module).
class BudgetScenario {
  const BudgetScenario({
    this.id,
    required this.simulationId,
    required this.name,
    required this.description,
    this.isBase = false,
    this.isActive = true,
    this.sortOrder = 0,
  });

  factory BudgetScenario.fromRow(Map<String, dynamic> row) => BudgetScenario(
        id: row['id'] as String?,
        simulationId: row['simulation_id'] as String,
        name: row['name'] as String,
        description: row['description'] as String,
        isBase: row['is_base'] as bool? ?? false,
        isActive: row['is_active'] as bool? ?? true,
        sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
      );

  final String? id;
  final String simulationId;
  final String name;
  final String description;
  final bool isBase;
  final bool isActive;
  final int sortOrder;

  Map<String, dynamic> toRow() => {
        'simulation_id': simulationId,
        'name': name,
        'description': description,
        'is_base': isBase,
        'is_active': isActive,
        'sort_order': sortOrder,
      };

  BudgetScenario copyWith({
    String? id,
    String? simulationId,
    String? name,
    String? description,
    bool? isBase,
    bool? isActive,
    int? sortOrder,
  }) =>
      BudgetScenario(
        id: id ?? this.id,
        simulationId: simulationId ?? this.simulationId,
        name: name ?? this.name,
        description: description ?? this.description,
        isBase: isBase ?? this.isBase,
        isActive: isActive ?? this.isActive,
        sortOrder: sortOrder ?? this.sortOrder,
      );
}

/// A single line item within a scenario (cost or revenue, monthly).
class ScenarioItem {
  const ScenarioItem({
    this.id,
    required this.scenarioId,
    required this.type,
    required this.category,
    required this.description,
    required this.monthlyAmount,
    this.startMonth = 1,
    this.endMonth = 18,
    this.growthRate = 0,
    this.sortOrder = 0,
  });

  factory ScenarioItem.fromRow(Map<String, dynamic> row) => ScenarioItem(
        id: row['id'] as String?,
        scenarioId: row['scenario_id'] as String,
        type: row['type'] as String,
        category: row['category'] as String,
        description: row['description'] as String,
        monthlyAmount: (row['monthly_amount'] as num).toDouble(),
        startMonth: (row['start_month'] as num?)?.toInt() ?? 1,
        endMonth: (row['end_month'] as num?)?.toInt() ?? 18,
        growthRate: (row['growth_rate'] as num?)?.toDouble() ?? 0,
        sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
      );

  final String? id;
  final String scenarioId;
  final String type; // 'revenue', 'cogs', 'fixed_cost'
  final String category;
  final String description;
  final double monthlyAmount;
  final int startMonth; // M1..M18
  final int endMonth;
  final double growthRate; // monthly % growth (e.g. 0.15 = 15%)
  final int sortOrder;

  Map<String, dynamic> toRow() => {
        'scenario_id': scenarioId,
        'type': type,
        'category': category,
        'description': description,
        'monthly_amount': monthlyAmount,
        'start_month': startMonth,
        'end_month': endMonth,
        'growth_rate': growthRate,
        'sort_order': sortOrder,
      };

  /// Compute actual amount for a given month index (1-based).
  double amountForMonth(int monthIndex) {
    if (monthIndex < startMonth || monthIndex > endMonth) return 0;
    final elapsed = monthIndex - startMonth;
    if (growthRate == 0) return monthlyAmount;
    return monthlyAmount * _pow(1 + growthRate, elapsed);
  }

  static double _pow(double base, int exp) {
    var result = 1.0;
    for (var i = 0; i < exp; i++) {
      result *= base;
    }
    return result;
  }
}

abstract final class ScenarioItemType {
  static const revenue = 'revenue';
  static const cogs = 'cogs';
  static const fixedCost = 'fixed_cost';
}
