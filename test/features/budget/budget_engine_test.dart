import 'package:flutter_test/flutter_test.dart';
import 'package:mgmt_template/core/config/models/budget_categories_config.dart';
import 'package:mgmt_template/features/budget/engine/budget_engine.dart';
import 'package:mgmt_template/features/budget/models/budget_entry.dart';
import 'package:mgmt_template/features/budget/models/cashflow_entry.dart';

void main() {
  // ══════════════════════════════════════════
  //  Test BudgetCategoriesConfig
  // ══════════════════════════════════════════

  final testCategories = BudgetCategoriesConfig(
    revenue: [
      CategoryDef(id: 'ricavi_d2c', label: 'Ricavi D2C', ceCode: 'A1'),
      CategoryDef(id: 'ricavi_b2b', label: 'Ricavi B2B', ceCode: 'A2'),
    ],
    variableCosts: [
      CategoryDef(
          id: 'costo_prodotto', label: 'Costo Prodotto', ceCode: 'B1'),
      CategoryDef(
          id: 'logistica_spedizioni',
          label: 'Logistica & Spedizioni',
          ceCode: 'B2'),
    ],
    fixedCosts: [
      CategoryDef(
          id: 'team_personale', label: 'Team & Personale', ceCode: 'B3'),
      CategoryDef(
          id: 'marketing_acquisizione',
          label: 'Marketing & Acquisizione',
          ceCode: 'B4'),
    ],
    financial: [],
    taxes: [
      CategoryDef(id: 'imposte', label: 'Imposte', ceCode: 'C1'),
    ],
    ceCodeLabels: {
      'A1': 'Ricavi D2C',
      'A2': 'Ricavi B2B',
      'B1': 'Costo Prodotto',
      'B2': 'Logistica & Spedizioni',
      'B3': 'Team & Personale',
      'B4': 'Marketing & Acquisizione',
      'C1': 'Imposte',
    },
  );

  // ══════════════════════════════════════════
  //  Helper per creare entries di test
  // ══════════════════════════════════════════

  BudgetEntry _entry(
    DateTime month,
    String category,
    double budget, {
    double? actual,
  }) =>
      BudgetEntry(
        simulationId: 'sim-1',
        month: month,
        category: category,
        budgetAmount: budget,
        actualAmount: actual,
      );

  CashFlowEntry _cfEntry(
    DateTime month,
    String section,
    String lineItem,
    double budget, {
    double? actual,
  }) =>
      CashFlowEntry(
        simulationId: 'sim-1',
        month: month,
        section: section,
        lineItem: lineItem,
        budgetAmount: budget,
        actualAmount: actual,
      );

  final jan = DateTime(2026, 1);
  final feb = DateTime(2026, 2);
  final mar = DateTime(2026, 3);

  // ══════════════════════════════════════════
  //  sumBudget
  // ══════════════════════════════════════════

  group('BudgetEngine.sumBudget', () {
    test('somma budget per categorie e mese', () {
      final entries = [
        _entry(jan, 'ricavi_d2c', 10000),
        _entry(jan, 'ricavi_b2b', 5000),
        _entry(jan, 'costo_prodotto', 3000),
        _entry(feb, 'ricavi_d2c', 12000),
      ];

      expect(
        BudgetEngine.sumBudget(entries, jan, ['ricavi_d2c', 'ricavi_b2b']),
        15000,
      );
    });

    test('ritorna 0 se nessun match', () {
      final entries = [_entry(jan, 'ricavi_d2c', 10000)];
      expect(BudgetEngine.sumBudget(entries, feb, ['ricavi_d2c']), 0);
    });

    test('filtra correttamente per mese', () {
      final entries = [
        _entry(jan, 'ricavi_d2c', 10000),
        _entry(feb, 'ricavi_d2c', 12000),
      ];
      expect(BudgetEngine.sumBudget(entries, jan, ['ricavi_d2c']), 10000);
      expect(BudgetEngine.sumBudget(entries, feb, ['ricavi_d2c']), 12000);
    });
  });

  // ══════════════════════════════════════════
  //  sumActual
  // ══════════════════════════════════════════

  group('BudgetEngine.sumActual', () {
    test('ritorna null se nessun actual', () {
      final entries = [_entry(jan, 'ricavi_d2c', 10000)];
      expect(
        BudgetEngine.sumActual(entries, jan, ['ricavi_d2c']),
        isNull,
      );
    });

    test('somma actual quando presenti', () {
      final entries = [
        _entry(jan, 'ricavi_d2c', 10000, actual: 11000),
        _entry(jan, 'ricavi_b2b', 5000, actual: 4500),
      ];
      expect(
        BudgetEngine.sumActual(entries, jan, ['ricavi_d2c', 'ricavi_b2b']),
        15500,
      );
    });

    test('tratta actual mancanti come 0 nel totale', () {
      final entries = [
        _entry(jan, 'ricavi_d2c', 10000, actual: 11000),
        _entry(jan, 'ricavi_b2b', 5000), // no actual
      ];
      // Uno ha actual, l'altro no -> usa 0 per quello senza
      // Ma il metodo ritorna null solo se TUTTI non hanno actual
      expect(
        BudgetEngine.sumActual(entries, jan, ['ricavi_d2c', 'ricavi_b2b']),
        11000, // 11000 + 0
      );
    });
  });

  // ══════════════════════════════════════════
  //  computeMonthlyPnL
  // ══════════════════════════════════════════

  group('BudgetEngine.computeMonthlyPnL', () {
    test('calcola P&L correttamente', () {
      final entries = [
        _entry(jan, 'ricavi_d2c', 20000),
        _entry(jan, 'ricavi_b2b', 10000),
        _entry(jan, 'costo_prodotto', 5000),
        _entry(jan, 'logistica_spedizioni', 2000),
        _entry(jan, 'team_personale', 8000),
        _entry(jan, 'marketing_acquisizione', 3000),
        _entry(jan, 'imposte', 1000),
      ];

      final pnl =
          BudgetEngine.computeMonthlyPnL(entries, jan, testCategories);

      expect(pnl.month, jan);
      expect(pnl.revenueBudget, 30000); // 20k + 10k
      expect(pnl.cogsBudget, 7000); // 5k + 2k
      expect(pnl.grossProfitBudget, 23000); // 30k - 7k
      expect(pnl.opexBudget, 11000); // 8k + 3k
      expect(pnl.ebitdaBudget, 12000); // 23k - 11k
      expect(pnl.taxBudget, 1000);
    });

    test('P&L con actual', () {
      final entries = [
        _entry(jan, 'ricavi_d2c', 20000, actual: 22000),
        _entry(jan, 'costo_prodotto', 5000, actual: 6000),
        _entry(jan, 'team_personale', 8000, actual: 8500),
      ];

      final pnl =
          BudgetEngine.computeMonthlyPnL(entries, jan, testCategories);

      expect(pnl.revenueActual, 22000);
      expect(pnl.cogsActual, 6000);
      expect(pnl.grossProfitActual, 16000); // 22k - 6k
      expect(pnl.opexActual, 8500);
      expect(pnl.ebitdaActual, 7500); // 16k - 8.5k
    });

    test('P&L con mese vuoto', () {
      final pnl =
          BudgetEngine.computeMonthlyPnL([], jan, testCategories);
      expect(pnl.revenueBudget, 0);
      expect(pnl.cogsBudget, 0);
      expect(pnl.ebitdaBudget, 0);
    });
  });

  // ══════════════════════════════════════════
  //  computeAllPnL
  // ══════════════════════════════════════════

  group('BudgetEngine.computeAllPnL', () {
    test('genera P&L per ogni mese presente', () {
      final entries = [
        _entry(jan, 'ricavi_d2c', 10000),
        _entry(feb, 'ricavi_d2c', 12000),
        _entry(mar, 'ricavi_d2c', 15000),
      ];

      final pnls = BudgetEngine.computeAllPnL(entries, testCategories);

      expect(pnls.length, 3);
      expect(pnls[0].month, jan);
      expect(pnls[1].month, feb);
      expect(pnls[2].month, mar);
      expect(pnls[0].revenueBudget, 10000);
      expect(pnls[2].revenueBudget, 15000);
    });

    test('ritorna lista vuota senza entries', () {
      expect(BudgetEngine.computeAllPnL([], testCategories), isEmpty);
    });

    test('ordina per mese', () {
      final entries = [
        _entry(mar, 'ricavi_d2c', 15000),
        _entry(jan, 'ricavi_d2c', 10000),
        _entry(feb, 'ricavi_d2c', 12000),
      ];

      final pnls = BudgetEngine.computeAllPnL(entries, testCategories);
      expect(pnls[0].month.month, 1);
      expect(pnls[1].month.month, 2);
      expect(pnls[2].month.month, 3);
    });
  });

  // ══════════════════════════════════════════
  //  Cash Trajectory
  // ══════════════════════════════════════════

  group('BudgetEngine.computeCashTrajectory', () {
    test('calcola traiettoria cassa corretta', () {
      final entries = [
        _cfEntry(jan, 'operating', 'risultato_netto', -5000),
        _cfEntry(jan, 'financing', 'incasso_equity', 50000),
        _cfEntry(feb, 'operating', 'risultato_netto', -6000),
      ];

      final trajectory =
          BudgetEngine.computeCashTrajectory(entries, 100000);

      expect(trajectory.length, 2);

      // Gennaio
      expect(trajectory[0].cashStart, 100000);
      expect(trajectory[0].operatingBudget, -5000);
      expect(trajectory[0].financingBudget, 50000);
      expect(trajectory[0].netChangeBudget, 45000); // -5k + 50k
      expect(trajectory[0].cashEndBudget, 145000);

      // Febbraio
      expect(trajectory[1].cashStart, 145000);
      expect(trajectory[1].operatingBudget, -6000);
      expect(trajectory[1].cashEndBudget, 139000);
    });

    test('gestisce actual quando presenti', () {
      final entries = [
        _cfEntry(jan, 'operating', 'risultato_netto', -5000,
            actual: -4000),
      ];

      final trajectory =
          BudgetEngine.computeCashTrajectory(entries, 100000);

      expect(trajectory[0].operatingActual, -4000);
      expect(trajectory[0].cashEndActual, 96000); // 100k - 4k
      expect(trajectory[0].cashEnd, 96000); // usa actual
    });

    test('lista vuota con entries vuote', () {
      expect(BudgetEngine.computeCashTrajectory([], 100000), isEmpty);
    });

    test('cashEnd usa budget se no actual', () {
      final entries = [
        _cfEntry(jan, 'operating', 'risultato_netto', -5000),
      ];

      final trajectory =
          BudgetEngine.computeCashTrajectory(entries, 100000);

      expect(trajectory[0].cashEndActual, isNull);
      expect(trajectory[0].cashEnd, 95000); // fallback a budget
    });
  });

  // ══════════════════════════════════════════
  //  Runway & Burn
  // ══════════════════════════════════════════

  group('BudgetEngine.runwayMonths', () {
    test('calcola runway correttamente', () {
      expect(BudgetEngine.runwayMonths(100000, 10000), 10.0);
      expect(BudgetEngine.runwayMonths(50000, 5000), 10.0);
    });

    test('runway infinito se burn zero o negativo', () {
      expect(BudgetEngine.runwayMonths(100000, 0), double.infinity);
      expect(BudgetEngine.runwayMonths(100000, -5000), double.infinity);
    });

    test('runway zero se cassa zero', () {
      expect(BudgetEngine.runwayMonths(0, 10000), 0.0);
    });
  });

  group('BudgetEngine.avgBurnRate', () {
    test('calcola burn medio sugli ultimi mesi', () {
      final trajectory = [
        MonthlyCash(
          month: jan,
          cashStart: 100000,
          operatingBudget: -5000,
          investingBudget: 0,
          financingBudget: 0,
          netChangeBudget: -5000,
          cashEndBudget: 95000,
          netChangeActual: -5000,
        ),
        MonthlyCash(
          month: feb,
          cashStart: 95000,
          operatingBudget: -7000,
          investingBudget: 0,
          financingBudget: 0,
          netChangeBudget: -7000,
          cashEndBudget: 88000,
          netChangeActual: -7000,
        ),
        MonthlyCash(
          month: mar,
          cashStart: 88000,
          operatingBudget: -9000,
          investingBudget: 0,
          financingBudget: 0,
          netChangeBudget: -9000,
          cashEndBudget: 79000,
          netChangeActual: -9000,
        ),
      ];

      // Media ultimi 3: (5k + 7k + 9k) / 3 = 7000
      expect(BudgetEngine.avgBurnRate(trajectory), 7000);
    });

    test('ritorna 0 senza actual negativi', () {
      final trajectory = [
        MonthlyCash(
          month: jan,
          cashStart: 100000,
          operatingBudget: 5000,
          investingBudget: 0,
          financingBudget: 0,
          netChangeBudget: 5000,
          cashEndBudget: 105000,
          netChangeActual: 5000, // positivo, non e burn
        ),
      ];

      expect(BudgetEngine.avgBurnRate(trajectory), 0);
    });

    test('ritorna 0 con lista vuota', () {
      expect(BudgetEngine.avgBurnRate([]), 0);
    });
  });

  // ══════════════════════════════════════════
  //  Break Even
  // ══════════════════════════════════════════

  group('BudgetEngine.breakEvenMonth', () {
    test('trova il primo mese con EBITDA positivo', () {
      final entries = [
        _entry(jan, 'ricavi_d2c', 10000),
        _entry(jan, 'team_personale', 15000),
        _entry(feb, 'ricavi_d2c', 20000),
        _entry(feb, 'team_personale', 15000),
      ];

      final pnls = BudgetEngine.computeAllPnL(entries, testCategories);
      // Gennaio: EBITDA = 10k - 15k = -5k
      // Febbraio: EBITDA = 20k - 15k = 5k
      expect(BudgetEngine.breakEvenMonth(pnls), 2);
    });

    test('ritorna null se mai in pareggio', () {
      final entries = [
        _entry(jan, 'ricavi_d2c', 5000),
        _entry(jan, 'team_personale', 15000),
      ];
      final pnls = BudgetEngine.computeAllPnL(entries, testCategories);
      expect(BudgetEngine.breakEvenMonth(pnls), isNull);
    });

    test('ritorna 1 se subito in pareggio', () {
      final entries = [
        _entry(jan, 'ricavi_d2c', 20000),
        _entry(jan, 'team_personale', 10000),
      ];
      final pnls = BudgetEngine.computeAllPnL(entries, testCategories);
      expect(BudgetEngine.breakEvenMonth(pnls), 1);
    });
  });

  // ══════════════════════════════════════════
  //  DSO / DPO / CCC
  // ══════════════════════════════════════════

  group('KPI finanziari', () {
    test('DSO corretto', () {
      // 15000 crediti, 30000 revenue B2B, 30 giorni
      expect(BudgetEngine.dso(15000, 30000, 30), 15.0);
    });

    test('DSO zero se revenue zero', () {
      expect(BudgetEngine.dso(15000, 0, 30), 0);
    });

    test('DPO corretto', () {
      // 10000 debiti, 20000 COGS, 30 giorni
      expect(BudgetEngine.dpo(10000, 20000, 30), 15.0);
    });

    test('CCC = DSO - DPO', () {
      expect(BudgetEngine.ccc(45, 30), 15);
      expect(BudgetEngine.ccc(20, 40), -20);
    });
  });

  // ══════════════════════════════════════════
  //  Stress Test
  // ══════════════════════════════════════════

  group('BudgetEngine.stressTest', () {
    test('caso base mantiene revenue originale', () {
      final entries = [
        _entry(jan, 'ricavi_d2c', 20000),
        _entry(jan, 'team_personale', 10000),
      ];

      final result = BudgetEngine.stressTest(
        entries,
        100000,
        testCategories,
        revenueMultiplier: 1.0,
        label: 'Base',
      );

      expect(result.label, 'Base');
      expect(result.revenueMultiplier, 1.0);
      expect(result.runwayMonths, double.infinity); // EBITDA positivo
    });

    test('stress -50% dimezza ricavi', () {
      final entries = [
        _entry(jan, 'ricavi_d2c', 20000),
        _entry(jan, 'team_personale', 25000),
      ];

      final result = BudgetEngine.stressTest(
        entries,
        100000,
        testCategories,
        revenueMultiplier: 0.5,
        label: 'Rev -50%',
      );

      expect(result.label, 'Rev -50%');
      expect(result.revenueMultiplier, 0.5);
      // Revenue stressed: 10k, costs: 25k -> EBITDA = -15k
      // netIncome = -15k, operating cash = -15k + ammort(0) = -15k
      // M1 CAPEX = -4k, net change = -19k
      expect(result.adjustedBurn, 19000);
      // cashEnd = 100k - 19k = 81k, runway = 81k / 19k ~ 4.26
      expect(result.runwayMonths, closeTo(4.26, 0.1));
    });

    test('stress non modifica costi', () {
      final entries = [
        _entry(jan, 'ricavi_d2c', 20000),
        _entry(jan, 'costo_prodotto', 5000), // COGS - e revenue category? No
        _entry(jan, 'team_personale', 10000),
      ];

      final base = BudgetEngine.stressTest(
        entries, 100000, testCategories,
        revenueMultiplier: 1.0, label: 'Base',
      );
      final stressed = BudgetEngine.stressTest(
        entries, 100000, testCategories,
        revenueMultiplier: 0.7, label: '-30%',
      );

      // I costi non cambiano, ma il burn rate aumenta perche i ricavi calano
      expect(stressed.revenueMultiplier, 0.7);
      // Burn rate stressed > base (meno ricavi = piu perdita)
      expect(stressed.adjustedBurn, greaterThanOrEqualTo(base.adjustedBurn));
    });
  });

  // ══════════════════════════════════════════
  //  MonthlyPnL computed getters
  // ══════════════════════════════════════════

  group('MonthlyPnL', () {
    test('gross margin budget calcolato correttamente', () {
      final pnl = MonthlyPnL(
        month: jan,
        revenueBudget: 100000,
        cogsBudget: 30000,
        opexBudget: 40000,
        financialBudget: 0,
        taxBudget: 5000,
      );

      expect(pnl.grossProfitBudget, 70000);
      expect(pnl.grossMarginBudget, 70.0);
      expect(pnl.ebitdaBudget, 30000); // 70k - 40k
      expect(pnl.netIncomeBudget, 25000); // 30k + 0 - 5k
    });

    test('gross margin zero con revenue zero', () {
      final pnl = MonthlyPnL(
        month: jan,
        revenueBudget: 0,
        cogsBudget: 0,
        opexBudget: 5000,
        financialBudget: 0,
        taxBudget: 0,
      );

      expect(pnl.grossMarginBudget, 0);
    });

    test('netIncomeActual null senza ebitdaActual', () {
      final pnl = MonthlyPnL(
        month: jan,
        revenueBudget: 100000,
        cogsBudget: 30000,
        opexBudget: 40000,
        financialBudget: 0,
        taxBudget: 0,
      );

      expect(pnl.ebitdaActual, isNull);
      expect(pnl.netIncomeActual, isNull);
    });

    test('netIncomeActual usa financial e tax budget come fallback', () {
      final pnl = MonthlyPnL(
        month: jan,
        revenueBudget: 100000,
        revenueActual: 110000,
        cogsBudget: 30000,
        cogsActual: 35000,
        opexBudget: 40000,
        opexActual: 42000,
        financialBudget: -1000,
        taxBudget: 3000,
      );

      // ebitdaActual = (110k - 35k) - 42k = 33k
      expect(pnl.ebitdaActual, 33000);
      // netIncomeActual = 33k + (-1k) - 3k = 29k (usa budget per financial e tax)
      expect(pnl.netIncomeActual, 29000);
    });
  });

  // ══════════════════════════════════════════
  //  MonthlyCash
  // ══════════════════════════════════════════

  group('MonthlyCash', () {
    test('cashEnd preferisce actual', () {
      final mc = MonthlyCash(
        month: jan,
        cashStart: 100000,
        operatingBudget: -5000,
        investingBudget: 0,
        financingBudget: 0,
        netChangeBudget: -5000,
        cashEndBudget: 95000,
        cashEndActual: 97000,
      );

      expect(mc.cashEnd, 97000);
    });

    test('cashEnd fallback a budget', () {
      final mc = MonthlyCash(
        month: jan,
        cashStart: 100000,
        operatingBudget: -5000,
        investingBudget: 0,
        financingBudget: 0,
        netChangeBudget: -5000,
        cashEndBudget: 95000,
      );

      expect(mc.cashEnd, 95000);
    });
  });
}
