import 'package:mgmt_template/core/config/models/branding_config.dart';
import 'package:mgmt_template/core/config/models/budget_categories_config.dart';
import 'package:mgmt_template/core/config/models/company_config.dart';
import 'package:mgmt_template/core/config/models/navigation_config.dart';
import 'package:mgmt_template/core/config/models/rbac_config.dart';

class AppConfig {
  const AppConfig({
    required this.branding,
    required this.navigation,
    required this.rbac,
    required this.budgetCategories,
    required this.company,
  });

  final BrandingConfig branding;
  final NavigationConfig navigation;
  final RbacConfig rbac;
  final BudgetCategoriesConfig budgetCategories;
  final CompanyConfig company;
}
