/// An assumption backing a budget line, with optional benchmark.
class BudgetAssumption {
  const BudgetAssumption({
    this.id,
    required this.simulationId,
    required this.assumptionType,
    required this.key,
    required this.value,
    this.unit,
    this.benchmarkValue,
    this.benchmarkSource,
    this.dataRoomLink,
    this.notes,
    this.confidence,
  });

  factory BudgetAssumption.fromRow(Map<String, dynamic> row) =>
      BudgetAssumption(
        id: row['id'] as String?,
        simulationId: row['simulation_id'] as String,
        assumptionType: row['assumption_type'] as String,
        key: row['key'] as String,
        value: (row['value'] as num?)?.toDouble() ?? 0,
        unit: row['unit'] as String?,
        benchmarkValue: (row['benchmark_value'] as num?)?.toDouble(),
        benchmarkSource: row['benchmark_source'] as String?,
        dataRoomLink: row['data_room_link'] as String?,
        notes: row['notes'] as String?,
        confidence: row['confidence'] as String?,
      );

  final String? id;
  final String simulationId;
  final String assumptionType;
  final String key;
  final double value;
  final String? unit;
  final double? benchmarkValue;
  final String? benchmarkSource;
  final String? dataRoomLink;
  final String? notes;
  final String? confidence;

  bool get hasBenchmark => benchmarkValue != null;
  double get benchmarkDelta =>
      hasBenchmark ? value - benchmarkValue! : 0;
  double get benchmarkDeltaPercent =>
      hasBenchmark && benchmarkValue! != 0
          ? benchmarkDelta / benchmarkValue! * 100
          : 0;

  Map<String, dynamic> toRow() => {
    'simulation_id': simulationId,
    'assumption_type': assumptionType,
    'key': key,
    'value': value,
    if (unit != null) 'unit': unit,
    if (benchmarkValue != null) 'benchmark_value': benchmarkValue,
    if (benchmarkSource != null) 'benchmark_source': benchmarkSource,
    if (dataRoomLink != null) 'data_room_link': dataRoomLink,
    if (notes != null) 'notes': notes,
    if (confidence != null) 'confidence': confidence,
  };
}

/// Assumption types.
abstract final class AssumptionType {
  static const revenue = 'revenue';
  static const cost = 'cost';
  static const funnel = 'funnel';
  static const churn = 'churn';
  static const unitEconomics = 'unit_economics';
}
