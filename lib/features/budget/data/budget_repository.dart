import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:mgmt_template/features/budget/models/budget_config.dart';
import 'package:mgmt_template/features/budget/models/budget_entry.dart';
import 'package:mgmt_template/features/budget/models/growth_metrics.dart';
import 'package:mgmt_template/features/budget/models/budget_scenario.dart';
import 'package:mgmt_template/features/budget/models/cashflow_entry.dart';
import 'package:mgmt_template/features/budget/models/balance_sheet.dart';
import 'package:mgmt_template/features/budget/models/budget_assumption.dart';
import 'package:mgmt_template/features/budget/models/budget_milestone.dart';
import 'package:mgmt_template/features/budget/models/fase0_entry.dart';

class BudgetRepository {
  BudgetRepository(this._client);
  final SupabaseClient _client;

  void _requireAuth() {
    if (_client.auth.currentUser == null) {
      throw StateError('Utente non autenticato.');
    }
  }

  // ══════════════════════════════════════════
  //  GROWTH METRICS (driver table)
  // ══════════════════════════════════════════

  Future<List<GrowthMetrics>> getGrowthMetrics(String simulationId) async {
    _requireAuth();
    try {
      final rows = await _client
          .from('growth_metrics')
          .select()
          .eq('simulation_id', simulationId)
          .order('month', ascending: true);
      final list = rows.map(GrowthMetrics.fromRow).toList();
      list.sort((a, b) => a.month.compareTo(b.month));
      return list;
    } catch (_) {
      return [];
    }
  }

  // ══════════════════════════════════════════
  //  BUDGET CONFIG
  // ══════════════════════════════════════════

  Future<BudgetConfig?> getConfig(String simulationId) async {
    _requireAuth();
    try {
      final row = await _client
          .from('budget_configs')
          .select()
          .eq('simulation_id', simulationId)
          .maybeSingle();
      return row != null ? BudgetConfig.fromRow(row) : null;
    } catch (_) {
      return null;
    }
  }

  Future<BudgetConfig> upsertConfig(BudgetConfig config) async {
    _requireAuth();
    final row = await _client
        .from('budget_configs')
        .upsert(config.toRow(), onConflict: 'simulation_id')
        .select()
        .single();
    return BudgetConfig.fromRow(row);
  }

  // ══════════════════════════════════════════
  //  BUDGET ENTRIES (CE)
  // ══════════════════════════════════════════

  Future<List<BudgetEntry>> getEntries(
    String simulationId, {
    String? phase,
  }) async {
    _requireAuth();
    try {
      var query = _client
          .from('budget_entries')
          .select()
          .eq('simulation_id', simulationId);
      if (phase != null) query = query.eq('phase', phase);
      final rows = await query.order('month').order('category');
      return rows.map(BudgetEntry.fromRow).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<BudgetEntry>> getEntriesForMonth(
    String simulationId,
    DateTime month,
  ) async {
    _requireAuth();
    final monthStr =
        '${month.year}-${month.month.toString().padLeft(2, '0')}-01';
    final rows = await _client
        .from('budget_entries')
        .select()
        .eq('simulation_id', simulationId)
        .eq('month', monthStr)
        .order('category');
    return rows.map(BudgetEntry.fromRow).toList();
  }

  Future<BudgetEntry> upsertEntry(BudgetEntry entry) async {
    _requireAuth();
    final row = await _client
        .from('budget_entries')
        .upsert(
          entry.toRow(),
          onConflict: 'simulation_id,month,category,subcategory',
        )
        .select()
        .single();
    return BudgetEntry.fromRow(row);
  }

  Future<void> upsertEntries(List<BudgetEntry> entries) async {
    if (entries.isEmpty) return;
    _requireAuth();
    await _client.from('budget_entries').upsert(
      entries.map((e) => e.toRow()).toList(),
      onConflict: 'simulation_id,month,category,subcategory',
    );
  }

  Future<void> updateActual(
    String entryId, {
    required double actualAmount,
    String? notes,
  }) async {
    _requireAuth();
    await _client.from('budget_entries').update({
      'actual_amount': actualAmount,
      if (notes != null) 'notes': notes,
    }).eq('id', entryId);
  }

  // ══════════════════════════════════════════
  //  CASH FLOW ENTRIES
  // ══════════════════════════════════════════

  Future<List<CashFlowEntry>> getCashFlowEntries(
    String simulationId, {
    String? phase,
  }) async {
    _requireAuth();
    try {
      var query = _client
          .from('cashflow_entries')
          .select()
          .eq('simulation_id', simulationId);
      if (phase != null) query = query.eq('phase', phase);
      final rows = await query.order('month').order('section').order('line_item');
      return rows.map(CashFlowEntry.fromRow).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> upsertCashFlowEntries(List<CashFlowEntry> entries) async {
    if (entries.isEmpty) return;
    _requireAuth();
    await _client.from('cashflow_entries').upsert(
      entries.map((e) => e.toRow()).toList(),
      onConflict: 'simulation_id,month,section,line_item',
    );
  }

  // ══════════════════════════════════════════
  //  BALANCE SHEET SNAPSHOTS
  // ══════════════════════════════════════════

  Future<List<BalanceSheetSnapshot>> getBalanceSheets(
    String simulationId,
  ) async {
    _requireAuth();
    try {
      final rows = await _client
          .from('balance_sheet_snapshots')
          .select()
          .eq('simulation_id', simulationId)
          .order('quarter_end');
      return rows.map(BalanceSheetSnapshot.fromRow).toList();
    } catch (_) {
      return [];
    }
  }

  Future<BalanceSheetSnapshot> upsertBalanceSheet(
    BalanceSheetSnapshot snapshot,
  ) async {
    _requireAuth();
    final row = await _client
        .from('balance_sheet_snapshots')
        .upsert(
          snapshot.toRow(),
          onConflict: 'simulation_id,quarter_end',
        )
        .select()
        .single();
    return BalanceSheetSnapshot.fromRow(row);
  }

  // ══════════════════════════════════════════
  //  ASSUMPTIONS
  // ══════════════════════════════════════════

  Future<List<BudgetAssumption>> getAssumptions(
    String simulationId, {
    String? type,
  }) async {
    _requireAuth();
    try {
      var query = _client
          .from('budget_assumptions')
          .select()
          .eq('simulation_id', simulationId);
      if (type != null) query = query.eq('assumption_type', type);
      final rows = await query.order('assumption_type').order('key');
      return rows.map(BudgetAssumption.fromRow).toList();
    } catch (_) {
      return [];
    }
  }

  Future<BudgetAssumption> upsertAssumption(BudgetAssumption a) async {
    _requireAuth();
    final row = await _client
        .from('budget_assumptions')
        .upsert(a.toRow(), onConflict: 'simulation_id,assumption_type,key')
        .select()
        .single();
    return BudgetAssumption.fromRow(row);
  }

  Future<void> deleteAssumption(String id) async {
    _requireAuth();
    await _client.from('budget_assumptions').delete().eq('id', id);
  }

  // ══════════════════════════════════════════
  //  MILESTONES
  // ══════════════════════════════════════════

  Future<List<BudgetMilestone>> getMilestones(String simulationId) async {
    _requireAuth();
    try {
      final rows = await _client
          .from('budget_milestones')
          .select()
          .eq('simulation_id', simulationId)
          .order('phase_number')
          .order('description');
      return rows.map(BudgetMilestone.fromRow).toList();
    } catch (_) {
      return [];
    }
  }

  Future<BudgetMilestone> upsertMilestone(BudgetMilestone m) async {
    _requireAuth();
    final row = await _client
        .from('budget_milestones')
        .upsert(m.toRow(), onConflict: 'simulation_id,metric_key')
        .select()
        .single();
    return BudgetMilestone.fromRow(row);
  }

  Future<void> updateMilestoneActual(
    String id, {
    required double actualValue,
    MilestoneStatus? status,
  }) async {
    _requireAuth();
    await _client.from('budget_milestones').update({
      'actual_value': actualValue,
      if (status != null) 'status': status.name,
    }).eq('id', id);
  }

  // ══════════════════════════════════════════
  //  FASE 0
  // ══════════════════════════════════════════

  Future<List<Fase0Entry>> getFase0Entries(String simulationId) async {
    _requireAuth();
    try {
      final rows = await _client
          .from('budget_fase0')
          .select()
          .eq('simulation_id', simulationId)
          .order('sort_order');
      return rows.map(Fase0Entry.fromRow).toList();
    } catch (_) {
      return [];
    }
  }

  Future<Fase0Entry> upsertFase0Entry(Fase0Entry entry) async {
    _requireAuth();
    final data = entry.toRow();
    if (entry.id != null) data['id'] = entry.id;
    final row = await _client
        .from('budget_fase0')
        .upsert(data)
        .select()
        .single();
    return Fase0Entry.fromRow(row);
  }

  Future<void> deleteFase0Entry(String id) async {
    _requireAuth();
    await _client.from('budget_fase0').delete().eq('id', id);
  }

  // ══════════════════════════════════════════
  //  SCENARIOS
  // ══════════════════════════════════════════

  Future<List<BudgetScenario>> getScenarios(String simulationId) async {
    _requireAuth();
    try {
      final rows = await _client
          .from('budget_scenarios')
          .select()
          .eq('simulation_id', simulationId)
          .order('sort_order');
      return rows.map(BudgetScenario.fromRow).toList();
    } catch (_) {
      return [];
    }
  }

  Future<BudgetScenario> upsertScenario(BudgetScenario scenario) async {
    _requireAuth();
    final data = scenario.toRow();
    if (scenario.id != null) data['id'] = scenario.id;
    final row = await _client
        .from('budget_scenarios')
        .upsert(data, onConflict: 'simulation_id,name')
        .select()
        .single();
    return BudgetScenario.fromRow(row);
  }

  Future<void> toggleScenario(String id, {required bool isActive}) async {
    _requireAuth();
    await _client
        .from('budget_scenarios')
        .update({'is_active': isActive})
        .eq('id', id);
  }

  // ══════════════════════════════════════════
  //  SCENARIO ITEMS
  // ══════════════════════════════════════════

  Future<List<ScenarioItem>> getScenarioItems(String scenarioId) async {
    _requireAuth();
    try {
      final rows = await _client
          .from('budget_scenario_items')
          .select()
          .eq('scenario_id', scenarioId)
          .order('sort_order');
      return rows.map(ScenarioItem.fromRow).toList();
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, List<ScenarioItem>>> getAllScenarioItems(
    List<String> scenarioIds,
  ) async {
    if (scenarioIds.isEmpty) return {};
    _requireAuth();
    try {
      final rows = await _client
          .from('budget_scenario_items')
          .select()
          .inFilter('scenario_id', scenarioIds)
          .order('sort_order');
      final items = rows.map(ScenarioItem.fromRow).toList();
      final map = <String, List<ScenarioItem>>{};
      for (final item in items) {
        map.putIfAbsent(item.scenarioId, () => []).add(item);
      }
      return map;
    } catch (_) {
      return {};
    }
  }

  Future<ScenarioItem> upsertScenarioItem(ScenarioItem item) async {
    _requireAuth();
    final data = item.toRow();
    if (item.id != null) data['id'] = item.id;
    final row = await _client
        .from('budget_scenario_items')
        .upsert(data)
        .select()
        .single();
    return ScenarioItem.fromRow(row);
  }

  Future<void> deleteScenarioItem(String id) async {
    _requireAuth();
    await _client.from('budget_scenario_items').delete().eq('id', id);
  }

  // ══════════════════════════════════════════
  //  MILESTONES (existing)
  // ══════════════════════════════════════════

  Future<void> seedDefaultMilestones(String simulationId) async {
    _requireAuth();
    final existing = await getMilestones(simulationId);
    if (existing.isNotEmpty) return;

    final all = <BudgetMilestone>[];
    for (final m in DefaultMilestones.phase1) {
      all.add(BudgetMilestone(
        simulationId: simulationId,
        phaseNumber: 1,
        description: m.desc,
        metricKey: m.metric,
        targetValue: m.target,
      ));
    }
    for (final m in DefaultMilestones.phase2) {
      all.add(BudgetMilestone(
        simulationId: simulationId,
        phaseNumber: 2,
        description: m.desc,
        metricKey: m.metric,
        targetValue: m.target,
      ));
    }
    for (final m in DefaultMilestones.phase3) {
      all.add(BudgetMilestone(
        simulationId: simulationId,
        phaseNumber: 3,
        description: m.desc,
        metricKey: m.metric,
        targetValue: m.target,
      ));
    }
    await _client
        .from('budget_milestones')
        .upsert(all.map((m) => m.toRow()).toList());
  }
}
