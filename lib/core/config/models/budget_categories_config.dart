class BudgetCategoriesConfig {
  const BudgetCategoriesConfig({
    required this.revenue,
    required this.variableCosts,
    required this.fixedCosts,
    required this.financial,
    required this.taxes,
    required this.ceCodeLabels,
  });

  factory BudgetCategoriesConfig.fromYaml(Map yaml) {
    final cats = yaml['categories'] as Map;
    return BudgetCategoriesConfig(
      revenue: _parseCats(cats['revenue'] as List),
      variableCosts: _parseCats(cats['variableCosts'] as List),
      fixedCosts: _parseCats(cats['fixedCosts'] as List),
      financial: _parseCats(cats['financial'] as List),
      taxes: _parseCats(cats['taxes'] as List),
      ceCodeLabels: {
        for (final e in (yaml['ceCodeLabels'] as Map).entries)
          e.key.toString(): e.value as String,
      },
    );
  }

  final List<CategoryDef> revenue;
  final List<CategoryDef> variableCosts;
  final List<CategoryDef> fixedCosts;
  final List<CategoryDef> financial;
  final List<CategoryDef> taxes;
  final Map<String, String> ceCodeLabels;

  List<String> get revenueIds => revenue.map((c) => c.id).toList();
  List<String> get variableCostIds => variableCosts.map((c) => c.id).toList();
  List<String> get fixedCostIds => fixedCosts.map((c) => c.id).toList();
  List<String> get financialIncomeIds =>
      financial.where((c) => c.id.contains('income')).map((c) => c.id).toList();
  List<String> get financialExpenseIds =>
      financial.where((c) => !c.id.contains('income')).map((c) => c.id).toList();
  List<String> get taxIds => taxes.map((c) => c.id).toList();
  List<String> get financialIds => financial.map((c) => c.id).toList();
  List<String> get allCostIds => [...variableCostIds, ...fixedCostIds];

  List<CategoryDef> get allCategories => [
        ...revenue,
        ...variableCosts,
        ...fixedCosts,
        ...financial,
        ...taxes,
      ];

  Map<String, String> get labels => {
        for (final c in allCategories) c.id: c.label,
      };

  Map<String, String> get ceCodes => {
        for (final c in allCategories) c.id: c.ceCode,
      };

  static List<CategoryDef> _parseCats(List list) =>
      list.map((e) => CategoryDef.fromYaml(e as Map)).toList();
}

class CategoryDef {
  const CategoryDef({
    required this.id,
    required this.label,
    required this.ceCode,
  });

  factory CategoryDef.fromYaml(Map yaml) => CategoryDef(
        id: yaml['id'] as String,
        label: yaml['label'] as String,
        ceCode: yaml['ceCode'].toString(),
      );

  final String id;
  final String label;
  final String ceCode;
}
