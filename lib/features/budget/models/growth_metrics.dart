/// A single row of growth driver metrics for one month.
///
/// Feeds into the CE: subscribers → canone revenue,
/// vasetti → lavorazioni revenue + COGS.
class GrowthMetrics {
  const GrowthMetrics({
    this.id,
    required this.simulationId,
    required this.month,
    this.b2bNew = 0,
    this.b2bChurn = 0,
    this.b2bNet = 0,
    this.b2cNew = 0,
    this.b2cChurn = 0,
    this.b2cNet = 0,
    this.totalSubs = 0,
    this.slotMultiplier = 1.0,
    this.totalSlots = 0,
    this.hectares = 0,
    this.matureSlots = 0,
    this.vasettiPerSlot = 0,
    this.totalVasetti = 0,
    this.phase = 'pre_launch',
  });

  factory GrowthMetrics.fromRow(Map<String, dynamic> row) => GrowthMetrics(
        id: row['id'] as String?,
        simulationId: row['simulation_id'] as String,
        month: DateTime.parse(row['month'] as String),
        b2bNew: (row['b2b_new'] as num?)?.toInt() ?? 0,
        b2bChurn: (row['b2b_churn'] as num?)?.toInt() ?? 0,
        b2bNet: (row['b2b_net'] as num?)?.toInt() ?? 0,
        b2cNew: (row['b2c_new'] as num?)?.toInt() ?? 0,
        b2cChurn: (row['b2c_churn'] as num?)?.toInt() ?? 0,
        b2cNet: (row['b2c_net'] as num?)?.toInt() ?? 0,
        totalSubs: (row['total_subs'] as num?)?.toInt() ?? 0,
        slotMultiplier: (row['slot_multiplier'] as num?)?.toDouble() ?? 1.0,
        totalSlots: (row['total_slots'] as num?)?.toInt() ?? 0,
        hectares: (row['hectares'] as num?)?.toDouble() ?? 0,
        matureSlots: (row['mature_slots'] as num?)?.toInt() ?? 0,
        vasettiPerSlot: (row['vasetti_per_slot'] as num?)?.toInt() ?? 0,
        totalVasetti: (row['total_vasetti'] as num?)?.toInt() ?? 0,
        phase: row['phase'] as String? ?? 'pre_launch',
      );

  final String? id;
  final String simulationId;
  final DateTime month;
  final int b2bNew;
  final int b2bChurn;
  final int b2bNet;
  final int b2cNew;
  final int b2cChurn;
  final int b2cNet;
  final int totalSubs;
  final double slotMultiplier;
  final int totalSlots;
  final double hectares;
  final int matureSlots;
  final int vasettiPerSlot;
  final int totalVasetti;
  final String phase;

  /// Month index (1-based) for display.
  int get monthIndex {
    // Assumes M1 = Jan 2026
    return (month.year - 2026) * 12 + month.month;
  }

  Map<String, dynamic> toRow() => {
        'simulation_id': simulationId,
        'month':
            '${month.year}-${month.month.toString().padLeft(2, '0')}-01',
        'b2b_new': b2bNew,
        'b2b_churn': b2bChurn,
        'b2b_net': b2bNet,
        'b2c_new': b2cNew,
        'b2c_churn': b2cChurn,
        'b2c_net': b2cNet,
        'total_subs': totalSubs,
        'slot_multiplier': slotMultiplier,
        'total_slots': totalSlots,
        'hectares': hectares,
        'mature_slots': matureSlots,
        'vasetti_per_slot': vasettiPerSlot,
        'total_vasetti': totalVasetti,
        'phase': phase,
      };
}
