class GrowthScenario {
  GrowthScenario({
    required this.name,
    this.usersYear1 = 2080,
    this.userGrowthRate = 0.80,
    this.monthlyChurn = 0.04,
    this.avgMonthlyPriceD2C = 36,
    this.corporateContractsPerYear = 40,
    this.avgCorporateContractValue = 7200,
    this.cacD2C = 15,
    this.cacB2B = 600,
    this.grossMarginD2C = 0.60,
    this.grossMarginB2B = 0.54,
    this.monthlyFixedCosts = 44500,
  });

  factory GrowthScenario.fromJson(Map<String, dynamic> json) => GrowthScenario(
    name: json['name'] as String? ?? 'Base',
    usersYear1: (json['usersYear1'] as num?)?.toInt() ?? 2080,
    userGrowthRate: (json['userGrowthRate'] as num?)?.toDouble() ?? 0.80,
    monthlyChurn: (json['monthlyChurn'] as num?)?.toDouble() ?? 0.04,
    avgMonthlyPriceD2C: (json['avgMonthlyPriceD2C'] as num?)?.toDouble() ?? 36,
    corporateContractsPerYear: (json['corporateContractsPerYear'] as num?)?.toInt() ?? 40,
    avgCorporateContractValue: (json['avgCorporateContractValue'] as num?)?.toDouble() ?? 7200,
    cacD2C: (json['cacD2C'] as num?)?.toDouble() ?? 15,
    cacB2B: (json['cacB2B'] as num?)?.toDouble() ?? 600,
    grossMarginD2C: (json['grossMarginD2C'] as num?)?.toDouble() ?? 0.60,
    grossMarginB2B: (json['grossMarginB2B'] as num?)?.toDouble() ?? 0.54,
    monthlyFixedCosts: (json['monthlyFixedCosts'] as num?)?.toDouble() ?? 44500,
  );

  String name;
  int usersYear1;
  double userGrowthRate;
  double monthlyChurn;
  double avgMonthlyPriceD2C;
  int corporateContractsPerYear;
  double avgCorporateContractValue;
  double cacD2C;
  double cacB2B;
  double grossMarginD2C;
  double grossMarginB2B;
  double monthlyFixedCosts;

  static GrowthScenario conservative() => GrowthScenario(
        name: 'Conservative',
        usersYear1: 1400,
        userGrowthRate: 0.50,
        monthlyChurn: 0.06,
        avgMonthlyPriceD2C: 28,
        corporateContractsPerYear: 25,
        avgCorporateContractValue: 6000,
        cacD2C: 25,
        cacB2B: 800,
        grossMarginD2C: 0.55,
        grossMarginB2B: 0.48,
        monthlyFixedCosts: 42000,
      );

  static GrowthScenario base() => GrowthScenario(
        name: 'Base',
        usersYear1: 2080,
        userGrowthRate: 0.80,
        monthlyChurn: 0.04,
        avgMonthlyPriceD2C: 36,
        corporateContractsPerYear: 40,
        avgCorporateContractValue: 7200,
        cacD2C: 15,
        cacB2B: 600,
        grossMarginD2C: 0.60,
        grossMarginB2B: 0.54,
        monthlyFixedCosts: 44500,
      );

  static GrowthScenario optimistic() => GrowthScenario(
        name: 'Optimistic',
        usersYear1: 3000,
        userGrowthRate: 1.20,
        monthlyChurn: 0.03,
        avgMonthlyPriceD2C: 44,
        corporateContractsPerYear: 60,
        avgCorporateContractValue: 9000,
        cacD2C: 10,
        cacB2B: 450,
        grossMarginD2C: 0.65,
        grossMarginB2B: 0.58,
        monthlyFixedCosts: 52000,
      );

  Map<String, dynamic> toJson() => {
    'name': name,
    'usersYear1': usersYear1,
    'userGrowthRate': userGrowthRate,
    'monthlyChurn': monthlyChurn,
    'avgMonthlyPriceD2C': avgMonthlyPriceD2C,
    'corporateContractsPerYear': corporateContractsPerYear,
    'avgCorporateContractValue': avgCorporateContractValue,
    'cacD2C': cacD2C,
    'cacB2B': cacB2B,
    'grossMarginD2C': grossMarginD2C,
    'grossMarginB2B': grossMarginB2B,
    'monthlyFixedCosts': monthlyFixedCosts,
  };

  GrowthScenario copyWith({
    String? name,
    int? usersYear1,
    double? userGrowthRate,
    double? monthlyChurn,
    double? avgMonthlyPriceD2C,
    int? corporateContractsPerYear,
    double? avgCorporateContractValue,
    double? cacD2C,
    double? cacB2B,
    double? grossMarginD2C,
    double? grossMarginB2B,
    double? monthlyFixedCosts,
  }) {
    return GrowthScenario(
      name: name ?? this.name,
      usersYear1: usersYear1 ?? this.usersYear1,
      userGrowthRate: userGrowthRate ?? this.userGrowthRate,
      monthlyChurn: monthlyChurn ?? this.monthlyChurn,
      avgMonthlyPriceD2C: avgMonthlyPriceD2C ?? this.avgMonthlyPriceD2C,
      corporateContractsPerYear:
          corporateContractsPerYear ?? this.corporateContractsPerYear,
      avgCorporateContractValue:
          avgCorporateContractValue ?? this.avgCorporateContractValue,
      cacD2C: cacD2C ?? this.cacD2C,
      cacB2B: cacB2B ?? this.cacB2B,
      grossMarginD2C: grossMarginD2C ?? this.grossMarginD2C,
      grossMarginB2B: grossMarginB2B ?? this.grossMarginB2B,
      monthlyFixedCosts: monthlyFixedCosts ?? this.monthlyFixedCosts,
    );
  }
}
