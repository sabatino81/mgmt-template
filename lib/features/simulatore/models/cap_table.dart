class CapTableEntry {
  const CapTableEntry({
    required this.name,
    required this.shares,
    required this.percent,
    this.investedAmount = 0,
  });

  final String name;
  final double shares;
  final double percent;
  final double investedAmount;
}

class CapTableStage {
  const CapTableStage({
    required this.stageName,
    required this.entries,
    this.preMoneyValuation = 0,
    this.raised = 0,
  });

  final String stageName;
  final List<CapTableEntry> entries;
  final double preMoneyValuation;
  final double raised;

  double get postMoneyValuation => preMoneyValuation + raised;

  double? percentFor(String name) {
    try {
      return entries.firstWhere((e) => e.name == name).percent;
    } on Object {
      return null;
    }
  }
}

class CapTableEvolution {
  CapTableEvolution({
    required this.holdingPercent,
    required this.holdingSabatino,
    required this.holdingGennaro,
    required this.fundEquityPercent,
    required this.fundConvertiblePercent,
    this.esopPercent = 10,
    this.seedRaise = 2500000,
    this.seedPreMoney = 12000000,
    this.seriesARaise = 8000000,
    this.seriesAPreMoney = 40000000,
  });

  factory CapTableEvolution.fromJson(Map<String, dynamic> json) => CapTableEvolution(
    holdingPercent: (json['holdingPercent'] as num?)?.toDouble() ?? 100,
    holdingSabatino: (json['holdingSabatino'] as num?)?.toDouble() ?? 0.6,
    holdingGennaro: (json['holdingGennaro'] as num?)?.toDouble() ?? 0.4,
    fundEquityPercent: (json['fundEquityPercent'] as num?)?.toDouble() ?? 0,
    fundConvertiblePercent: (json['fundConvertiblePercent'] as num?)?.toDouble() ?? 0,
    esopPercent: (json['esopPercent'] as num?)?.toDouble() ?? 10,
    seedRaise: (json['seedRaise'] as num?)?.toDouble() ?? 2500000,
    seedPreMoney: (json['seedPreMoney'] as num?)?.toDouble() ?? 12000000,
    seriesARaise: (json['seriesARaise'] as num?)?.toDouble() ?? 8000000,
    seriesAPreMoney: (json['seriesAPreMoney'] as num?)?.toDouble() ?? 40000000,
  );

  double holdingPercent;
  double holdingSabatino;
  double holdingGennaro;
  double fundEquityPercent;
  double fundConvertiblePercent;
  double esopPercent;
  double seedRaise;
  double seedPreMoney;
  double seriesARaise;
  double seriesAPreMoney;

  Map<String, dynamic> toJson() => {
    'holdingPercent': holdingPercent,
    'holdingSabatino': holdingSabatino,
    'holdingGennaro': holdingGennaro,
    'fundEquityPercent': fundEquityPercent,
    'fundConvertiblePercent': fundConvertiblePercent,
    'esopPercent': esopPercent,
    'seedRaise': seedRaise,
    'seedPreMoney': seedPreMoney,
    'seriesARaise': seriesARaise,
    'seriesAPreMoney': seriesAPreMoney,
  };

  CapTableEvolution copyWith({
    double? holdingPercent,
    double? holdingSabatino,
    double? holdingGennaro,
    double? fundEquityPercent,
    double? fundConvertiblePercent,
    double? esopPercent,
    double? seedRaise,
    double? seedPreMoney,
    double? seriesARaise,
    double? seriesAPreMoney,
  }) {
    return CapTableEvolution(
      holdingPercent: holdingPercent ?? this.holdingPercent,
      holdingSabatino: holdingSabatino ?? this.holdingSabatino,
      holdingGennaro: holdingGennaro ?? this.holdingGennaro,
      fundEquityPercent: fundEquityPercent ?? this.fundEquityPercent,
      fundConvertiblePercent: fundConvertiblePercent ?? this.fundConvertiblePercent,
      esopPercent: esopPercent ?? this.esopPercent,
      seedRaise: seedRaise ?? this.seedRaise,
      seedPreMoney: seedPreMoney ?? this.seedPreMoney,
      seriesARaise: seriesARaise ?? this.seriesARaise,
      seriesAPreMoney: seriesAPreMoney ?? this.seriesAPreMoney,
    );
  }

  List<CapTableStage> computeStages({double dealPreMoney = 0}) {
    // Stage 1: Pre-money (Holding only)
    final preMoney = CapTableStage(
      stageName: 'Pre-Money',
      preMoneyValuation: dealPreMoney,
      entries: [
        const CapTableEntry(name: 'Holding', shares: 100, percent: 100),
      ],
    );

    // Stage 2: Post Pre-Seed
    final fundTotal = fundEquityPercent;
    final holdingPostPreSeed = 100 - fundTotal - esopPercent;
    final preSeedPostMoney = dealPreMoney > 0
        ? dealPreMoney / (1 - fundTotal / 100)
        : 0.0;
    final postPreSeed = CapTableStage(
      stageName: 'Post Pre-Seed',
      preMoneyValuation: dealPreMoney,
      raised: preSeedPostMoney - dealPreMoney,
      entries: [
        CapTableEntry(
          name: 'Holding',
          shares: holdingPostPreSeed,
          percent: holdingPostPreSeed,
        ),
        CapTableEntry(
          name: 'Fondo Pre-Seed',
          shares: fundTotal,
          percent: fundTotal,
        ),
        CapTableEntry(
          name: 'ESOP',
          shares: esopPercent,
          percent: esopPercent,
        ),
      ],
    );

    // Stage 3: Post Seed (convertible converts here)
    final seedDilution = seedRaise / (seedPreMoney + seedRaise) * 100;
    final convertibleDilution = fundConvertiblePercent;
    final remainingAfterSeed = 100 - seedDilution - convertibleDilution;
    final scale = remainingAfterSeed / 100;

    final postSeed = CapTableStage(
      stageName: 'Post Seed',
      preMoneyValuation: seedPreMoney,
      raised: seedRaise,
      entries: [
        CapTableEntry(
          name: 'Holding',
          shares: holdingPostPreSeed * scale,
          percent: holdingPostPreSeed * scale,
        ),
        CapTableEntry(
          name: 'Fondo Pre-Seed (Equity)',
          shares: fundTotal * scale,
          percent: fundTotal * scale,
        ),
        CapTableEntry(
          name: 'Fondo Pre-Seed (Conv.)',
          shares: convertibleDilution,
          percent: convertibleDilution,
        ),
        CapTableEntry(
          name: 'Investitori Seed',
          shares: seedDilution,
          percent: seedDilution,
        ),
        CapTableEntry(
          name: 'ESOP',
          shares: esopPercent * scale,
          percent: esopPercent * scale,
        ),
      ],
    );

    // Stage 4: Post Series A
    final seriesADilution =
        seriesARaise / (seriesAPreMoney + seriesARaise) * 100;
    final remainingAfterA = 100 - seriesADilution;
    final scaleA = remainingAfterA / 100;

    // Separate ESOP from other entries so we can place it last
    final postSeedNoEsop = postSeed.entries.where((e) => e.name != 'ESOP');
    final postSeedEsop = postSeed.entries.where((e) => e.name == 'ESOP');

    final postSeriesA = CapTableStage(
      stageName: 'Post Series A',
      preMoneyValuation: seriesAPreMoney,
      raised: seriesARaise,
      entries: [
        ...postSeedNoEsop.map(
          (e) => CapTableEntry(
            name: e.name,
            shares: e.shares * scaleA,
            percent: e.percent * scaleA,
            investedAmount: e.investedAmount,
          ),
        ),
        CapTableEntry(
          name: 'Investitori Series A',
          shares: seriesADilution,
          percent: seriesADilution,
          investedAmount: seriesARaise,
        ),
        ...postSeedEsop.map(
          (e) => CapTableEntry(
            name: e.name,
            shares: e.shares * scaleA,
            percent: e.percent * scaleA,
            investedAmount: e.investedAmount,
          ),
        ),
      ],
    );

    return [preMoney, postPreSeed, postSeed, postSeriesA];
  }
}
