import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mgmt_template/core/services/app_logger.dart';

import 'package:mgmt_template/features/simulatore/models/saved_scenario.dart';
import 'package:mgmt_template/features/simulatore/models/deal_config.dart';
import 'package:mgmt_template/features/simulatore/models/convertible_params.dart';
import 'package:mgmt_template/features/simulatore/models/growth_scenario.dart';
import 'package:mgmt_template/features/simulatore/models/exit_params.dart';
import 'package:mgmt_template/features/simulatore/models/special_options.dart';
import 'package:mgmt_template/features/simulatore/models/cap_table.dart';

class SimulationRepository {
  SimulationRepository(this._client);
  final SupabaseClient _client;

  // ── Helpers ──

  bool get isAuthenticated => _client.auth.currentUser != null;
  String get _userId => _client.auth.currentUser?.id ?? '';
  String get _userEmail => _client.auth.currentUser?.email ?? '';

  Map<String, dynamic> snapshotToJson({
    required DealConfig deal,
    required ConvertibleParams convertible,
    required GrowthScenario scenario,
    required ExitParams exit,
    required SpecialOptions options,
    required CapTableEvolution capTable,
  }) => {
    'dealConfig': deal.toJson(),
    'convertibleParams': convertible.toJson(),
    'growthScenario': scenario.toJson(),
    'exitParams': exit.toJson(),
    'specialOptions': options.toJson(),
    'capTableEvolution': capTable.toJson(),
  };

  void _requireAuth() {
    if (!isAuthenticated) throw StateError('Utente non autenticato. Effettua il login.');
  }

  // ── CRUD ──

  /// Returns own simulations + those shared via collaborators.
  /// RLS handles filtering: user_id = me OR me in collaborators.
  Future<List<SavedScenario>> listMine() async {
    _requireAuth();
    final rows = await _client
        .from('simulations')
        .select()
        .order('updated_at', ascending: false);
    return rows.map((r) => SavedScenario.fromRow(r)).toList();
  }

  Future<List<SavedScenario>> listAll() async {
    _requireAuth();
    final rows = await _client
        .from('simulations')
        .select()
        .order('updated_at', ascending: false);
    return rows.map((r) => SavedScenario.fromRow(r)).toList();
  }

  Future<SavedScenario> create({
    required String name,
    required Map<String, dynamic> data,
    double? moic,
    double? irr,
  }) async {
    _requireAuth();
    final row = await _client.from('simulations').insert({
      'user_id': _userId,
      'user_email': _userEmail,
      'name': name,
      'data': data,
      'moic_summary': moic,
      'irr_summary': irr,
    }).select().single();
    return SavedScenario.fromRow(row);
  }

  Future<SavedScenario> update({
    required String id,
    required String name,
    required Map<String, dynamic> data,
    double? moic,
    double? irr,
    String? status,
  }) async {
    _requireAuth();
    final row = await _client.from('simulations').update({
      'name': name,
      'data': data,
      'moic_summary': moic,
      'irr_summary': irr,
      if (status != null) 'status': status,
    }).eq('id', id).select().single();
    return SavedScenario.fromRow(row);
  }

  Future<void> delete(String id) async {
    _requireAuth();
    await _client.from('simulations').delete().eq('id', id);
  }

  // ── Invites ──

  /// Invite by email. Returns status: 'added', 'invited', 'already_collaborator', 'already_invited', or 'error'.
  Future<String> inviteByEmail(String simulationId, String email) async {
    _requireAuth();
    final result = await _client.rpc('invite_collaborator', params: {
      'sim_id': simulationId,
      'invite_email': email.trim().toLowerCase(),
    });
    if (result is Map<String, dynamic>) {
      if (result['error'] != null) throw StateError(result['error'] as String);
      return result['status'] as String? ?? 'unknown';
    }
    return 'unknown';
  }

  /// Remove a collaborator or pending invite by email.
  Future<void> removeInvite(String simulationId, String email) async {
    _requireAuth();
    await _client.rpc('remove_invite', params: {
      'sim_id': simulationId,
      'invite_email': email.trim().toLowerCase(),
    });
  }

  // ── Profile / Role ──

  Future<String> currentRole() async {
    try {
      final row = await _client
          .from('profiles')
          .select('role')
          .eq('id', _userId)
          .maybeSingle();
      return (row?['role'] as String?) ?? 'analyst';
    } on Object catch (e, stack) {
      AppLogger.error(e, stack: stack, tag: 'SimRepo');
      return 'analyst';
    }
  }
}
