import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

import 'package:mgmt_template/core/config/app_config.dart';
import 'package:mgmt_template/core/config/models/branding_config.dart';
import 'package:mgmt_template/core/config/models/budget_categories_config.dart';
import 'package:mgmt_template/core/config/models/company_config.dart';
import 'package:mgmt_template/core/config/models/navigation_config.dart';
import 'package:mgmt_template/core/config/models/rbac_config.dart';

class ConfigLoader {
  static Future<AppConfig> load() async {
    final results = await Future.wait([
      _loadYaml('config/branding.yaml'),
      _loadYaml('config/navigation.yaml'),
      _loadYaml('config/rbac.yaml'),
      _loadYaml('config/budget_categories.yaml'),
      _loadYaml('config/company.yaml'),
    ]);

    return AppConfig(
      branding: BrandingConfig.fromYaml(results[0]),
      navigation: NavigationConfig.fromYaml(results[1]),
      rbac: RbacConfig.fromYaml(results[2]),
      budgetCategories: BudgetCategoriesConfig.fromYaml(results[3]),
      company: CompanyConfig.fromYaml(results[4]),
    );
  }

  static Future<Map> _loadYaml(String path) async {
    final raw = await rootBundle.loadString(path);
    return _toMap(loadYaml(raw));
  }

  /// Recursively converts YamlMap to Map<String, dynamic>.
  static Map<String, dynamic> _toMap(dynamic yaml) {
    if (yaml is YamlMap) {
      return {
        for (final entry in yaml.entries)
          entry.key.toString(): _convertValue(entry.value),
      };
    }
    if (yaml is Map) {
      return {
        for (final entry in yaml.entries)
          entry.key.toString(): _convertValue(entry.value),
      };
    }
    return {};
  }

  static dynamic _convertValue(dynamic value) {
    if (value is YamlMap) return _toMap(value);
    if (value is YamlList) return value.map(_convertValue).toList();
    return value;
  }
}
