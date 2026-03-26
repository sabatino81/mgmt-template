class CustomCondition {
  const CustomCondition({required this.name, this.description = ''});

  factory CustomCondition.fromJson(Map<String, dynamic> json) => CustomCondition(
    name: json['name'] as String? ?? '',
    description: json['description'] as String? ?? '',
  );

  final String name;
  final String description;

  Map<String, dynamic> toJson() => {'name': name, 'description': description};
}

class SpecialOptions {
  SpecialOptions({
    // ── Economiche ──
    this.earlyBirdEnabled = false,
    this.earlyBirdDiscount = 0.10,
    this.proRataEnabled = false,
    this.proRataTicket = 250000,
    this.revenueKickerEnabled = false,
    this.revenueKickerArrTarget = 2000000,
    this.revenueKickerDiscount = 0.05,
    this.strategicBonusEnabled = false,
    this.strategicBonusPercent = 0.0075,
    this.coInvestmentEnabled = false,
    this.coInvestmentTicket = 500000,
    this.warrantEnabled = false,
    this.warrantPercent = 2.0,
    this.warrantStrikePreMoney = 3000000,
    this.warrantWindowMonths = 12,
    this.nextRoundDiscountEnabled = false,
    this.nextRoundDiscountPercent = 10.0,
    // ── Protezione ──
    this.antiDilutionEnabled = false,
    this.antiDilutionType = 'weighted_average',
    this.lpParticipating = false,
    this.dragAlongEnabled = false,
    this.dragAlongThreshold = 66,
    this.dragAlongMinExit = 20000000,
    this.dragAlongFundVeto = false,
    this.tagAlongEnabled = false,
    this.tagAlongThreshold = 20,
    this.mfnEnabled = false,
    this.payToPlayEnabled = false,
    this.redemptionEnabled = false,
    this.redemptionYears = 6,
    this.redemptionInterest = 0.06,
    this.keyManEnabled = false,
    this.keyManCoversSabatino = true,
    this.keyManCoversGennaro = true,
    this.keyManMinCommitment = 80,
    this.keyManConsequence = 'vesting_accel',
    this.noShopEnabled = false,
    this.noShopDays = 60,
    this.ipAssignmentEnabled = false,
    this.founderLockUpEnabled = false,
    this.founderLockUpYears = 3,
    // ── Governance ──
    this.infoRightsEnabled = false,
    this.infoRightsPremium = false,
    this.infoRightsPremiumThreshold = 500000,
    this.boardObserverEnabled = false,
    this.vestingEnabled = false,
    this.vestingYears = 4,
    this.vestingCliffMonths = 12,
    this.vestingSchedule = 'mensile',
    this.vestingBadLeaver = 'societa',
    this.rofrEnabled = false,
    this.conversionRightsEnabled = false,
    this.conversionRatio = 1.0,
    this.protectiveProvisionsEnabled = false,
    this.vetoNewShares = true,
    this.vetoDebtAbove = 100000,
    this.vetoAssetSale = true,
    this.vetoBusinessChange = true,
    this.vetoCLevel = true,
    this.vetoDividends = false,
    this.vetoExpenseAbove = 50000,
    this.reservedMattersEnabled = false,
    this.rmStatuteChange = true,
    this.rmMergerAcquisition = true,
    this.rmVoluntaryLiquidation = true,
    this.reportingEnabled = false,
    this.reportMonthly = true,
    this.reportQuarterly = true,
    this.reportAnnualCertified = true,
    this.reportBudgetApproval = false,
    this.reportMaterialEvents = true,
    this.dnoInsuranceEnabled = false,
    // ── Custom conditions ──
    List<CustomCondition>? customEconomiche,
    List<CustomCondition>? customProtezione,
    List<CustomCondition>? customGovernance,
  }) : customEconomiche = customEconomiche ?? [],
       customProtezione = customProtezione ?? [],
       customGovernance = customGovernance ?? [];

  // ── Economiche ──
  bool earlyBirdEnabled;
  double earlyBirdDiscount;
  bool proRataEnabled;
  double proRataTicket;
  bool revenueKickerEnabled;
  double revenueKickerArrTarget;
  double revenueKickerDiscount;
  bool strategicBonusEnabled;
  double strategicBonusPercent;
  bool coInvestmentEnabled;
  double coInvestmentTicket;
  bool warrantEnabled;
  double warrantPercent;
  double warrantStrikePreMoney;
  int warrantWindowMonths;
  bool nextRoundDiscountEnabled;
  double nextRoundDiscountPercent;

  // ── Protezione ──
  bool antiDilutionEnabled;
  String antiDilutionType;
  bool lpParticipating;
  bool dragAlongEnabled;
  double dragAlongThreshold;
  double dragAlongMinExit;
  bool dragAlongFundVeto;
  bool tagAlongEnabled;
  double tagAlongThreshold;
  bool mfnEnabled;
  bool payToPlayEnabled;
  bool redemptionEnabled;
  int redemptionYears;
  double redemptionInterest;
  bool keyManEnabled;
  bool keyManCoversSabatino;
  bool keyManCoversGennaro;
  double keyManMinCommitment;
  String keyManConsequence;
  bool noShopEnabled;
  int noShopDays;
  bool ipAssignmentEnabled;
  bool founderLockUpEnabled;
  int founderLockUpYears;

  // ── Governance ──
  bool infoRightsEnabled;
  bool infoRightsPremium;
  double infoRightsPremiumThreshold;
  bool boardObserverEnabled;
  bool vestingEnabled;
  int vestingYears;
  int vestingCliffMonths;
  String vestingSchedule;
  String vestingBadLeaver;
  bool rofrEnabled;
  bool conversionRightsEnabled;
  double conversionRatio;
  bool protectiveProvisionsEnabled;
  bool vetoNewShares;
  double vetoDebtAbove;
  bool vetoAssetSale;
  bool vetoBusinessChange;
  bool vetoCLevel;
  bool vetoDividends;
  double vetoExpenseAbove;
  bool reservedMattersEnabled;
  bool rmStatuteChange;
  bool rmMergerAcquisition;
  bool rmVoluntaryLiquidation;
  bool reportingEnabled;
  bool reportMonthly;
  bool reportQuarterly;
  bool reportAnnualCertified;
  bool reportBudgetApproval;
  bool reportMaterialEvents;
  bool dnoInsuranceEnabled;

  // ── Custom conditions ──
  List<CustomCondition> customEconomiche;
  List<CustomCondition> customProtezione;
  List<CustomCondition> customGovernance;

  static List<CustomCondition> _parseConditions(dynamic v) =>
      (v as List<dynamic>?)?.map((e) => CustomCondition.fromJson(e as Map<String, dynamic>)).toList() ?? [];

  factory SpecialOptions.fromJson(Map<String, dynamic> j) => SpecialOptions(
    earlyBirdEnabled: j['earlyBirdEnabled'] as bool? ?? false,
    earlyBirdDiscount: (j['earlyBirdDiscount'] as num?)?.toDouble() ?? 0.10,
    proRataEnabled: j['proRataEnabled'] as bool? ?? false,
    proRataTicket: (j['proRataTicket'] as num?)?.toDouble() ?? 250000,
    revenueKickerEnabled: j['revenueKickerEnabled'] as bool? ?? false,
    revenueKickerArrTarget: (j['revenueKickerArrTarget'] as num?)?.toDouble() ?? 2000000,
    revenueKickerDiscount: (j['revenueKickerDiscount'] as num?)?.toDouble() ?? 0.05,
    strategicBonusEnabled: j['strategicBonusEnabled'] as bool? ?? false,
    strategicBonusPercent: (j['strategicBonusPercent'] as num?)?.toDouble() ?? 0.0075,
    coInvestmentEnabled: j['coInvestmentEnabled'] as bool? ?? false,
    coInvestmentTicket: (j['coInvestmentTicket'] as num?)?.toDouble() ?? 500000,
    warrantEnabled: j['warrantEnabled'] as bool? ?? false,
    warrantPercent: (j['warrantPercent'] as num?)?.toDouble() ?? 2.0,
    warrantStrikePreMoney: (j['warrantStrikePreMoney'] as num?)?.toDouble() ?? 3000000,
    warrantWindowMonths: (j['warrantWindowMonths'] as num?)?.toInt() ?? 12,
    nextRoundDiscountEnabled: j['nextRoundDiscountEnabled'] as bool? ?? false,
    nextRoundDiscountPercent: (j['nextRoundDiscountPercent'] as num?)?.toDouble() ?? 10.0,
    antiDilutionEnabled: j['antiDilutionEnabled'] as bool? ?? false,
    antiDilutionType: j['antiDilutionType'] as String? ?? 'weighted_average',
    lpParticipating: j['lpParticipating'] as bool? ?? false,
    dragAlongEnabled: j['dragAlongEnabled'] as bool? ?? false,
    dragAlongThreshold: (j['dragAlongThreshold'] as num?)?.toDouble() ?? 66,
    dragAlongMinExit: (j['dragAlongMinExit'] as num?)?.toDouble() ?? 20000000,
    dragAlongFundVeto: j['dragAlongFundVeto'] as bool? ?? false,
    tagAlongEnabled: j['tagAlongEnabled'] as bool? ?? false,
    tagAlongThreshold: (j['tagAlongThreshold'] as num?)?.toDouble() ?? 20,
    mfnEnabled: j['mfnEnabled'] as bool? ?? false,
    payToPlayEnabled: j['payToPlayEnabled'] as bool? ?? false,
    redemptionEnabled: j['redemptionEnabled'] as bool? ?? false,
    redemptionYears: (j['redemptionYears'] as num?)?.toInt() ?? 6,
    redemptionInterest: (j['redemptionInterest'] as num?)?.toDouble() ?? 0.06,
    keyManEnabled: j['keyManEnabled'] as bool? ?? false,
    keyManCoversSabatino: j['keyManCoversSabatino'] as bool? ?? true,
    keyManCoversGennaro: j['keyManCoversGennaro'] as bool? ?? true,
    keyManMinCommitment: (j['keyManMinCommitment'] as num?)?.toDouble() ?? 80,
    keyManConsequence: j['keyManConsequence'] as String? ?? 'vesting_accel',
    noShopEnabled: j['noShopEnabled'] as bool? ?? false,
    noShopDays: (j['noShopDays'] as num?)?.toInt() ?? 60,
    ipAssignmentEnabled: j['ipAssignmentEnabled'] as bool? ?? false,
    founderLockUpEnabled: j['founderLockUpEnabled'] as bool? ?? false,
    founderLockUpYears: (j['founderLockUpYears'] as num?)?.toInt() ?? 3,
    infoRightsEnabled: j['infoRightsEnabled'] as bool? ?? false,
    infoRightsPremium: j['infoRightsPremium'] as bool? ?? false,
    infoRightsPremiumThreshold: (j['infoRightsPremiumThreshold'] as num?)?.toDouble() ?? 500000,
    boardObserverEnabled: j['boardObserverEnabled'] as bool? ?? false,
    vestingEnabled: j['vestingEnabled'] as bool? ?? false,
    vestingYears: (j['vestingYears'] as num?)?.toInt() ?? 4,
    vestingCliffMonths: (j['vestingCliffMonths'] as num?)?.toInt() ?? 12,
    vestingSchedule: j['vestingSchedule'] as String? ?? 'mensile',
    vestingBadLeaver: j['vestingBadLeaver'] as String? ?? 'societa',
    rofrEnabled: j['rofrEnabled'] as bool? ?? false,
    conversionRightsEnabled: j['conversionRightsEnabled'] as bool? ?? false,
    conversionRatio: (j['conversionRatio'] as num?)?.toDouble() ?? 1.0,
    protectiveProvisionsEnabled: j['protectiveProvisionsEnabled'] as bool? ?? false,
    vetoNewShares: j['vetoNewShares'] as bool? ?? true,
    vetoDebtAbove: (j['vetoDebtAbove'] as num?)?.toDouble() ?? 100000,
    vetoAssetSale: j['vetoAssetSale'] as bool? ?? true,
    vetoBusinessChange: j['vetoBusinessChange'] as bool? ?? true,
    vetoCLevel: j['vetoCLevel'] as bool? ?? true,
    vetoDividends: j['vetoDividends'] as bool? ?? false,
    vetoExpenseAbove: (j['vetoExpenseAbove'] as num?)?.toDouble() ?? 50000,
    reservedMattersEnabled: j['reservedMattersEnabled'] as bool? ?? false,
    rmStatuteChange: j['rmStatuteChange'] as bool? ?? true,
    rmMergerAcquisition: j['rmMergerAcquisition'] as bool? ?? true,
    rmVoluntaryLiquidation: j['rmVoluntaryLiquidation'] as bool? ?? true,
    reportingEnabled: j['reportingEnabled'] as bool? ?? false,
    reportMonthly: j['reportMonthly'] as bool? ?? true,
    reportQuarterly: j['reportQuarterly'] as bool? ?? true,
    reportAnnualCertified: j['reportAnnualCertified'] as bool? ?? true,
    reportBudgetApproval: j['reportBudgetApproval'] as bool? ?? false,
    reportMaterialEvents: j['reportMaterialEvents'] as bool? ?? true,
    dnoInsuranceEnabled: j['dnoInsuranceEnabled'] as bool? ?? false,
    customEconomiche: _parseConditions(j['customEconomiche']),
    customProtezione: _parseConditions(j['customProtezione']),
    customGovernance: _parseConditions(j['customGovernance']),
  );

  Map<String, dynamic> toJson() => {
    'earlyBirdEnabled': earlyBirdEnabled, 'earlyBirdDiscount': earlyBirdDiscount,
    'proRataEnabled': proRataEnabled, 'proRataTicket': proRataTicket,
    'revenueKickerEnabled': revenueKickerEnabled, 'revenueKickerArrTarget': revenueKickerArrTarget,
    'revenueKickerDiscount': revenueKickerDiscount,
    'strategicBonusEnabled': strategicBonusEnabled, 'strategicBonusPercent': strategicBonusPercent,
    'coInvestmentEnabled': coInvestmentEnabled, 'coInvestmentTicket': coInvestmentTicket,
    'warrantEnabled': warrantEnabled, 'warrantPercent': warrantPercent,
    'warrantStrikePreMoney': warrantStrikePreMoney, 'warrantWindowMonths': warrantWindowMonths,
    'nextRoundDiscountEnabled': nextRoundDiscountEnabled, 'nextRoundDiscountPercent': nextRoundDiscountPercent,
    'antiDilutionEnabled': antiDilutionEnabled, 'antiDilutionType': antiDilutionType,
    'lpParticipating': lpParticipating,
    'dragAlongEnabled': dragAlongEnabled, 'dragAlongThreshold': dragAlongThreshold,
    'dragAlongMinExit': dragAlongMinExit, 'dragAlongFundVeto': dragAlongFundVeto,
    'tagAlongEnabled': tagAlongEnabled, 'tagAlongThreshold': tagAlongThreshold,
    'mfnEnabled': mfnEnabled, 'payToPlayEnabled': payToPlayEnabled,
    'redemptionEnabled': redemptionEnabled, 'redemptionYears': redemptionYears, 'redemptionInterest': redemptionInterest,
    'keyManEnabled': keyManEnabled, 'keyManCoversSabatino': keyManCoversSabatino,
    'keyManCoversGennaro': keyManCoversGennaro, 'keyManMinCommitment': keyManMinCommitment,
    'keyManConsequence': keyManConsequence,
    'noShopEnabled': noShopEnabled, 'noShopDays': noShopDays,
    'ipAssignmentEnabled': ipAssignmentEnabled,
    'founderLockUpEnabled': founderLockUpEnabled, 'founderLockUpYears': founderLockUpYears,
    'infoRightsEnabled': infoRightsEnabled, 'infoRightsPremium': infoRightsPremium,
    'infoRightsPremiumThreshold': infoRightsPremiumThreshold,
    'boardObserverEnabled': boardObserverEnabled,
    'vestingEnabled': vestingEnabled, 'vestingYears': vestingYears,
    'vestingCliffMonths': vestingCliffMonths, 'vestingSchedule': vestingSchedule,
    'vestingBadLeaver': vestingBadLeaver,
    'rofrEnabled': rofrEnabled,
    'conversionRightsEnabled': conversionRightsEnabled, 'conversionRatio': conversionRatio,
    'protectiveProvisionsEnabled': protectiveProvisionsEnabled,
    'vetoNewShares': vetoNewShares, 'vetoDebtAbove': vetoDebtAbove,
    'vetoAssetSale': vetoAssetSale, 'vetoBusinessChange': vetoBusinessChange,
    'vetoCLevel': vetoCLevel, 'vetoDividends': vetoDividends, 'vetoExpenseAbove': vetoExpenseAbove,
    'reservedMattersEnabled': reservedMattersEnabled,
    'rmStatuteChange': rmStatuteChange, 'rmMergerAcquisition': rmMergerAcquisition,
    'rmVoluntaryLiquidation': rmVoluntaryLiquidation,
    'reportingEnabled': reportingEnabled, 'reportMonthly': reportMonthly,
    'reportQuarterly': reportQuarterly, 'reportAnnualCertified': reportAnnualCertified,
    'reportBudgetApproval': reportBudgetApproval, 'reportMaterialEvents': reportMaterialEvents,
    'dnoInsuranceEnabled': dnoInsuranceEnabled,
    'customEconomiche': customEconomiche.map((c) => c.toJson()).toList(),
    'customProtezione': customProtezione.map((c) => c.toJson()).toList(),
    'customGovernance': customGovernance.map((c) => c.toJson()).toList(),
  };

  SpecialOptions copyWith({
    bool? earlyBirdEnabled,
    double? earlyBirdDiscount,
    bool? proRataEnabled,
    double? proRataTicket,
    bool? revenueKickerEnabled,
    double? revenueKickerArrTarget,
    double? revenueKickerDiscount,
    bool? strategicBonusEnabled,
    double? strategicBonusPercent,
    bool? coInvestmentEnabled,
    double? coInvestmentTicket,
    bool? warrantEnabled,
    double? warrantPercent,
    double? warrantStrikePreMoney,
    int? warrantWindowMonths,
    bool? nextRoundDiscountEnabled,
    double? nextRoundDiscountPercent,
    bool? antiDilutionEnabled,
    String? antiDilutionType,
    bool? lpParticipating,
    bool? dragAlongEnabled,
    double? dragAlongThreshold,
    double? dragAlongMinExit,
    bool? dragAlongFundVeto,
    bool? tagAlongEnabled,
    double? tagAlongThreshold,
    bool? mfnEnabled,
    bool? payToPlayEnabled,
    bool? redemptionEnabled,
    int? redemptionYears,
    double? redemptionInterest,
    bool? keyManEnabled,
    bool? keyManCoversSabatino,
    bool? keyManCoversGennaro,
    double? keyManMinCommitment,
    String? keyManConsequence,
    bool? noShopEnabled,
    int? noShopDays,
    bool? ipAssignmentEnabled,
    bool? founderLockUpEnabled,
    int? founderLockUpYears,
    bool? infoRightsEnabled,
    bool? infoRightsPremium,
    double? infoRightsPremiumThreshold,
    bool? boardObserverEnabled,
    bool? vestingEnabled,
    int? vestingYears,
    int? vestingCliffMonths,
    String? vestingSchedule,
    String? vestingBadLeaver,
    bool? rofrEnabled,
    bool? conversionRightsEnabled,
    double? conversionRatio,
    bool? protectiveProvisionsEnabled,
    bool? vetoNewShares,
    double? vetoDebtAbove,
    bool? vetoAssetSale,
    bool? vetoBusinessChange,
    bool? vetoCLevel,
    bool? vetoDividends,
    double? vetoExpenseAbove,
    bool? reservedMattersEnabled,
    bool? rmStatuteChange,
    bool? rmMergerAcquisition,
    bool? rmVoluntaryLiquidation,
    bool? reportingEnabled,
    bool? reportMonthly,
    bool? reportQuarterly,
    bool? reportAnnualCertified,
    bool? reportBudgetApproval,
    bool? reportMaterialEvents,
    bool? dnoInsuranceEnabled,
    List<CustomCondition>? customEconomiche,
    List<CustomCondition>? customProtezione,
    List<CustomCondition>? customGovernance,
  }) {
    return SpecialOptions(
      earlyBirdEnabled: earlyBirdEnabled ?? this.earlyBirdEnabled,
      earlyBirdDiscount: earlyBirdDiscount ?? this.earlyBirdDiscount,
      proRataEnabled: proRataEnabled ?? this.proRataEnabled,
      proRataTicket: proRataTicket ?? this.proRataTicket,
      revenueKickerEnabled: revenueKickerEnabled ?? this.revenueKickerEnabled,
      revenueKickerArrTarget: revenueKickerArrTarget ?? this.revenueKickerArrTarget,
      revenueKickerDiscount: revenueKickerDiscount ?? this.revenueKickerDiscount,
      strategicBonusEnabled: strategicBonusEnabled ?? this.strategicBonusEnabled,
      strategicBonusPercent: strategicBonusPercent ?? this.strategicBonusPercent,
      coInvestmentEnabled: coInvestmentEnabled ?? this.coInvestmentEnabled,
      coInvestmentTicket: coInvestmentTicket ?? this.coInvestmentTicket,
      warrantEnabled: warrantEnabled ?? this.warrantEnabled,
      warrantPercent: warrantPercent ?? this.warrantPercent,
      warrantStrikePreMoney: warrantStrikePreMoney ?? this.warrantStrikePreMoney,
      warrantWindowMonths: warrantWindowMonths ?? this.warrantWindowMonths,
      nextRoundDiscountEnabled: nextRoundDiscountEnabled ?? this.nextRoundDiscountEnabled,
      nextRoundDiscountPercent: nextRoundDiscountPercent ?? this.nextRoundDiscountPercent,
      antiDilutionEnabled: antiDilutionEnabled ?? this.antiDilutionEnabled,
      antiDilutionType: antiDilutionType ?? this.antiDilutionType,
      lpParticipating: lpParticipating ?? this.lpParticipating,
      dragAlongEnabled: dragAlongEnabled ?? this.dragAlongEnabled,
      dragAlongThreshold: dragAlongThreshold ?? this.dragAlongThreshold,
      dragAlongMinExit: dragAlongMinExit ?? this.dragAlongMinExit,
      dragAlongFundVeto: dragAlongFundVeto ?? this.dragAlongFundVeto,
      tagAlongEnabled: tagAlongEnabled ?? this.tagAlongEnabled,
      tagAlongThreshold: tagAlongThreshold ?? this.tagAlongThreshold,
      mfnEnabled: mfnEnabled ?? this.mfnEnabled,
      payToPlayEnabled: payToPlayEnabled ?? this.payToPlayEnabled,
      redemptionEnabled: redemptionEnabled ?? this.redemptionEnabled,
      redemptionYears: redemptionYears ?? this.redemptionYears,
      redemptionInterest: redemptionInterest ?? this.redemptionInterest,
      keyManEnabled: keyManEnabled ?? this.keyManEnabled,
      keyManCoversSabatino: keyManCoversSabatino ?? this.keyManCoversSabatino,
      keyManCoversGennaro: keyManCoversGennaro ?? this.keyManCoversGennaro,
      keyManMinCommitment: keyManMinCommitment ?? this.keyManMinCommitment,
      keyManConsequence: keyManConsequence ?? this.keyManConsequence,
      noShopEnabled: noShopEnabled ?? this.noShopEnabled,
      noShopDays: noShopDays ?? this.noShopDays,
      ipAssignmentEnabled: ipAssignmentEnabled ?? this.ipAssignmentEnabled,
      founderLockUpEnabled: founderLockUpEnabled ?? this.founderLockUpEnabled,
      founderLockUpYears: founderLockUpYears ?? this.founderLockUpYears,
      infoRightsEnabled: infoRightsEnabled ?? this.infoRightsEnabled,
      infoRightsPremium: infoRightsPremium ?? this.infoRightsPremium,
      infoRightsPremiumThreshold: infoRightsPremiumThreshold ?? this.infoRightsPremiumThreshold,
      boardObserverEnabled: boardObserverEnabled ?? this.boardObserverEnabled,
      vestingEnabled: vestingEnabled ?? this.vestingEnabled,
      vestingYears: vestingYears ?? this.vestingYears,
      vestingCliffMonths: vestingCliffMonths ?? this.vestingCliffMonths,
      vestingSchedule: vestingSchedule ?? this.vestingSchedule,
      vestingBadLeaver: vestingBadLeaver ?? this.vestingBadLeaver,
      rofrEnabled: rofrEnabled ?? this.rofrEnabled,
      conversionRightsEnabled: conversionRightsEnabled ?? this.conversionRightsEnabled,
      conversionRatio: conversionRatio ?? this.conversionRatio,
      protectiveProvisionsEnabled: protectiveProvisionsEnabled ?? this.protectiveProvisionsEnabled,
      vetoNewShares: vetoNewShares ?? this.vetoNewShares,
      vetoDebtAbove: vetoDebtAbove ?? this.vetoDebtAbove,
      vetoAssetSale: vetoAssetSale ?? this.vetoAssetSale,
      vetoBusinessChange: vetoBusinessChange ?? this.vetoBusinessChange,
      vetoCLevel: vetoCLevel ?? this.vetoCLevel,
      vetoDividends: vetoDividends ?? this.vetoDividends,
      vetoExpenseAbove: vetoExpenseAbove ?? this.vetoExpenseAbove,
      reservedMattersEnabled: reservedMattersEnabled ?? this.reservedMattersEnabled,
      rmStatuteChange: rmStatuteChange ?? this.rmStatuteChange,
      rmMergerAcquisition: rmMergerAcquisition ?? this.rmMergerAcquisition,
      rmVoluntaryLiquidation: rmVoluntaryLiquidation ?? this.rmVoluntaryLiquidation,
      reportingEnabled: reportingEnabled ?? this.reportingEnabled,
      reportMonthly: reportMonthly ?? this.reportMonthly,
      reportQuarterly: reportQuarterly ?? this.reportQuarterly,
      reportAnnualCertified: reportAnnualCertified ?? this.reportAnnualCertified,
      reportBudgetApproval: reportBudgetApproval ?? this.reportBudgetApproval,
      reportMaterialEvents: reportMaterialEvents ?? this.reportMaterialEvents,
      dnoInsuranceEnabled: dnoInsuranceEnabled ?? this.dnoInsuranceEnabled,
      customEconomiche: customEconomiche ?? List.of(this.customEconomiche),
      customProtezione: customProtezione ?? List.of(this.customProtezione),
      customGovernance: customGovernance ?? List.of(this.customGovernance),
    );
  }
}
