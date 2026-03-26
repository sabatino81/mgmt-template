/// Investor deal lifecycle phases.
enum InvestorPhase {
  preNda('pre_nda', 'Pre-NDA', 1),
  ndaSigned('nda_signed', 'NDA Firmato', 2),
  dueDiligence('due_diligence', 'LOI / Due Diligence', 3),
  termSheet('term_sheet', 'Term Sheet Firmato', 4),
  closing('closing', 'Closing', 5),
  followOn('follow_on', 'Post-Seed / Follow-On', 6),
  closed('closed', 'Chiusa - Non Investito', 0);

  const InvestorPhase(this.dbValue, this.displayName, this.order);

  final String dbValue;
  final String displayName;

  /// 0 = special (closed), 1-6 = progressive.
  final int order;

  /// Parse from DB string. Returns null for unknown values.
  static InvestorPhase? fromDb(String? value) {
    if (value == null) return null;
    for (final p in values) {
      if (p.dbValue == value) return p;
    }
    return null;
  }

  /// Whether this phase allows portal access at all.
  bool get hasPortalAccess =>
      this != InvestorPhase.preNda && this != InvestorPhase.closed;

  /// Whether the phase transition to [target] is valid.
  /// Forward-only, except [closed] which is always reachable.
  bool canTransitionTo(InvestorPhase target) {
    if (target == InvestorPhase.closed) return true;
    if (this == InvestorPhase.closed) return false;
    return target.order > order;
  }
}
