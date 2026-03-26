import 'package:mgmt_template/core/config/models/rbac_config.dart';
import 'package:mgmt_template/core/rbac/access_level.dart';
import 'package:mgmt_template/core/rbac/investor_phase.dart';
import 'package:mgmt_template/core/rbac/investor_phase_matrix.dart';

/// Central permission matrix. Single source of truth for all RBAC decisions.
///
/// Must be initialized via [init] before first use (typically in `main.dart`
/// after loading [RbacConfig]).
///
/// Call [accessFor] with a role, route, and optional investor phase.
/// Uses longest-prefix match on routes.
abstract class AccessMatrix {
  /// Whether [init] has been called.
  static bool _initialized = false;

  /// The access matrix loaded from config.
  /// Keys: role string -> (route string -> AccessLevel).
  static late Map<String, Map<String, AccessLevel>> _matrix;

  /// Map from InvestorPhase enum to its config-defined hasPortalAccess flag.
  static late Map<InvestorPhase, bool> _phasePortalAccess;

  /// Initialize the access matrix from configuration.
  ///
  /// Also initializes [InvestorPhaseMatrix] with investor phase overrides.
  /// Must be called once before any [accessFor] / [isVisible] call.
  static void init(RbacConfig config) {
    _matrix = config.accessMatrix;

    // Build the portal-access lookup from config investor phases.
    _phasePortalAccess = {};
    for (final phaseConfig in config.investorPhases) {
      final phase = InvestorPhase.fromDb(phaseConfig.id);
      if (phase != null) {
        _phasePortalAccess[phase] = phaseConfig.hasPortalAccess;
      }
    }

    // Delegate investor-phase override initialization.
    InvestorPhaseMatrix.init(config);

    _initialized = true;
  }

  /// Returns the [AccessLevel] for a given [role] accessing [route].
  /// For investors, [phase] refines access per deal lifecycle stage.
  static AccessLevel accessFor(String role, String route,
      [InvestorPhase? phase]) {
    assert(_initialized, 'AccessMatrix.init() must be called before use');

    // Investor phase overrides
    if (role == AppRole.investor && phase != null) {
      final hasAccess = _phasePortalAccess[phase] ?? false;
      if (!hasAccess) return AccessLevel.hidden;
      final override = InvestorPhaseMatrix.overrideFor(phase, route);
      if (override != null) return override;
    }

    // Base role matrix
    final roleMap = _matrix[role];
    if (roleMap == null) return AccessLevel.hidden;

    // Longest-prefix match: try exact first, then progressively shorter
    // prefixes.
    AccessLevel? best;
    var bestLen = -1;
    for (final entry in roleMap.entries) {
      if (route == entry.key ||
          route.startsWith('${entry.key}/') ||
          route.startsWith(entry.key)) {
        if (entry.key.length > bestLen) {
          bestLen = entry.key.length;
          best = entry.value;
        }
      }
    }
    return best ?? AccessLevel.hidden;
  }

  /// Whether a menu item at [route] should be visible for [role].
  static bool isVisible(String role, String route, [InvestorPhase? phase]) {
    return accessFor(role, route, phase) != AccessLevel.hidden;
  }
}
