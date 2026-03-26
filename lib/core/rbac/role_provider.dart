import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:mgmt_template/core/rbac/access_level.dart';
import 'package:mgmt_template/core/rbac/investor_phase.dart';
import 'package:mgmt_template/core/services/app_logger.dart';

/// Combined user access info: role + investor phase.
class UserAccess {
  const UserAccess({
    required this.role,
    this.phase,
    this.investedSince,
    this.linkedInvestorId,
  });

  final String role;
  final InvestorPhase? phase;
  final DateTime? investedSince;

  /// Non-null if this user is an analyst linked to an investor profile.
  final String? linkedInvestorId;

  bool get isAnalyst => linkedInvestorId != null;

  static const fallback = UserAccess(role: 'guest');
}

/// Primary provider: fetches role, investor_phase, invested_since, linked_investor_id.
/// If linked_investor_id is set, phase comes from the linked investor profile.
final userAccessProvider = FutureProvider<UserAccess>((ref) async {
  try {
    final client = Supabase.instance.client;
    final userId = client.auth.currentUser?.id ?? '';
    if (userId.isEmpty) return UserAccess.fallback;

    final row = await client
        .from('profiles')
        .select('role, investor_phase, invested_since, linked_investor_id')
        .eq('id', userId)
        .maybeSingle();

    final role = (row?['role'] as String?) ?? 'investor';
    final linkedId = row?['linked_investor_id'] as String?;

    // If analyst linked to an investor, fetch phase from the investor profile
    InvestorPhase? phase;
    DateTime? investedSince;

    if (role == AppRole.investor && linkedId != null) {
      final investorRow = await client
          .from('profiles')
          .select('investor_phase, invested_since')
          .eq('id', linkedId)
          .maybeSingle();
      final rawPhase = investorRow?['investor_phase'] as String?;
      phase = InvestorPhase.fromDb(rawPhase) ?? InvestorPhase.ndaSigned;
      final investedStr = investorRow?['invested_since'] as String?;
      investedSince =
          investedStr != null ? DateTime.tryParse(investedStr) : null;
    } else if (role == AppRole.investor) {
      final rawPhase = row?['investor_phase'] as String?;
      phase = InvestorPhase.fromDb(rawPhase) ?? InvestorPhase.ndaSigned;
      final investedStr = row?['invested_since'] as String?;
      investedSince =
          investedStr != null ? DateTime.tryParse(investedStr) : null;
    }

    return UserAccess(
      role: role,
      phase: phase,
      investedSince: investedSince,
      linkedInvestorId: linkedId,
    );
  } on Object catch (e, s) {
    AppLogger.error(e, stack: s, tag: 'UserAccessProvider');
    return UserAccess.fallback;
  }
});

/// Backward-compatible role-only provider.
final userRoleProvider = FutureProvider<String>((ref) async {
  final access = await ref.watch(userAccessProvider.future);
  return access.role;
});

/// Convenience: investor phase (null for non-investor roles).
final investorPhaseProvider = FutureProvider<InvestorPhase?>((ref) async {
  final access = await ref.watch(userAccessProvider.future);
  return access.phase;
});
