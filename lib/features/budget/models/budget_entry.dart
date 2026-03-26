/// A single budget line item for one month.
///
/// Represents both budget (planned) and actual amounts for a specific
/// category/subcategory in the Conto Economico.
class BudgetEntry {
  const BudgetEntry({
    this.id,
    required this.simulationId,
    required this.month,
    required this.category,
    this.subcategory,
    this.budgetAmount = 0,
    this.actualAmount,
    this.notes,
    this.ceCode,
    this.phase = 'post_round',
  });

  factory BudgetEntry.fromRow(Map<String, dynamic> row) => BudgetEntry(
    id: row['id'] as String?,
    simulationId: row['simulation_id'] as String,
    month: DateTime.parse(row['month'] as String),
    category: row['category'] as String,
    subcategory: row['subcategory'] as String?,
    budgetAmount: (row['budget_amount'] as num?)?.toDouble() ?? 0,
    actualAmount: (row['actual_amount'] as num?)?.toDouble(),
    notes: row['notes'] as String?,
    ceCode: row['ce_code'] as String?,
    phase: row['phase'] as String? ?? 'post_round',
  );

  final String? id;
  final String simulationId;
  final DateTime month;
  final String category;
  final String? subcategory;
  final double budgetAmount;
  final double? actualAmount;
  final String? notes;
  final String? ceCode;
  final String phase;

  bool get hasActual => actualAmount != null;
  double get variance => hasActual ? actualAmount! - budgetAmount : 0;
  double get variancePercent =>
      hasActual && budgetAmount != 0 ? variance / budgetAmount * 100 : 0;
  bool get isOverBudget => hasActual && actualAmount! > budgetAmount;
  bool get isSignificantVariance => variancePercent.abs() > 15;

  Map<String, dynamic> toRow() => {
    'simulation_id': simulationId,
    'month': '${month.year}-${month.month.toString().padLeft(2, '0')}-01',
    'category': category,
    if (subcategory != null) 'subcategory': subcategory,
    'budget_amount': budgetAmount,
    if (actualAmount != null) 'actual_amount': actualAmount,
    if (notes != null) 'notes': notes,
    if (ceCode != null) 'ce_code': ceCode,
    'phase': phase,
  };

  BudgetEntry copyWith({
    double? budgetAmount,
    double? actualAmount,
    String? notes,
  }) => BudgetEntry(
    id: id,
    simulationId: simulationId,
    month: month,
    category: category,
    subcategory: subcategory,
    budgetAmount: budgetAmount ?? this.budgetAmount,
    actualAmount: actualAmount ?? this.actualAmount,
    notes: notes ?? this.notes,
    ceCode: ceCode,
    phase: phase,
  );
}
