class DealConfig {
  DealConfig({
    this.ticketEur = 300000,
    this.structureType = StructureType.equity,
    this.equitySplit = 0.5,
    this.preMoneyValuation = 1800000,
  });

  factory DealConfig.fromJson(Map<String, dynamic> json) => DealConfig(
    ticketEur: (json['ticketEur'] as num?)?.toDouble() ?? 300000,
    structureType: StructureType.values.firstWhere(
      (e) => e.name == json['structureType'],
      orElse: () => StructureType.equity,
    ),
    equitySplit: (json['equitySplit'] as num?)?.toDouble() ?? 0.5,
    preMoneyValuation: (json['preMoneyValuation'] as num?)?.toDouble() ?? 1800000,
  );

  double ticketEur;
  StructureType structureType;
  double equitySplit;
  double preMoneyValuation;

  double get postMoneyValuation => preMoneyValuation + ticketEur;
  double get equityPercent => ticketEur / postMoneyValuation * 100;
  double get equityAmount => switch (structureType) {
    StructureType.equity => ticketEur,
    StructureType.safe => 0,
    StructureType.equityPlusConvertible => ticketEur * equitySplit,
  };
  double get convertibleAmount => switch (structureType) {
    StructureType.equity => 0,
    StructureType.safe => ticketEur,
    StructureType.equityPlusConvertible => ticketEur * (1 - equitySplit),
  };
  bool get isSafe => structureType == StructureType.safe;
  double get equityPercentActual => equityAmount > 0
      ? equityAmount / (preMoneyValuation + equityAmount) * 100
      : 0;

  Map<String, dynamic> toJson() => {
    'ticketEur': ticketEur,
    'structureType': structureType.name,
    'equitySplit': equitySplit,
    'preMoneyValuation': preMoneyValuation,
  };
}

enum StructureType { equity, safe, equityPlusConvertible }
