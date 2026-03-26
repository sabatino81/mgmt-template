import 'package:mgmt_template/core/rbac/access_level.dart';

class RbacConfig {
  const RbacConfig({
    required this.roles,
    required this.accessMatrix,
    required this.investorPhases,
  });

  factory RbacConfig.fromYaml(Map yaml) {
    final roles =
        (yaml['roles'] as List).map((e) => e as String).toList();

    final matrixYaml = yaml['accessMatrix'] as Map;
    final accessMatrix = <String, Map<String, AccessLevel>>{};
    for (final entry in matrixYaml.entries) {
      final role = entry.key as String;
      final routes = entry.value as Map;
      accessMatrix[role] = {
        for (final r in routes.entries)
          r.key as String: _parseLevel(r.value as String),
      };
    }

    final phases = (yaml['investorPhases'] as List)
        .map((e) => InvestorPhaseConfig.fromYaml(e as Map))
        .toList();

    return RbacConfig(
      roles: roles,
      accessMatrix: accessMatrix,
      investorPhases: phases,
    );
  }

  final List<String> roles;
  final Map<String, Map<String, AccessLevel>> accessMatrix;
  final List<InvestorPhaseConfig> investorPhases;

  static AccessLevel _parseLevel(String value) => switch (value) {
        'full' => AccessLevel.full,
        'blocked' => AccessLevel.blocked,
        _ => AccessLevel.hidden,
      };
}

class InvestorPhaseConfig {
  const InvestorPhaseConfig({
    required this.id,
    required this.name,
    required this.order,
    required this.hasPortalAccess,
    this.overrides,
  });

  factory InvestorPhaseConfig.fromYaml(Map yaml) {
    Map<String, AccessLevel>? overrides;
    if (yaml['overrides'] != null) {
      final ov = yaml['overrides'] as Map;
      overrides = {
        for (final e in ov.entries)
          e.key as String: RbacConfig._parseLevel(e.value as String),
      };
    }
    return InvestorPhaseConfig(
      id: yaml['id'] as String,
      name: yaml['name'] as String,
      order: yaml['order'] as int,
      hasPortalAccess: yaml['hasPortalAccess'] as bool,
      overrides: overrides,
    );
  }

  final String id;
  final String name;
  final int order;
  final bool hasPortalAccess;
  final Map<String, AccessLevel>? overrides;
}
