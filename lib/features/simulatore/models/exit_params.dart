enum ExitMethod { arr, ebitda, revenue }

enum ExitMode {
  strategicAcquisition,
  secondarySale,
  ipo,
  managementBuyback,
  liquidation,
}

enum AcquirerType {
  strategicCorporate, // Strategic corporate acquirer — 3-5x revenue
  techPlatform,       // Technology platform acquirer — 5-8x revenue
  impactPlatform,     // Impact/ESG platform — 4-6x revenue
  privateEquity,      // Private equity fund — 8-12x EBITDA
}

class ExitParams {
  ExitParams({
    this.exitYear = 5,
    this.arrMultiple = 5.0,
    this.ebitdaMultiple = 12.0,
    this.revenueMultiple = 4.0,
    this.primaryMethod = ExitMethod.arr,
    this.liquidationPreference = 1.0,
    this.founderBonusEnabled = false,
    this.founderBonusPercent = 0.05,
    this.founderBonusThreshold = 10000000,
    this.exitMode = ExitMode.strategicAcquisition,
    this.acquirerType = AcquirerType.strategicCorporate,
    this.secondaryRound = 'seed',
    this.secondaryDiscount = 0.20,
    this.ipoMarket = 'euronextGrowth',
    this.ipoFlottante = 0.30,
    this.ipoLockupMonths = 6,
    this.buybackYear = 4,
    this.buybackInstallments = 1,
    this.liquidationAssetRecovery = 0.15,
  });

  factory ExitParams.fromJson(Map<String, dynamic> json) => ExitParams(
    exitYear: (json['exitYear'] as num?)?.toInt() ?? 5,
    arrMultiple: (json['arrMultiple'] as num?)?.toDouble() ?? 5.0,
    ebitdaMultiple: (json['ebitdaMultiple'] as num?)?.toDouble() ?? 12.0,
    revenueMultiple: (json['revenueMultiple'] as num?)?.toDouble() ?? 4.0,
    primaryMethod: ExitMethod.values.firstWhere(
      (e) => e.name == json['primaryMethod'], orElse: () => ExitMethod.arr),
    liquidationPreference: (json['liquidationPreference'] as num?)?.toDouble() ?? 1.0,
    founderBonusEnabled: json['founderBonusEnabled'] as bool? ?? false,
    founderBonusPercent: (json['founderBonusPercent'] as num?)?.toDouble() ?? 0.05,
    founderBonusThreshold: (json['founderBonusThreshold'] as num?)?.toDouble() ?? 10000000,
    exitMode: ExitMode.values.firstWhere(
      (e) => e.name == json['exitMode'], orElse: () => ExitMode.strategicAcquisition),
    acquirerType: AcquirerType.values.firstWhere(
      (e) => e.name == json['acquirerType'], orElse: () => AcquirerType.strategicCorporate),
    secondaryRound: json['secondaryRound'] as String? ?? 'seed',
    secondaryDiscount: (json['secondaryDiscount'] as num?)?.toDouble() ?? 0.20,
    ipoMarket: json['ipoMarket'] as String? ?? 'euronextGrowth',
    ipoFlottante: (json['ipoFlottante'] as num?)?.toDouble() ?? 0.30,
    ipoLockupMonths: (json['ipoLockupMonths'] as num?)?.toInt() ?? 6,
    buybackYear: (json['buybackYear'] as num?)?.toInt() ?? 4,
    buybackInstallments: (json['buybackInstallments'] as num?)?.toInt() ?? 1,
    liquidationAssetRecovery: (json['liquidationAssetRecovery'] as num?)?.toDouble() ?? 0.15,
  );

  int exitYear;
  double arrMultiple;
  double ebitdaMultiple;
  double revenueMultiple;
  ExitMethod primaryMethod;
  double liquidationPreference;
  bool founderBonusEnabled;
  double founderBonusPercent;
  double founderBonusThreshold;
  // Exit mode
  ExitMode exitMode;
  AcquirerType acquirerType;
  // Secondary
  String secondaryRound;
  double secondaryDiscount;
  // IPO
  String ipoMarket;
  double ipoFlottante;
  int ipoLockupMonths;
  // Buyback
  int buybackYear;
  int buybackInstallments;
  // Liquidation
  double liquidationAssetRecovery;

  Map<String, dynamic> toJson() => {
    'exitYear': exitYear,
    'arrMultiple': arrMultiple,
    'ebitdaMultiple': ebitdaMultiple,
    'revenueMultiple': revenueMultiple,
    'primaryMethod': primaryMethod.name,
    'liquidationPreference': liquidationPreference,
    'founderBonusEnabled': founderBonusEnabled,
    'founderBonusPercent': founderBonusPercent,
    'founderBonusThreshold': founderBonusThreshold,
    'exitMode': exitMode.name,
    'acquirerType': acquirerType.name,
    'secondaryRound': secondaryRound,
    'secondaryDiscount': secondaryDiscount,
    'ipoMarket': ipoMarket,
    'ipoFlottante': ipoFlottante,
    'ipoLockupMonths': ipoLockupMonths,
    'buybackYear': buybackYear,
    'buybackInstallments': buybackInstallments,
    'liquidationAssetRecovery': liquidationAssetRecovery,
  };

  /// Preloaded revenue multiple for the selected acquirer type.
  static double typicalRevenueMultiple(AcquirerType type) => switch (type) {
    AcquirerType.strategicCorporate => 4.0,
    AcquirerType.techPlatform => 6.5,
    AcquirerType.impactPlatform => 5.0,
    AcquirerType.privateEquity => 0, // uses EBITDA
  };

  /// Preloaded EBITDA multiple for PE acquirers.
  static double typicalEbitdaMultiple(AcquirerType type) => switch (type) {
    AcquirerType.privateEquity => 10.0,
    _ => 0,
  };
}

/// Result of computing all 5 exit modes for comparison.
class ExitModeResult {
  const ExitModeResult({
    required this.mode,
    required this.label,
    required this.exitValue,
    required this.fundReturn,
    required this.moic,
    required this.irr,
    required this.probability,
  });

  final ExitMode mode;
  final String label;
  final double exitValue;
  final double fundReturn;
  final double moic;
  final double irr;
  final int probability; // 1-5 dots
}

/// Monte Carlo simulation result.
class MonteCarloResult {
  const MonteCarloResult({
    required this.buckets,
    required this.bucketLabels,
    required this.meanMoic,
    required this.medianMoic,
    required this.p10,
    required this.p90,
    required this.probAbove1x,
    required this.probAbove3x,
    required this.probAbove5x,
  });

  final List<int> buckets; // histogram counts per bucket
  final List<String> bucketLabels;
  final double meanMoic;
  final double medianMoic;
  final double p10;
  final double p90;
  final double probAbove1x;
  final double probAbove3x;
  final double probAbove5x;
}

/// Single bar in Tornado chart showing per-variable impact.
class TornadoBar {
  const TornadoBar({
    required this.variableName,
    required this.label,
    required this.lowMoic,
    required this.highMoic,
    required this.baseMoic,
  });

  final String variableName;
  final String label;
  final double lowMoic;
  final double highMoic;
  final double baseMoic;

  double get spread => highMoic - lowMoic;
}

/// Weighted scenario result with preset probability weights.
class WeightedScenarioResult {
  const WeightedScenarioResult({
    required this.scenarioName,
    required this.weight,
    required this.moic,
    required this.irr,
    required this.exitValue,
  });

  final String scenarioName;
  final double weight; // 0-1
  final double moic;
  final double irr;
  final double exitValue;
}

class ExitValuation {
  const ExitValuation({
    required this.method,
    required this.value,
    required this.multiple,
    required this.baseMetric,
  });

  final String method;
  final double value;
  final double multiple;
  final double baseMetric;
}

class WaterfallStep {
  const WaterfallStep({
    required this.label,
    required this.amount,
    required this.recipientName,
  });

  final String label;
  final double amount;
  final String recipientName;
}

class WaterfallResult {
  const WaterfallResult({
    required this.steps,
    required this.distributions,
  });

  final List<WaterfallStep> steps;
  final Map<String, double> distributions;

  double moicFor(String name, double invested) {
    final dist = distributions[name] ?? 0;
    return invested > 0 ? dist / invested : 0;
  }
}
