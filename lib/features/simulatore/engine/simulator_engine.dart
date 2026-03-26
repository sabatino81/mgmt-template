import 'dart:math';

import 'package:mgmt_template/features/simulatore/models/deal_config.dart';
import 'package:mgmt_template/features/simulatore/models/convertible_params.dart';
import 'package:mgmt_template/features/simulatore/models/growth_scenario.dart';
import 'package:mgmt_template/features/simulatore/models/exit_params.dart';

class MonthlyProjection {
  const MonthlyProjection({
    required this.month,
    required this.activeUsers,
    required this.newUsers,
    required this.churnedUsers,
    required this.mrrD2C,
    required this.mrrB2B,
    required this.mrr,
    required this.arr,
    required this.revenueD2C,
    required this.revenueB2B,
    required this.totalRevenue,
    required this.cogs,
    required this.grossProfit,
    required this.grossMargin,
    required this.opex,
    required this.ebitda,
    required this.cashFlow,
    required this.cumulativeCashFlow,
  });

  final int month;
  final int activeUsers;
  final int newUsers;
  final int churnedUsers;
  final double mrrD2C;
  final double mrrB2B;
  final double mrr;
  final double arr;
  final double revenueD2C;
  final double revenueB2B;
  final double totalRevenue;
  final double cogs;
  final double grossProfit;
  final double grossMargin;
  final double opex;
  final double ebitda;
  final double cashFlow;
  final double cumulativeCashFlow;
}

class YearlyProjection {
  const YearlyProjection({
    required this.year,
    required this.endUsers,
    required this.totalRevenue,
    required this.revenueD2C,
    required this.revenueB2B,
    required this.cogs,
    required this.grossProfit,
    required this.grossMargin,
    required this.opex,
    required this.ebitda,
    required this.ebitdaMargin,
    required this.endMrr,
    required this.endArr,
  });

  final int year;
  final int endUsers;
  final double totalRevenue;
  final double revenueD2C;
  final double revenueB2B;
  final double cogs;
  final double grossProfit;
  final double grossMargin;
  final double opex;
  final double ebitda;
  final double ebitdaMargin;
  final double endMrr;
  final double endArr;
}

class ReturnMetrics {
  const ReturnMetrics({
    required this.moic,
    required this.irr,
    required this.dpi,
    required this.yearsToReturn,
  });

  final double moic;
  final double irr;
  final double dpi;
  final double yearsToReturn;
}

class SimulatorEngine {
  static List<MonthlyProjection> projectMonthly(
    GrowthScenario scenario, {
    int months = 60,
  }) {
    final projections = <MonthlyProjection>[];
    var activeUsers = 0;
    var cumulativeCash = 0.0;
    final monthlyGrowthRate = pow(1 + scenario.userGrowthRate, 1 / 12).toDouble() - 1;

    for (var m = 1; m <= months; m++) {
      final year = ((m - 1) / 12).floor();

      // User growth
      final targetUsers =
          (scenario.usersYear1 * pow(1 + scenario.userGrowthRate, year).toDouble())
              .round();
      final monthlyTarget = (targetUsers / 12).round();
      final newUsers = m <= 12
          ? (scenario.usersYear1 / 12).round()
          : (activeUsers * monthlyGrowthRate).round().clamp(0, monthlyTarget);
      final churnedUsers = (activeUsers * scenario.monthlyChurn).round();
      activeUsers = activeUsers + newUsers - churnedUsers;
      if (activeUsers < 0) activeUsers = 0;

      // Revenue
      final mrrD2C = activeUsers * scenario.avgMonthlyPriceD2C;
      final corporateMonthlyRevenue =
          scenario.corporateContractsPerYear *
              (year + 1) *
              scenario.avgCorporateContractValue /
              12;
      final mrrB2B = corporateMonthlyRevenue;
      final mrr = mrrD2C + mrrB2B;
      final arr = mrr * 12;

      final revenueD2C = mrrD2C;
      final revenueB2B = mrrB2B;
      final totalRevenue = revenueD2C + revenueB2B;

      // COGS
      final cogsD2C = revenueD2C * (1 - scenario.grossMarginD2C);
      final cogsB2B = revenueB2B * (1 - scenario.grossMarginB2B);
      final cogs = cogsD2C + cogsB2B;
      final grossProfit = totalRevenue - cogs;
      final grossMargin =
          totalRevenue > 0 ? grossProfit / totalRevenue : 0.0;

      // OpEx
      final cacCosts = newUsers * scenario.cacD2C +
          (scenario.corporateContractsPerYear * (year + 1) / 12) *
              scenario.cacB2B;
      final opex = scenario.monthlyFixedCosts + cacCosts;

      // EBITDA
      final ebitda = grossProfit - opex;
      final cashFlow = ebitda;
      cumulativeCash += cashFlow;

      projections.add(MonthlyProjection(
        month: m,
        activeUsers: activeUsers,
        newUsers: newUsers,
        churnedUsers: churnedUsers,
        mrrD2C: mrrD2C,
        mrrB2B: mrrB2B,
        mrr: mrr,
        arr: arr,
        revenueD2C: revenueD2C,
        revenueB2B: revenueB2B,
        totalRevenue: totalRevenue,
        cogs: cogs,
        grossProfit: grossProfit,
        grossMargin: grossMargin,
        opex: opex,
        ebitda: ebitda,
        cashFlow: cashFlow,
        cumulativeCashFlow: cumulativeCash,
      ));
    }
    return projections;
  }

  static List<YearlyProjection> projectYearly(
    GrowthScenario scenario, {
    int years = 5,
  }) {
    final monthly = projectMonthly(scenario, months: years * 12);
    final yearly = <YearlyProjection>[];

    for (var y = 0; y < years; y++) {
      final yearMonths = monthly
          .where((m) => m.month > y * 12 && m.month <= (y + 1) * 12)
          .toList();
      final totalRevenue =
          yearMonths.fold(0.0, (sum, m) => sum + m.totalRevenue);
      final revD2C =
          yearMonths.fold(0.0, (sum, m) => sum + m.revenueD2C);
      final revB2B =
          yearMonths.fold(0.0, (sum, m) => sum + m.revenueB2B);
      final cogs = yearMonths.fold(0.0, (sum, m) => sum + m.cogs);
      final opex = yearMonths.fold(0.0, (sum, m) => sum + m.opex);
      final grossProfit = totalRevenue - cogs;
      final ebitda = grossProfit - opex;
      final last = yearMonths.last;

      yearly.add(YearlyProjection(
        year: y + 1,
        endUsers: last.activeUsers,
        totalRevenue: totalRevenue,
        revenueD2C: revD2C,
        revenueB2B: revB2B,
        cogs: cogs,
        grossProfit: grossProfit,
        grossMargin: totalRevenue > 0 ? grossProfit / totalRevenue : 0.0,
        opex: opex,
        ebitda: ebitda,
        ebitdaMargin: totalRevenue > 0 ? ebitda / totalRevenue : 0.0,
        endMrr: last.mrr,
        endArr: last.arr,
      ));
    }
    return yearly;
  }

  static int? breakEvenMonth(GrowthScenario scenario) {
    final monthly = projectMonthly(scenario);
    for (final m in monthly) {
      if (m.ebitda > 0) return m.month;
    }
    return null;
  }

  static double burnRate(GrowthScenario scenario) {
    final monthly = projectMonthly(scenario, months: 12);
    final avgBurn = monthly
        .where((m) => m.ebitda < 0)
        .fold(0.0, (sum, m) => sum + m.ebitda.abs());
    final burnMonths = monthly.where((m) => m.ebitda < 0).length;
    return burnMonths > 0 ? avgBurn / burnMonths : 0;
  }

  static double runwayMonths(GrowthScenario scenario, double cashAvailable) {
    final burn = burnRate(scenario);
    return burn > 0 ? cashAvailable / burn : double.infinity;
  }

  static List<ExitValuation> computeExitValuations(
    ExitParams params,
    List<YearlyProjection> yearly,
  ) {
    final exitYearData = yearly.length >= params.exitYear
        ? yearly[params.exitYear - 1]
        : yearly.last;

    return [
      ExitValuation(
        method: 'ARR Multiple',
        value: exitYearData.endArr * params.arrMultiple,
        multiple: params.arrMultiple,
        baseMetric: exitYearData.endArr,
      ),
      ExitValuation(
        method: 'EBITDA Multiple',
        value: exitYearData.ebitda > 0
            ? exitYearData.ebitda * params.ebitdaMultiple
            : 0,
        multiple: params.ebitdaMultiple,
        baseMetric: exitYearData.ebitda,
      ),
      ExitValuation(
        method: 'Revenue Multiple',
        value: exitYearData.totalRevenue * params.revenueMultiple,
        multiple: params.revenueMultiple,
        baseMetric: exitYearData.totalRevenue,
      ),
    ];
  }

  static double primaryExitValue(ExitParams params, List<ExitValuation> valuations) {
    if (valuations.isEmpty) return 0;
    switch (params.primaryMethod) {
      case ExitMethod.arr:
        return valuations[0].value;
      case ExitMethod.ebitda:
        return valuations.length > 1 ? valuations[1].value : 0;
      case ExitMethod.revenue:
        return valuations.length > 2 ? valuations[2].value : 0;
    }
  }

  static WaterfallResult computeWaterfall({
    required double exitValue,
    required ExitParams exitParams,
    required DealConfig dealConfig,
    required ConvertibleParams convertibleParams,
    required Map<String, double> capTablePercents,
  }) {
    final steps = <WaterfallStep>[];
    final distributions = <String, double>{};
    var remaining = exitValue;

    // Initialize all to 0
    for (final name in capTablePercents.keys) {
      distributions[name] = 0;
    }

    // Step 1: Convertible note repayment (principal + interest)
    // SAFE converts to equity instead — no cash repayment, handled via cap table %
    if (dealConfig.convertibleAmount > 0 && !dealConfig.isSafe) {
      final interest = dealConfig.convertibleAmount *
          convertibleParams.interestRate *
          (convertibleParams.maturityMonths / 12);
      final totalRepay = dealConfig.convertibleAmount + interest;
      final double repayAmount = totalRepay.clamp(0.0, remaining);
      steps.add(WaterfallStep(
        label: 'Rimborso Nota Convertibile + Interessi',
        amount: repayAmount,
        recipientName: 'Fondo Pre-Seed',
      ));
      distributions['Fondo Pre-Seed'] =
          (distributions['Fondo Pre-Seed'] ?? 0) + repayAmount;
      remaining -= repayAmount;
    }

    // Step 2: Liquidation preference
    final lpAmount =
        dealConfig.equityAmount * exitParams.liquidationPreference;
    final double lpPaid = lpAmount.clamp(0.0, remaining);
    steps.add(WaterfallStep(
      label:
          'Liquidation Preference (${exitParams.liquidationPreference}x)',
      amount: lpPaid,
      recipientName: 'Fondo Pre-Seed',
    ));
    distributions['Fondo Pre-Seed'] =
        (distributions['Fondo Pre-Seed'] ?? 0) + lpPaid;
    remaining -= lpPaid;

    // Step 3: Founder bonus
    if (exitParams.founderBonusEnabled &&
        exitValue > exitParams.founderBonusThreshold) {
      final bonusPool = remaining * exitParams.founderBonusPercent;
      steps.add(WaterfallStep(
        label:
            'Founder Bonus (${(exitParams.founderBonusPercent * 100).toStringAsFixed(0)}%)',
        amount: bonusPool,
        recipientName: 'Holding',
      ));
      distributions['Holding'] =
          (distributions['Holding'] ?? 0) + bonusPool;
      remaining -= bonusPool;
    }

    // Step 4: Pro-rata distribution
    for (final entry in capTablePercents.entries) {
      final proRata = remaining * (entry.value / 100);
      steps.add(WaterfallStep(
        label: 'Pro-rata ${entry.key}',
        amount: proRata,
        recipientName: entry.key,
      ));
      distributions[entry.key] =
          (distributions[entry.key] ?? 0) + proRata;
    }

    return WaterfallResult(steps: steps, distributions: distributions);
  }

  static ReturnMetrics computeReturnMetrics({
    required double totalInvested,
    required double totalDistributed,
    required int exitYear,
  }) {
    final moic =
        totalInvested > 0 ? totalDistributed / totalInvested : 0.0;

    // IRR calculation using Newton's method approximation
    var irr = 0.0;
    if (moic > 0 && exitYear > 0) {
      irr = pow(moic, 1 / exitYear).toDouble() - 1;
    }

    return ReturnMetrics(
      moic: moic,
      irr: irr,
      dpi: moic,
      yearsToReturn: exitYear.toDouble(),
    );
  }

  /// Compute exit value for a specific exit mode.
  static double computeExitValueForMode({
    required ExitMode mode,
    required ExitParams params,
    required List<YearlyProjection> yearly,
    required DealConfig dealConfig,
    required Map<String, double> capTablePercents,
  }) {
    final exitYearData = yearly.length >= params.exitYear
        ? yearly[params.exitYear - 1]
        : yearly.last;

    switch (mode) {
      case ExitMode.strategicAcquisition:
        if (params.acquirerType == AcquirerType.privateEquity) {
          final mult = ExitParams.typicalEbitdaMultiple(params.acquirerType);
          return exitYearData.ebitda > 0 ? exitYearData.ebitda * mult : 0;
        }
        final mult = ExitParams.typicalRevenueMultiple(params.acquirerType);
        return exitYearData.totalRevenue * mult;

      case ExitMode.secondarySale:
        // Valuation at round, apply discount
        final roundMultiplier = switch (params.secondaryRound) {
          'seed' => 2.0,
          'seriesA' => 4.0,
          'seriesB' => 6.0,
          _ => 2.0,
        };
        final roundValuation = exitYearData.endArr * roundMultiplier;
        return roundValuation * (1 - params.secondaryDiscount);

      case ExitMode.ipo:
        // Market cap from primary method, fund share adjusted by flottante
        final valuations = computeExitValuations(params, yearly);
        return primaryExitValue(params, valuations);

      case ExitMode.managementBuyback:
        // EBITDA-based formula
        final mult = 8.0; // typical agreed multiple
        return exitYearData.ebitda > 0 ? exitYearData.ebitda * mult : 0;

      case ExitMode.liquidation:
        // Recover % of total invested capital across all rounds
        final totalRaised = dealConfig.ticketEur +
            (yearly.length >= 2 ? 1500000 : 0) + // seed estimate
            (yearly.length >= 4 ? 5000000 : 0); // series A estimate
        return totalRaised * params.liquidationAssetRecovery;
    }
  }

  /// Fund return for a specific mode, considering mode-specific distribution.
  static double computeFundReturnForMode({
    required ExitMode mode,
    required double exitValue,
    required ExitParams params,
    required DealConfig dealConfig,
    required ConvertibleParams convertibleParams,
    required Map<String, double> capTablePercents,
  }) {
    switch (mode) {
      case ExitMode.secondarySale:
        // Fund sells its own shares at discounted valuation
        final fundPercent = capTablePercents['Fondo Pre-Seed'] ?? 0;
        return exitValue * (fundPercent / 100);

      case ExitMode.ipo:
        // Fund share of market cap, adjusted for lock-up time value
        final fundPercent = capTablePercents['Fondo Pre-Seed'] ?? 0;
        final fundValue = exitValue * (fundPercent / 100);
        final lockupDiscount = params.ipoLockupMonths * 0.005; // ~0.5%/month
        return fundValue * (1 - lockupDiscount);

      case ExitMode.managementBuyback:
        // Installment time-value discount
        final fundPercent = capTablePercents['Fondo Pre-Seed'] ?? 0;
        final fundValue = exitValue * (fundPercent / 100);
        if (params.buybackInstallments <= 1) return fundValue;
        // Discount for deferred payments (~5% per year of deferral)
        final avgDelay = (params.buybackInstallments - 1) / 2;
        return fundValue / pow(1.05, avgDelay);

      case ExitMode.liquidation:
        // Convertible note repayment first, then liq pref, then pro-rata residual
        // SAFE converts to equity — in liquidation, fund gets pro-rata of assets
        var remaining = exitValue;
        var fundReturn = 0.0;
        // Convertible note repay (not SAFE — SAFE converted to equity)
        if (dealConfig.convertibleAmount > 0 && !dealConfig.isSafe) {
          final repay = dealConfig.convertibleAmount.clamp(0.0, remaining);
          fundReturn += repay;
          remaining -= repay;
        }
        // Liq pref
        final lp = (dealConfig.equityAmount * params.liquidationPreference)
            .clamp(0.0, remaining);
        fundReturn += lp;
        // For SAFE in liquidation, fund gets pro-rata of remaining
        if (dealConfig.isSafe) {
          final fundPercent = capTablePercents['Fondo Pre-Seed'] ?? 0;
          fundReturn += remaining * (fundPercent / 100);
        }
        return fundReturn;

      case ExitMode.strategicAcquisition:
        // Standard waterfall
        final waterfall = computeWaterfall(
          exitValue: exitValue,
          exitParams: params,
          dealConfig: dealConfig,
          convertibleParams: convertibleParams,
          capTablePercents: capTablePercents,
        );
        return waterfall.distributions['Fondo Pre-Seed'] ?? 0;
    }
  }

  /// Compare all 5 exit modes side by side.
  static List<ExitModeResult> computeExitComparison({
    required ExitParams params,
    required List<YearlyProjection> yearly,
    required DealConfig dealConfig,
    required ConvertibleParams convertibleParams,
    required Map<String, double> capTablePercents,
  }) {
    final modes = [
      (ExitMode.strategicAcquisition, 'Acquisizione', 4),
      (ExitMode.secondarySale, 'Secondary', 2),
      (ExitMode.ipo, 'IPO', 1),
      (ExitMode.managementBuyback, 'Buyback', 2),
      (ExitMode.liquidation, 'Liquidazione', 1),
    ];

    return modes.map((m) {
      final exitValue = computeExitValueForMode(
        mode: m.$1,
        params: params,
        yearly: yearly,
        dealConfig: dealConfig,
        capTablePercents: capTablePercents,
      );
      final fundReturn = computeFundReturnForMode(
        mode: m.$1,
        exitValue: exitValue,
        params: params,
        dealConfig: dealConfig,
        convertibleParams: convertibleParams,
        capTablePercents: capTablePercents,
      );
      final moic = dealConfig.ticketEur > 0
          ? fundReturn / dealConfig.ticketEur
          : 0.0;
      final irr = moic > 0 && params.exitYear > 0
          ? pow(moic, 1 / params.exitYear).toDouble() - 1
          : 0.0;
      return ExitModeResult(
        mode: m.$1,
        label: m.$2,
        exitValue: exitValue,
        fundReturn: fundReturn,
        moic: moic,
        irr: irr,
        probability: m.$3,
      );
    }).toList();
  }

  static List<List<double>> sensitivityMatrix({
    required GrowthScenario baseScenario,
    required DealConfig dealConfig,
    required ConvertibleParams convertibleParams,
    required ExitParams exitParams,
    required String varX,
    required String varY,
    required List<double> valuesX,
    required List<double> valuesY,
    required Map<String, double> capTablePercents,
  }) {
    final matrix = <List<double>>[];

    for (final vy in valuesY) {
      final row = <double>[];
      for (final vx in valuesX) {
        final scenario = _applyVariable(baseScenario, varX, vx);
        final modScenario = _applyVariable(scenario, varY, vy);
        final modExit = _applyExitVariable(exitParams, varX, vx);
        final modExit2 = _applyExitVariable(modExit, varY, vy);

        final yearly = projectYearly(modScenario);
        final valuations = computeExitValuations(modExit2, yearly);
        final exitValue = primaryExitValue(modExit2, valuations);

        final waterfall = computeWaterfall(
          exitValue: exitValue,
          exitParams: modExit2,
          dealConfig: dealConfig,
          convertibleParams: convertibleParams,
          capTablePercents: capTablePercents,
        );

        final fundReturn =
            waterfall.distributions['Fondo Pre-Seed'] ?? 0;
        final moic =
            dealConfig.ticketEur > 0 ? fundReturn / dealConfig.ticketEur : 0.0;
        row.add(moic);
      }
      matrix.add(row);
    }
    return matrix;
  }

  static GrowthScenario _applyVariable(
    GrowthScenario scenario,
    String variable,
    double value,
  ) {
    switch (variable) {
      case 'churn':
        return scenario.copyWith(monthlyChurn: value);
      case 'growth':
        return scenario.copyWith(userGrowthRate: value);
      case 'cac':
        return scenario.copyWith(cacD2C: value);
      case 'price':
        return scenario.copyWith(avgMonthlyPriceD2C: value);
      case 'gross_margin':
        return scenario.copyWith(grossMarginD2C: value);
      default:
        return scenario;
    }
  }

  static ExitParams _applyExitVariable(
    ExitParams params,
    String variable,
    double value,
  ) {
    switch (variable) {
      case 'exit_multiple':
        final baseMultiple = switch (params.primaryMethod) {
          ExitMethod.arr => params.arrMultiple,
          ExitMethod.ebitda => params.ebitdaMultiple,
          ExitMethod.revenue => params.revenueMultiple,
        };
        final ratio = baseMultiple > 0 ? value / baseMultiple : 1.0;
        final copy = _copyExitParams(params);
        copy.arrMultiple = params.arrMultiple * ratio;
        copy.ebitdaMultiple = params.ebitdaMultiple * ratio;
        copy.revenueMultiple = params.revenueMultiple * ratio;
        return copy;
      case 'exit_year':
        final copy = _copyExitParams(params);
        copy.exitYear = value.toInt();
        return copy;
      default:
        return params;
    }
  }

  /// Monte Carlo simulation — run N random scenarios and produce histogram.
  static MonteCarloResult runMonteCarlo({
    required GrowthScenario baseScenario,
    required DealConfig dealConfig,
    required ConvertibleParams convertibleParams,
    required ExitParams exitParams,
    required Map<String, double> capTablePercents,
    int runs = 5000,
    int bucketCount = 20,
  }) {
    final rng = Random();
    final moics = <double>[];

    // Variable ranges: (min factor, max factor) relative to base
    const variationRanges = {
      'userGrowth': (0.5, 2.0),
      'churn': (0.5, 2.0),
      'price': (0.7, 1.5),
      'cac': (0.6, 1.8),
      'grossMargin': (0.8, 1.2),
      'corpContracts': (0.4, 2.5),
      'fixedCosts': (0.7, 1.5),
      'exitMultiple': (0.5, 2.0),
    };

    for (var i = 0; i < runs; i++) {
      double randFactor(double lo, double hi) =>
          lo + rng.nextDouble() * (hi - lo);

      final growthF = randFactor(variationRanges['userGrowth']!.$1, variationRanges['userGrowth']!.$2);
      final churnF = randFactor(variationRanges['churn']!.$1, variationRanges['churn']!.$2);
      final priceF = randFactor(variationRanges['price']!.$1, variationRanges['price']!.$2);
      final cacF = randFactor(variationRanges['cac']!.$1, variationRanges['cac']!.$2);
      final marginF = randFactor(variationRanges['grossMargin']!.$1, variationRanges['grossMargin']!.$2);
      final corpF = randFactor(variationRanges['corpContracts']!.$1, variationRanges['corpContracts']!.$2);
      final fixedF = randFactor(variationRanges['fixedCosts']!.$1, variationRanges['fixedCosts']!.$2);
      final multF = randFactor(variationRanges['exitMultiple']!.$1, variationRanges['exitMultiple']!.$2);

      final scenario = baseScenario.copyWith(
        userGrowthRate: baseScenario.userGrowthRate * growthF,
        monthlyChurn: (baseScenario.monthlyChurn * churnF).clamp(0.005, 0.30),
        avgMonthlyPriceD2C: baseScenario.avgMonthlyPriceD2C * priceF,
        cacD2C: baseScenario.cacD2C * cacF,
        grossMarginD2C: (baseScenario.grossMarginD2C * marginF).clamp(0.20, 0.95),
        corporateContractsPerYear: (baseScenario.corporateContractsPerYear * corpF).round(),
        monthlyFixedCosts: baseScenario.monthlyFixedCosts * fixedF,
      );

      final modExit = _copyExitParams(exitParams);
      modExit.arrMultiple = exitParams.arrMultiple * multF;
      modExit.ebitdaMultiple = exitParams.ebitdaMultiple * multF;
      modExit.revenueMultiple = exitParams.revenueMultiple * multF;

      final yearly = projectYearly(scenario);
      final valuations = computeExitValuations(modExit, yearly);
      final exitValue = primaryExitValue(modExit, valuations);

      final waterfall = computeWaterfall(
        exitValue: exitValue,
        exitParams: modExit,
        dealConfig: dealConfig,
        convertibleParams: convertibleParams,
        capTablePercents: capTablePercents,
      );

      final fundReturn = waterfall.distributions['Fondo Pre-Seed'] ?? 0;
      final moic = dealConfig.ticketEur > 0 ? fundReturn / dealConfig.ticketEur : 0.0;
      moics.add(moic);
    }

    moics.sort();

    final meanMoic = moics.fold(0.0, (s, v) => s + v) / moics.length;
    final medianMoic = moics[moics.length ~/ 2];
    final p10 = moics[(moics.length * 0.10).floor()];
    final p90 = moics[(moics.length * 0.90).floor()];
    final probAbove1x = moics.where((m) => m >= 1.0).length / moics.length;
    final probAbove3x = moics.where((m) => m >= 3.0).length / moics.length;
    final probAbove5x = moics.where((m) => m >= 5.0).length / moics.length;

    // Build histogram
    final maxMoic = moics.last.clamp(0.01, 30.0);
    final bucketWidth = maxMoic / bucketCount;
    final buckets = List.filled(bucketCount, 0);
    final bucketLabels = <String>[];
    for (var b = 0; b < bucketCount; b++) {
      bucketLabels.add('${(b * bucketWidth).toStringAsFixed(1)}x');
    }
    for (final m in moics) {
      var idx = (m / bucketWidth).floor();
      if (idx >= bucketCount) idx = bucketCount - 1;
      if (idx < 0) idx = 0;
      buckets[idx]++;
    }

    return MonteCarloResult(
      buckets: buckets,
      bucketLabels: bucketLabels,
      meanMoic: meanMoic,
      medianMoic: medianMoic,
      p10: p10,
      p90: p90,
      probAbove1x: probAbove1x,
      probAbove3x: probAbove3x,
      probAbove5x: probAbove5x,
    );
  }

  /// Tornado chart — per-variable impact on MOIC.
  static List<TornadoBar> computeTornado({
    required GrowthScenario baseScenario,
    required DealConfig dealConfig,
    required ConvertibleParams convertibleParams,
    required ExitParams exitParams,
    required Map<String, double> capTablePercents,
  }) {
    // Calculate base MOIC
    final baseYearly = projectYearly(baseScenario);
    final baseValuations = computeExitValuations(exitParams, baseYearly);
    final baseExitValue = primaryExitValue(exitParams, baseValuations);
    final baseWaterfall = computeWaterfall(
      exitValue: baseExitValue,
      exitParams: exitParams,
      dealConfig: dealConfig,
      convertibleParams: convertibleParams,
      capTablePercents: capTablePercents,
    );
    final baseFundReturn = baseWaterfall.distributions['Fondo Pre-Seed'] ?? 0;
    final baseMoic = dealConfig.ticketEur > 0
        ? baseFundReturn / dealConfig.ticketEur
        : 0.0;

    double moicFor(GrowthScenario s, ExitParams e) {
      final y = projectYearly(s);
      final v = computeExitValuations(e, y);
      final ev = primaryExitValue(e, v);
      final w = computeWaterfall(
        exitValue: ev,
        exitParams: e,
        dealConfig: dealConfig,
        convertibleParams: convertibleParams,
        capTablePercents: capTablePercents,
      );
      final fr = w.distributions['Fondo Pre-Seed'] ?? 0;
      return dealConfig.ticketEur > 0 ? fr / dealConfig.ticketEur : 0.0;
    }

    // Variables to test: (name, label, applyLow, applyHigh)
    final variables = <(String, String, GrowthScenario Function(), ExitParams Function(),
        GrowthScenario Function(), ExitParams Function())>[
      (
        'growth', 'User Growth',
        () => baseScenario.copyWith(userGrowthRate: baseScenario.userGrowthRate * 0.5),
        () => _copyExitParams(exitParams),
        () => baseScenario.copyWith(userGrowthRate: baseScenario.userGrowthRate * 2.0),
        () => _copyExitParams(exitParams),
      ),
      (
        'churn', 'Churn Rate',
        () => baseScenario.copyWith(monthlyChurn: baseScenario.monthlyChurn * 2.0),
        () => _copyExitParams(exitParams),
        () => baseScenario.copyWith(monthlyChurn: baseScenario.monthlyChurn * 0.5),
        () => _copyExitParams(exitParams),
      ),
      (
        'price', 'ARPU',
        () => baseScenario.copyWith(avgMonthlyPriceD2C: baseScenario.avgMonthlyPriceD2C * 0.7),
        () => _copyExitParams(exitParams),
        () => baseScenario.copyWith(avgMonthlyPriceD2C: baseScenario.avgMonthlyPriceD2C * 1.5),
        () => _copyExitParams(exitParams),
      ),
      (
        'cac', 'CAC',
        () => baseScenario.copyWith(cacD2C: baseScenario.cacD2C * 1.8),
        () => _copyExitParams(exitParams),
        () => baseScenario.copyWith(cacD2C: baseScenario.cacD2C * 0.6),
        () => _copyExitParams(exitParams),
      ),
      (
        'margin', 'Gross Margin',
        () => baseScenario.copyWith(grossMarginD2C: (baseScenario.grossMarginD2C * 0.8).clamp(0.2, 0.95)),
        () => _copyExitParams(exitParams),
        () => baseScenario.copyWith(grossMarginD2C: (baseScenario.grossMarginD2C * 1.2).clamp(0.2, 0.95)),
        () => _copyExitParams(exitParams),
      ),
      (
        'contracts', 'Corp Contracts',
        () => baseScenario.copyWith(corporateContractsPerYear: (baseScenario.corporateContractsPerYear * 0.4).round()),
        () => _copyExitParams(exitParams),
        () => baseScenario.copyWith(corporateContractsPerYear: (baseScenario.corporateContractsPerYear * 2.5).round()),
        () => _copyExitParams(exitParams),
      ),
      (
        'exitMult', 'Exit Multiple',
        () => baseScenario,
        () {
          final e = _copyExitParams(exitParams);
          e.arrMultiple *= 0.5;
          e.ebitdaMultiple *= 0.5;
          e.revenueMultiple *= 0.5;
          return e;
        },
        () => baseScenario,
        () {
          final e = _copyExitParams(exitParams);
          e.arrMultiple *= 2.0;
          e.ebitdaMultiple *= 2.0;
          e.revenueMultiple *= 2.0;
          return e;
        },
      ),
      (
        'fixedCosts', 'Fixed Costs',
        () => baseScenario.copyWith(monthlyFixedCosts: baseScenario.monthlyFixedCosts * 1.5),
        () => _copyExitParams(exitParams),
        () => baseScenario.copyWith(monthlyFixedCosts: baseScenario.monthlyFixedCosts * 0.7),
        () => _copyExitParams(exitParams),
      ),
    ];

    final bars = <TornadoBar>[];
    for (final v in variables) {
      final lowMoic = moicFor(v.$3(), v.$4());
      final highMoic = moicFor(v.$5(), v.$6());
      bars.add(TornadoBar(
        variableName: v.$1,
        label: v.$2,
        lowMoic: lowMoic,
        highMoic: highMoic,
        baseMoic: baseMoic,
      ));
    }

    // Sort by spread descending
    bars.sort((a, b) => b.spread.compareTo(a.spread));
    return bars;
  }

  /// Weighted scenario analysis — 3 presets with probability weights.
  static List<WeightedScenarioResult> computeWeightedScenarios({
    required DealConfig dealConfig,
    required ConvertibleParams convertibleParams,
    required ExitParams exitParams,
    required Map<String, double> capTablePercents,
  }) {
    final presets = [
      (GrowthScenario.conservative(), 'Conservative', 0.30),
      (GrowthScenario.base(), 'Base', 0.50),
      (GrowthScenario.optimistic(), 'Optimistic', 0.20),
    ];

    return presets.map((p) {
      final yearly = projectYearly(p.$1);
      final valuations = computeExitValuations(exitParams, yearly);
      final exitValue = primaryExitValue(exitParams, valuations);

      final waterfall = computeWaterfall(
        exitValue: exitValue,
        exitParams: exitParams,
        dealConfig: dealConfig,
        convertibleParams: convertibleParams,
        capTablePercents: capTablePercents,
      );

      final fundReturn = waterfall.distributions['Fondo Pre-Seed'] ?? 0;
      final moic = dealConfig.ticketEur > 0
          ? fundReturn / dealConfig.ticketEur
          : 0.0;
      final irr = moic > 0 && exitParams.exitYear > 0
          ? pow(moic, 1 / exitParams.exitYear).toDouble() - 1
          : 0.0;

      return WeightedScenarioResult(
        scenarioName: p.$2,
        weight: p.$3,
        moic: moic,
        irr: irr,
        exitValue: exitValue,
      );
    }).toList();
  }

  static ExitParams _copyExitParams(ExitParams p) => ExitParams(
    exitYear: p.exitYear,
    arrMultiple: p.arrMultiple,
    ebitdaMultiple: p.ebitdaMultiple,
    revenueMultiple: p.revenueMultiple,
    primaryMethod: p.primaryMethod,
    liquidationPreference: p.liquidationPreference,
    founderBonusEnabled: p.founderBonusEnabled,
    founderBonusPercent: p.founderBonusPercent,
    founderBonusThreshold: p.founderBonusThreshold,
    exitMode: p.exitMode,
    acquirerType: p.acquirerType,
    secondaryRound: p.secondaryRound,
    secondaryDiscount: p.secondaryDiscount,
    ipoMarket: p.ipoMarket,
    ipoFlottante: p.ipoFlottante,
    ipoLockupMonths: p.ipoLockupMonths,
    buybackYear: p.buybackYear,
    buybackInstallments: p.buybackInstallments,
    liquidationAssetRecovery: p.liquidationAssetRecovery,
  );
}
