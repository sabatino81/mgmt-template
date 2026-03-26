import 'package:mgmt_template/core/config/models/rbac_config.dart';
import 'package:mgmt_template/core/rbac/access_level.dart';
import 'package:mgmt_template/core/rbac/investor_phase.dart';

/// Phase-specific access overrides for investors.
///
/// The base investor matrix in `AccessMatrix` defines maximum access.
/// Earlier phases add restrictions. [overrideFor] returns an override or `null`
/// (meaning: use the base investor matrix).
///
/// Must be initialized via [init] before first use. This is called
/// automatically by `AccessMatrix.init()`.
abstract class InvestorPhaseMatrix {
  /// Whether [init] has been called.
  static bool _initialized = false;

  /// Phase overrides loaded from config.
  /// Keys: InvestorPhase enum -> (route string -> AccessLevel).
  static late Map<InvestorPhase, Map<String, AccessLevel>> _phaseOverrides;

  /// Initialize phase overrides from configuration.
  ///
  /// Builds the override map by matching each [InvestorPhaseConfig.id]
  /// to the corresponding [InvestorPhase] enum value via [InvestorPhase.fromDb].
  static void init(RbacConfig config) {
    _phaseOverrides = {};
    for (final phaseConfig in config.investorPhases) {
      final phase = InvestorPhase.fromDb(phaseConfig.id);
      if (phase != null && phaseConfig.overrides != null) {
        _phaseOverrides[phase] = phaseConfig.overrides!;
      }
    }
    _initialized = true;
  }

  /// Returns the access override for an investor at [phase] accessing [route].
  /// Returns `null` if no override — base investor matrix applies.
  static AccessLevel? overrideFor(InvestorPhase phase, String route) {
    assert(_initialized,
        'InvestorPhaseMatrix.init() must be called before use');

    final overrides = _phaseOverrides[phase];
    if (overrides == null) return null;

    // Longest-prefix match (same algorithm as AccessMatrix)
    AccessLevel? best;
    var bestLen = -1;
    for (final entry in overrides.entries) {
      if (route == entry.key ||
          route.startsWith('${entry.key}/') ||
          route.startsWith(entry.key)) {
        if (entry.key.length > bestLen) {
          bestLen = entry.key.length;
          best = entry.value;
        }
      }
    }
    return best;
  }
}
