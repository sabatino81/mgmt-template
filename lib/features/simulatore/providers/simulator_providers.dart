import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

export 'package:mgmt_template/core/rbac/role_provider.dart';

import 'package:mgmt_template/features/simulatore/models/deal_config.dart';
import 'package:mgmt_template/features/simulatore/models/convertible_params.dart';
import 'package:mgmt_template/features/simulatore/models/growth_scenario.dart';
import 'package:mgmt_template/features/simulatore/models/exit_params.dart';
import 'package:mgmt_template/features/simulatore/models/special_options.dart';
import 'package:mgmt_template/features/simulatore/models/cap_table.dart';
import 'package:mgmt_template/features/simulatore/models/saved_scenario.dart';
import 'package:mgmt_template/features/simulatore/engine/simulator_engine.dart';
import 'package:mgmt_template/features/simulatore/data/simulation_repository.dart';

// --- Notifier classes for mutable state ---

class DealConfigNotifier extends Notifier<DealConfig> {
  @override
  DealConfig build() => DealConfig();

  void updateTicket(double value) {
    state = DealConfig(
      ticketEur: value,
      structureType: state.structureType,
      equitySplit: state.equitySplit,
      preMoneyValuation: state.preMoneyValuation,
    );
  }

  void updateStructure(StructureType type) {
    state = DealConfig(
      ticketEur: state.ticketEur,
      structureType: type,
      equitySplit: state.equitySplit,
      preMoneyValuation: state.preMoneyValuation,
    );
  }

  void updateEquitySplit(double value) {
    state = DealConfig(
      ticketEur: state.ticketEur,
      structureType: state.structureType,
      equitySplit: value,
      preMoneyValuation: state.preMoneyValuation,
    );
  }

  void updatePreMoneyValuation(double value) {
    state = DealConfig(
      ticketEur: state.ticketEur,
      structureType: state.structureType,
      equitySplit: state.equitySplit,
      preMoneyValuation: value,
    );
  }

  void loadFromJson(Map<String, dynamic> json) {
    state = DealConfig.fromJson(json);
  }
}

class ConvertibleParamsNotifier extends Notifier<ConvertibleParams> {
  @override
  ConvertibleParams build() => ConvertibleParams();

  void updateDiscountRate(double value) {
    state = ConvertibleParams(
      discountRate: value,
      valuationCap: state.valuationCap,
      interestRate: state.interestRate,
      maturityMonths: state.maturityMonths,
    );
  }

  void updateValuationCap(double value) {
    state = ConvertibleParams(
      discountRate: state.discountRate,
      valuationCap: value,
      interestRate: state.interestRate,
      maturityMonths: state.maturityMonths,
    );
  }

  void updateInterestRate(double value) {
    state = ConvertibleParams(
      discountRate: state.discountRate,
      valuationCap: state.valuationCap,
      interestRate: value,
      maturityMonths: state.maturityMonths,
    );
  }

  void updateMaturityMonths(int value) {
    state = ConvertibleParams(
      discountRate: state.discountRate,
      valuationCap: state.valuationCap,
      interestRate: state.interestRate,
      maturityMonths: value,
    );
  }

  void loadFromJson(Map<String, dynamic> json) {
    state = ConvertibleParams.fromJson(json);
  }
}

class ActiveScenarioNotifier extends Notifier<GrowthScenario> {
  @override
  GrowthScenario build() => GrowthScenario.base();

  void selectPreset(String preset) {
    switch (preset) {
      case 'conservative':
        state = GrowthScenario.conservative();
      case 'base':
        state = GrowthScenario.base();
      case 'optimistic':
        state = GrowthScenario.optimistic();
    }
  }

  void updateUserGrowth(double value) {
    state = state.copyWith(userGrowthRate: value / 100);
  }

  void updateChurn(double value) {
    state = state.copyWith(monthlyChurn: value / 100);
  }

  void updateInitialUsers(double value) {
    state = state.copyWith(usersYear1: value.round());
  }

  void updateArpu(double value) {
    state = state.copyWith(avgMonthlyPriceD2C: value);
  }

  void updateArpuGrowth(double value) {
    state = state.copyWith(userGrowthRate: value / 100);
  }

  void updateCac(double value) {
    state = state.copyWith(cacD2C: value);
  }

  void updateFixedCosts(double value) {
    state = state.copyWith(monthlyFixedCosts: value);
  }

  void updateGrossMargin(double value) {
    state = state.copyWith(grossMarginD2C: value / 100);
  }

  void updateCorporateContracts(double value) {
    state = state.copyWith(corporateContractsPerYear: value.round());
  }

  void updateAvgContractValue(double value) {
    state = state.copyWith(avgCorporateContractValue: value);
  }

  void updateCacB2B(double value) {
    state = state.copyWith(cacB2B: value);
  }

  void updateGrossMarginB2B(double value) {
    state = state.copyWith(grossMarginB2B: value / 100);
  }

  void loadFromJson(Map<String, dynamic> json) {
    state = GrowthScenario.fromJson(json);
  }
}

class ExitParamsNotifier extends Notifier<ExitParams> {
  @override
  ExitParams build() => ExitParams();

  ExitParams _copy({
    int? exitYear,
    double? arrMultiple,
    double? ebitdaMultiple,
    double? revenueMultiple,
    ExitMethod? primaryMethod,
    double? liquidationPreference,
    bool? founderBonusEnabled,
    double? founderBonusPercent,
    double? founderBonusThreshold,
    ExitMode? exitMode,
    AcquirerType? acquirerType,
    String? secondaryRound,
    double? secondaryDiscount,
    String? ipoMarket,
    double? ipoFlottante,
    int? ipoLockupMonths,
    int? buybackYear,
    int? buybackInstallments,
    double? liquidationAssetRecovery,
  }) => ExitParams(
    exitYear: exitYear ?? state.exitYear,
    arrMultiple: arrMultiple ?? state.arrMultiple,
    ebitdaMultiple: ebitdaMultiple ?? state.ebitdaMultiple,
    revenueMultiple: revenueMultiple ?? state.revenueMultiple,
    primaryMethod: primaryMethod ?? state.primaryMethod,
    liquidationPreference: liquidationPreference ?? state.liquidationPreference,
    founderBonusEnabled: founderBonusEnabled ?? state.founderBonusEnabled,
    founderBonusPercent: founderBonusPercent ?? state.founderBonusPercent,
    founderBonusThreshold: founderBonusThreshold ?? state.founderBonusThreshold,
    exitMode: exitMode ?? state.exitMode,
    acquirerType: acquirerType ?? state.acquirerType,
    secondaryRound: secondaryRound ?? state.secondaryRound,
    secondaryDiscount: secondaryDiscount ?? state.secondaryDiscount,
    ipoMarket: ipoMarket ?? state.ipoMarket,
    ipoFlottante: ipoFlottante ?? state.ipoFlottante,
    ipoLockupMonths: ipoLockupMonths ?? state.ipoLockupMonths,
    buybackYear: buybackYear ?? state.buybackYear,
    buybackInstallments: buybackInstallments ?? state.buybackInstallments,
    liquidationAssetRecovery: liquidationAssetRecovery ?? state.liquidationAssetRecovery,
  );

  void updateExitYear(int value) => state = _copy(exitYear: value);
  void updateLiquidationPreference(double value) => state = _copy(liquidationPreference: value);
  void toggleFounderBonus(bool value) => state = _copy(founderBonusEnabled: value);
  void updateFounderBonusPercent(double value) => state = _copy(founderBonusPercent: value);
  void updateFounderBonusThreshold(double value) => state = _copy(founderBonusThreshold: value);
  void updateArrMultiple(double value) => state = _copy(arrMultiple: value);
  void updateEbitdaMultiple(double value) => state = _copy(ebitdaMultiple: value);
  void updateRevenueMultiple(double value) => state = _copy(revenueMultiple: value);
  void updatePrimaryMethod(ExitMethod value) => state = _copy(primaryMethod: value);
  void updateExitMode(ExitMode value) => state = _copy(exitMode: value);
  void updateAcquirerType(AcquirerType value) {
    // Preload typical multiples when acquirer changes
    final revMult = ExitParams.typicalRevenueMultiple(value);
    final ebitdaMult = ExitParams.typicalEbitdaMultiple(value);
    state = _copy(
      acquirerType: value,
      revenueMultiple: revMult > 0 ? revMult : null,
      ebitdaMultiple: ebitdaMult > 0 ? ebitdaMult : null,
      primaryMethod: value == AcquirerType.privateEquity ? ExitMethod.ebitda : ExitMethod.revenue,
    );
  }
  void updateSecondaryRound(String value) => state = _copy(secondaryRound: value);
  void updateSecondaryDiscount(double value) => state = _copy(secondaryDiscount: value);
  void updateIpoMarket(String value) => state = _copy(ipoMarket: value);
  void updateIpoFlottante(double value) => state = _copy(ipoFlottante: value);
  void updateIpoLockupMonths(int value) => state = _copy(ipoLockupMonths: value);
  void updateBuybackYear(int value) => state = _copy(buybackYear: value);
  void updateBuybackInstallments(int value) => state = _copy(buybackInstallments: value);
  void updateLiquidationAssetRecovery(double value) => state = _copy(liquidationAssetRecovery: value);

  void loadFromJson(Map<String, dynamic> json) {
    state = ExitParams.fromJson(json);
  }
}

class SpecialOptionsNotifier extends Notifier<SpecialOptions> {
  @override
  SpecialOptions build() => SpecialOptions();

  void toggleEarlyBird(bool v) =>
      state = state.copyWith(earlyBirdEnabled: v);

  void updateEarlyBirdDiscount(double v) =>
      state = state.copyWith(earlyBirdDiscount: v);

  void toggleProRata(bool v) =>
      state = state.copyWith(proRataEnabled: v);

  void updateProRataMax(double v) =>
      state = state.copyWith(proRataTicket: v);

  void toggleRevenueKicker(bool v) =>
      state = state.copyWith(revenueKickerEnabled: v);

  void updateRevenueKickerPercent(double v) =>
      state = state.copyWith(revenueKickerDiscount: v);

  void updateRevenueKickerThreshold(double v) =>
      state = state.copyWith(revenueKickerArrTarget: v);

  void toggleStrategicBonus(bool v) =>
      state = state.copyWith(strategicBonusEnabled: v);

  void updateStrategicBonusEquity(double v) =>
      state = state.copyWith(strategicBonusPercent: v);

  void toggleCoInvestmentLP(bool v) =>
      state = state.copyWith(coInvestmentEnabled: v);

  void updateCoInvestmentMinTicket(double v) =>
      state = state.copyWith(coInvestmentTicket: v);

  void toggleAntiDilution(bool v) =>
      state = state.copyWith(antiDilutionEnabled: v);

  void updateAntiDilutionType(String v) =>
      state = state.copyWith(antiDilutionType: v);

  // ── Protezione ──
  void toggleLpParticipating(bool v) =>
      state = state.copyWith(lpParticipating: v);

  void toggleDragAlong(bool v) =>
      state = state.copyWith(dragAlongEnabled: v);
  void updateDragAlongThreshold(double v) =>
      state = state.copyWith(dragAlongThreshold: v);
  void updateDragAlongMinExit(double v) =>
      state = state.copyWith(dragAlongMinExit: v);
  void toggleDragAlongFundVeto(bool v) =>
      state = state.copyWith(dragAlongFundVeto: v);

  void toggleTagAlong(bool v) =>
      state = state.copyWith(tagAlongEnabled: v);
  void updateTagAlongThreshold(double v) =>
      state = state.copyWith(tagAlongThreshold: v);

  void toggleMfn(bool v) =>
      state = state.copyWith(mfnEnabled: v);

  void togglePayToPlay(bool v) =>
      state = state.copyWith(payToPlayEnabled: v);

  void toggleRedemption(bool v) =>
      state = state.copyWith(redemptionEnabled: v);
  void updateRedemptionYears(int v) =>
      state = state.copyWith(redemptionYears: v);
  void updateRedemptionInterest(double v) =>
      state = state.copyWith(redemptionInterest: v);

  // ── Governance ──
  void toggleInfoRights(bool v) =>
      state = state.copyWith(infoRightsEnabled: v);
  void toggleInfoRightsPremium(bool v) =>
      state = state.copyWith(infoRightsPremium: v);
  void updateInfoRightsPremiumThreshold(double v) =>
      state = state.copyWith(infoRightsPremiumThreshold: v);

  void toggleBoardObserver(bool v) =>
      state = state.copyWith(boardObserverEnabled: v);

  void toggleVesting(bool v) =>
      state = state.copyWith(vestingEnabled: v);
  void updateVestingYears(int v) =>
      state = state.copyWith(vestingYears: v);
  void updateVestingCliffMonths(int v) =>
      state = state.copyWith(vestingCliffMonths: v);
  void updateVestingSchedule(String v) =>
      state = state.copyWith(vestingSchedule: v);
  void updateVestingBadLeaver(String v) =>
      state = state.copyWith(vestingBadLeaver: v);

  void toggleRofr(bool v) =>
      state = state.copyWith(rofrEnabled: v);

  void toggleConversionRights(bool v) =>
      state = state.copyWith(conversionRightsEnabled: v);
  void updateConversionRatio(double v) =>
      state = state.copyWith(conversionRatio: v);

  // ── Economiche nuove ──
  void toggleWarrant(bool v) =>
      state = state.copyWith(warrantEnabled: v);
  void updateWarrantPercent(double v) =>
      state = state.copyWith(warrantPercent: v);
  void updateWarrantStrikePreMoney(double v) =>
      state = state.copyWith(warrantStrikePreMoney: v);
  void updateWarrantWindowMonths(int v) =>
      state = state.copyWith(warrantWindowMonths: v);
  void toggleNextRoundDiscount(bool v) =>
      state = state.copyWith(nextRoundDiscountEnabled: v);
  void updateNextRoundDiscountPercent(double v) =>
      state = state.copyWith(nextRoundDiscountPercent: v);

  // ── Protezione nuove ──
  void toggleKeyMan(bool v) =>
      state = state.copyWith(keyManEnabled: v);
  void toggleKeyManSabatino(bool v) =>
      state = state.copyWith(keyManCoversSabatino: v);
  void toggleKeyManGennaro(bool v) =>
      state = state.copyWith(keyManCoversGennaro: v);
  void updateKeyManMinCommitment(double v) =>
      state = state.copyWith(keyManMinCommitment: v);
  void updateKeyManConsequence(String v) =>
      state = state.copyWith(keyManConsequence: v);
  void toggleNoShop(bool v) =>
      state = state.copyWith(noShopEnabled: v);
  void updateNoShopDays(int v) =>
      state = state.copyWith(noShopDays: v);
  void toggleIpAssignment(bool v) =>
      state = state.copyWith(ipAssignmentEnabled: v);
  void toggleFounderLockUp(bool v) =>
      state = state.copyWith(founderLockUpEnabled: v);
  void updateFounderLockUpYears(int v) =>
      state = state.copyWith(founderLockUpYears: v);

  // ── Governance nuove ──
  void toggleProtectiveProvisions(bool v) =>
      state = state.copyWith(protectiveProvisionsEnabled: v);
  void toggleVetoNewShares(bool v) =>
      state = state.copyWith(vetoNewShares: v);
  void updateVetoDebtAbove(double v) =>
      state = state.copyWith(vetoDebtAbove: v);
  void toggleVetoAssetSale(bool v) =>
      state = state.copyWith(vetoAssetSale: v);
  void toggleVetoBusinessChange(bool v) =>
      state = state.copyWith(vetoBusinessChange: v);
  void toggleVetoCLevel(bool v) =>
      state = state.copyWith(vetoCLevel: v);
  void toggleVetoDividends(bool v) =>
      state = state.copyWith(vetoDividends: v);
  void updateVetoExpenseAbove(double v) =>
      state = state.copyWith(vetoExpenseAbove: v);
  void toggleReservedMatters(bool v) =>
      state = state.copyWith(reservedMattersEnabled: v);
  void toggleRmStatuteChange(bool v) =>
      state = state.copyWith(rmStatuteChange: v);
  void toggleRmMergerAcquisition(bool v) =>
      state = state.copyWith(rmMergerAcquisition: v);
  void toggleRmVoluntaryLiquidation(bool v) =>
      state = state.copyWith(rmVoluntaryLiquidation: v);
  void toggleReporting(bool v) =>
      state = state.copyWith(reportingEnabled: v);
  void toggleReportMonthly(bool v) =>
      state = state.copyWith(reportMonthly: v);
  void toggleReportQuarterly(bool v) =>
      state = state.copyWith(reportQuarterly: v);
  void toggleReportAnnualCertified(bool v) =>
      state = state.copyWith(reportAnnualCertified: v);
  void toggleReportBudgetApproval(bool v) =>
      state = state.copyWith(reportBudgetApproval: v);
  void toggleReportMaterialEvents(bool v) =>
      state = state.copyWith(reportMaterialEvents: v);
  void toggleDnoInsurance(bool v) =>
      state = state.copyWith(dnoInsuranceEnabled: v);

  // ── Custom conditions ──
  void addCustomEconomiche(CustomCondition c) {
    final list = List<CustomCondition>.of(state.customEconomiche)..add(c);
    state = state.copyWith(customEconomiche: list);
  }
  void removeCustomEconomiche(int index) {
    final list = List<CustomCondition>.of(state.customEconomiche)..removeAt(index);
    state = state.copyWith(customEconomiche: list);
  }
  void addCustomProtezione(CustomCondition c) {
    final list = List<CustomCondition>.of(state.customProtezione)..add(c);
    state = state.copyWith(customProtezione: list);
  }
  void removeCustomProtezione(int index) {
    final list = List<CustomCondition>.of(state.customProtezione)..removeAt(index);
    state = state.copyWith(customProtezione: list);
  }
  void addCustomGovernance(CustomCondition c) {
    final list = List<CustomCondition>.of(state.customGovernance)..add(c);
    state = state.copyWith(customGovernance: list);
  }
  void removeCustomGovernance(int index) {
    final list = List<CustomCondition>.of(state.customGovernance)..removeAt(index);
    state = state.copyWith(customGovernance: list);
  }

  void loadFromJson(Map<String, dynamic> json) {
    state = SpecialOptions.fromJson(json);
  }
}

class CapTableEvolutionNotifier extends Notifier<CapTableEvolution> {
  @override
  CapTableEvolution build() {
    final deal = ref.watch(dealConfigProvider);
    final convParams = ref.watch(convertibleParamsProvider);

    // SAFE/convertible → compute converted equity %
    // Conversion at valuation cap: equity% = amount / (cap + amount)
    double convertedPercent = 0;
    if (deal.convertibleAmount > 0 && convParams.valuationCap > 0) {
      convertedPercent =
          deal.convertibleAmount / (convParams.valuationCap + deal.convertibleAmount) * 100;
    }

    return CapTableEvolution(
      holdingPercent: 100,
      holdingSabatino: 0.6,
      holdingGennaro: 0.4,
      fundEquityPercent: deal.equityPercentActual,
      fundConvertiblePercent: convertedPercent,
    );
  }

  void updateSeedRaise(double v) => state = state.copyWith(seedRaise: v);
  void updateSeedPreMoney(double v) => state = state.copyWith(seedPreMoney: v);
  void updateSeriesARaise(double v) => state = state.copyWith(seriesARaise: v);
  void updateSeriesAPreMoney(double v) =>
      state = state.copyWith(seriesAPreMoney: v);
  void updateEsopPercent(double v) => state = state.copyWith(esopPercent: v);

  void loadFromJson(Map<String, dynamic> json) {
    state = CapTableEvolution.fromJson(json);
  }
}

class SavedScenariosNotifier extends Notifier<List<SavedScenario>> {
  @override
  List<SavedScenario> build() => [];

  void add(SavedScenario scenario) {
    state = [...state, scenario];
  }

  void remove(String id) {
    state = state.where((s) => s.id != id).toList();
  }
}

// --- Provider definitions ---

final dealConfigProvider =
    NotifierProvider<DealConfigNotifier, DealConfig>(
  DealConfigNotifier.new,
);

final convertibleParamsProvider =
    NotifierProvider<ConvertibleParamsNotifier, ConvertibleParams>(
  ConvertibleParamsNotifier.new,
);

final activeScenarioProvider =
    NotifierProvider<ActiveScenarioNotifier, GrowthScenario>(
  ActiveScenarioNotifier.new,
);

final exitParamsProvider =
    NotifierProvider<ExitParamsNotifier, ExitParams>(
  ExitParamsNotifier.new,
);

final specialOptionsProvider =
    NotifierProvider<SpecialOptionsNotifier, SpecialOptions>(
  SpecialOptionsNotifier.new,
);

final capTableEvolutionProvider =
    NotifierProvider<CapTableEvolutionNotifier, CapTableEvolution>(
  CapTableEvolutionNotifier.new,
);

final savedScenariosProvider =
    NotifierProvider<SavedScenariosNotifier, List<SavedScenario>>(
  SavedScenariosNotifier.new,
);

// --- Computed providers ---

final monthlyProjectionsProvider =
    Provider<List<MonthlyProjection>>((ref) {
  final GrowthScenario scenario = ref.watch(activeScenarioProvider);
  return SimulatorEngine.projectMonthly(scenario);
});

final yearlyProjectionsProvider =
    Provider<List<YearlyProjection>>((ref) {
  final GrowthScenario scenario = ref.watch(activeScenarioProvider);
  return SimulatorEngine.projectYearly(scenario);
});

final breakEvenMonthProvider = Provider<int?>((ref) {
  final GrowthScenario scenario = ref.watch(activeScenarioProvider);
  return SimulatorEngine.breakEvenMonth(scenario);
});

final exitValuationsProvider =
    Provider<List<ExitValuation>>((ref) {
  final ExitParams params = ref.watch(exitParamsProvider);
  final List<YearlyProjection> yearly = ref.watch(yearlyProjectionsProvider);
  return SimulatorEngine.computeExitValuations(params, yearly);
});

final capTableStagesProvider =
    Provider<List<CapTableStage>>((ref) {
  final CapTableEvolution evolution = ref.watch(capTableEvolutionProvider);
  final dealConfig = ref.watch(dealConfigProvider);
  return evolution.computeStages(dealPreMoney: dealConfig.preMoneyValuation);
});

final waterfallProvider = Provider<WaterfallResult>((ref) {
  final exitParams = ref.watch(exitParamsProvider);
  final dealConfig = ref.watch(dealConfigProvider);
  final convertibleParams = ref.watch(convertibleParamsProvider);
  final yearly = ref.watch(yearlyProjectionsProvider);
  final capStages = ref.watch(capTableStagesProvider);
  final valuations = SimulatorEngine.computeExitValuations(exitParams, yearly);
  final exitValue = SimulatorEngine.primaryExitValue(exitParams, valuations);

  // Build cap table percents from latest stage
  // Aggregate "Fondo Pre-Seed (Equity)" + "Fondo Pre-Seed (Conv.)" → "Fondo Pre-Seed"
  final latestStage = capStages.isNotEmpty ? capStages.last : null;
  final capPercents = <String, double>{};
  if (latestStage != null) {
    for (final e in latestStage.entries) {
      final key = e.name.startsWith('Fondo Pre-Seed') ? 'Fondo Pre-Seed' : e.name;
      capPercents[key] = (capPercents[key] ?? 0) + e.percent;
    }
  }

  return SimulatorEngine.computeWaterfall(
    exitValue: exitValue,
    exitParams: exitParams,
    dealConfig: dealConfig,
    convertibleParams: convertibleParams,
    capTablePercents: capPercents,
  );
});

final returnMetricsProvider = Provider<ReturnMetrics>((ref) {
  final exitParams = ref.watch(exitParamsProvider);
  final dealConfig = ref.watch(dealConfigProvider);
  final waterfall = ref.watch(waterfallProvider);
  final fundReturn = waterfall.distributions['Fondo Pre-Seed'] ?? 0;
  return SimulatorEngine.computeReturnMetrics(
    totalInvested: dealConfig.ticketEur,
    totalDistributed: fundReturn,
    exitYear: exitParams.exitYear,
  );
});

/// Exit comparison — all 5 modes side by side.
final exitComparisonProvider = Provider<List<ExitModeResult>>((ref) {
  final exitParams = ref.watch(exitParamsProvider);
  final dealConfig = ref.watch(dealConfigProvider);
  final convertibleParams = ref.watch(convertibleParamsProvider);
  final yearly = ref.watch(yearlyProjectionsProvider);
  final capStages = ref.watch(capTableStagesProvider);

  final capPercents = <String, double>{};
  final latestStage = capStages.isNotEmpty ? capStages.last : null;
  if (latestStage != null) {
    for (final e in latestStage.entries) {
      final key = e.name.startsWith('Fondo Pre-Seed') ? 'Fondo Pre-Seed' : e.name;
      capPercents[key] = (capPercents[key] ?? 0) + e.percent;
    }
  }

  return SimulatorEngine.computeExitComparison(
    params: exitParams,
    yearly: yearly,
    dealConfig: dealConfig,
    convertibleParams: convertibleParams,
    capTablePercents: capPercents,
  );
});

/// Monte Carlo simulation — 5000 runs.
final monteCarloProvider = Provider<MonteCarloResult>((ref) {
  final scenario = ref.watch(activeScenarioProvider);
  final dealConfig = ref.watch(dealConfigProvider);
  final convertibleParams = ref.watch(convertibleParamsProvider);
  final exitParams = ref.watch(exitParamsProvider);
  final capStages = ref.watch(capTableStagesProvider);

  final capPercents = <String, double>{};
  final latestStage = capStages.isNotEmpty ? capStages.last : null;
  if (latestStage != null) {
    for (final e in latestStage.entries) {
      final key = e.name.startsWith('Fondo Pre-Seed') ? 'Fondo Pre-Seed' : e.name;
      capPercents[key] = (capPercents[key] ?? 0) + e.percent;
    }
  }

  return SimulatorEngine.runMonteCarlo(
    baseScenario: scenario,
    dealConfig: dealConfig,
    convertibleParams: convertibleParams,
    exitParams: exitParams,
    capTablePercents: capPercents,
  );
});

/// Tornado chart — per-variable impact.
final tornadoProvider = Provider<List<TornadoBar>>((ref) {
  final scenario = ref.watch(activeScenarioProvider);
  final dealConfig = ref.watch(dealConfigProvider);
  final convertibleParams = ref.watch(convertibleParamsProvider);
  final exitParams = ref.watch(exitParamsProvider);
  final capStages = ref.watch(capTableStagesProvider);

  final capPercents = <String, double>{};
  final latestStage = capStages.isNotEmpty ? capStages.last : null;
  if (latestStage != null) {
    for (final e in latestStage.entries) {
      final key = e.name.startsWith('Fondo Pre-Seed') ? 'Fondo Pre-Seed' : e.name;
      capPercents[key] = (capPercents[key] ?? 0) + e.percent;
    }
  }

  return SimulatorEngine.computeTornado(
    baseScenario: scenario,
    dealConfig: dealConfig,
    convertibleParams: convertibleParams,
    exitParams: exitParams,
    capTablePercents: capPercents,
  );
});

/// Weighted scenario analysis — conservative/base/optimistic with weights.
final weightedScenariosProvider = Provider<List<WeightedScenarioResult>>((ref) {
  final dealConfig = ref.watch(dealConfigProvider);
  final convertibleParams = ref.watch(convertibleParamsProvider);
  final exitParams = ref.watch(exitParamsProvider);
  final capStages = ref.watch(capTableStagesProvider);

  final capPercents = <String, double>{};
  final latestStage = capStages.isNotEmpty ? capStages.last : null;
  if (latestStage != null) {
    for (final e in latestStage.entries) {
      final key = e.name.startsWith('Fondo Pre-Seed') ? 'Fondo Pre-Seed' : e.name;
      capPercents[key] = (capPercents[key] ?? 0) + e.percent;
    }
  }

  return SimulatorEngine.computeWeightedScenarios(
    dealConfig: dealConfig,
    convertibleParams: convertibleParams,
    exitParams: exitParams,
    capTablePercents: capPercents,
  );
});

/// Expand / Collapse all signal for Config Deal boxes.
/// `null` = no signal, `true` = expand all, `false` = collapse all.
class ExpandAllNotifier extends Notifier<bool?> {
  @override
  bool? build() => null;
  void expandAll() => state = true;
  void collapseAll() => state = false;
}

final expandAllProvider = NotifierProvider<ExpandAllNotifier, bool?>(
  ExpandAllNotifier.new,
);

/// Fingerprint of all simulator config — changes when any value changes.
final _configFingerprintProvider = Provider<String>((ref) {
  final d = ref.watch(dealConfigProvider);
  final c = ref.watch(convertibleParamsProvider);
  final s = ref.watch(specialOptionsProvider);
  final g = ref.watch(activeScenarioProvider);
  final e = ref.watch(exitParamsProvider);
  final t = ref.watch(capTableEvolutionProvider);
  return '${d.ticketEur}|${d.structureType}|${d.equitySplit}|${d.preMoneyValuation}'
      '|${c.discountRate}|${c.valuationCap}|${c.interestRate}|${c.maturityMonths}'
      '|${s.antiDilutionEnabled}|${s.dragAlongEnabled}|${s.tagAlongEnabled}'
      '|${s.vestingEnabled}|${s.proRataEnabled}|${s.boardObserverEnabled}'
      '|${s.infoRightsEnabled}|${s.lpParticipating}|${s.earlyBirdEnabled}'
      '|${g.name}|${g.usersYear1}|${g.userGrowthRate}|${g.monthlyChurn}'
      '|${g.avgMonthlyPriceD2C}|${g.corporateContractsPerYear}|${g.monthlyFixedCosts}'
      '|${e.exitYear}|${e.arrMultiple}|${e.ebitdaMultiple}|${e.revenueMultiple}'
      '|${e.primaryMethod}|${e.liquidationPreference}|${e.exitMode}|${e.acquirerType}'
      '|${e.secondaryRound}|${e.secondaryDiscount}|${e.ipoFlottante}|${e.ipoLockupMonths}'
      '|${e.buybackYear}|${e.buybackInstallments}|${e.liquidationAssetRecovery}'
      '|${t.holdingPercent}|${t.fundEquityPercent}|${t.esopPercent}';
});

/// Stores the fingerprint at last save.
class SavedFingerprintNotifier extends Notifier<String> {
  @override
  String build() => ref.read(_configFingerprintProvider);
  void save() => state = ref.read(_configFingerprintProvider);
}

final savedFingerprintProvider =
    NotifierProvider<SavedFingerprintNotifier, String>(
  SavedFingerprintNotifier.new,
);

/// True when current config differs from last saved state.
final configDirtyProvider = Provider<bool>((ref) {
  final current = ref.watch(_configFingerprintProvider);
  final saved = ref.watch(savedFingerprintProvider);
  return current != saved;
});

// ── Simulation Repository & Persistence ──

final simulationRepositoryProvider = Provider<SimulationRepository>((ref) {
  return SimulationRepository(Supabase.instance.client);
});

/// Currently loaded simulation ID (null = new unsaved).
class ActiveSimulationIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? id) => state = id;
}

final activeSimulationIdProvider =
    NotifierProvider<ActiveSimulationIdNotifier, String?>(
  ActiveSimulationIdNotifier.new,
);

/// Currently loaded simulation name (null = new unsaved).
class ActiveSimulationNameNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? name) => state = name;
}

final activeSimulationNameProvider =
    NotifierProvider<ActiveSimulationNameNotifier, String?>(
  ActiveSimulationNameNotifier.new,
);

/// List of current user's simulations.
final mySimulationsProvider = FutureProvider<List<SavedScenario>>((ref) async {
  final repo = ref.read(simulationRepositoryProvider);
  return repo.listMine();
});

/// All simulations (admin only).
final allSimulationsProvider = FutureProvider<List<SavedScenario>>((ref) async {
  final repo = ref.read(simulationRepositoryProvider);
  return repo.listAll();
});
