import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mgmt_template/core/config/app_config.dart';
import 'package:mgmt_template/core/config/models/branding_config.dart';
import 'package:mgmt_template/core/config/models/budget_categories_config.dart';
import 'package:mgmt_template/core/config/models/company_config.dart';
import 'package:mgmt_template/core/config/models/navigation_config.dart';
import 'package:mgmt_template/core/config/models/rbac_config.dart';

/// Root config provider — must be overridden in main() before runApp.
final appConfigProvider = Provider<AppConfig>((ref) {
  throw UnimplementedError(
    'AppConfig must be loaded and overridden in ProviderScope before runApp',
  );
});

/// Convenience sub-providers.
final brandingProvider = Provider<BrandingConfig>(
  (ref) => ref.watch(appConfigProvider).branding,
);

final navigationProvider = Provider<NavigationConfig>(
  (ref) => ref.watch(appConfigProvider).navigation,
);

final rbacConfigProvider = Provider<RbacConfig>(
  (ref) => ref.watch(appConfigProvider).rbac,
);

final budgetCategoriesProvider = Provider<BudgetCategoriesConfig>(
  (ref) => ref.watch(appConfigProvider).budgetCategories,
);

final companyConfigProvider = Provider<CompanyConfig>(
  (ref) => ref.watch(appConfigProvider).company,
);
