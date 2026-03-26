import 'package:flutter_test/flutter_test.dart';
import 'package:mgmt_template/core/config/models/budget_categories_config.dart';
import 'package:mgmt_template/features/budget/models/budget_entry.dart';
import 'package:mgmt_template/features/budget/models/budget_assumption.dart';
import 'package:mgmt_template/features/budget/models/budget_milestone.dart';
import 'package:mgmt_template/features/budget/models/budget_config.dart';
import 'package:mgmt_template/features/budget/models/cashflow_entry.dart';
import 'package:mgmt_template/features/budget/models/balance_sheet.dart';

void main() {
  // ══════════════════════════════════════════
  //  BudgetEntry
  // ══════════════════════════════════════════

  group('BudgetEntry', () {
    test('fromRow e toRow round-trip', () {
      final row = {
        'id': 'entry-1',
        'simulation_id': 'sim-1',
        'month': '2026-01-01',
        'category': 'ricavi_d2c',
        'subcategory': 'abbonamenti',
        'budget_amount': 15000,
        'actual_amount': 16500,
        'notes': 'Crescita organica',
        'ce_code': 'A1',
        'phase': 'post_round',
      };

      final entry = BudgetEntry.fromRow(row);

      expect(entry.id, 'entry-1');
      expect(entry.simulationId, 'sim-1');
      expect(entry.month.year, 2026);
      expect(entry.month.month, 1);
      expect(entry.category, 'ricavi_d2c');
      expect(entry.subcategory, 'abbonamenti');
      expect(entry.budgetAmount, 15000);
      expect(entry.actualAmount, 16500);
      expect(entry.ceCode, 'A1');
    });

    test('hasActual corretto', () {
      final withActual = BudgetEntry(
        simulationId: 'sim-1',
        month: DateTime(2026, 1),
        category: 'ricavi_d2c',
        budgetAmount: 10000,
        actualAmount: 11000,
      );
      final withoutActual = BudgetEntry(
        simulationId: 'sim-1',
        month: DateTime(2026, 1),
        category: 'ricavi_d2c',
        budgetAmount: 10000,
      );

      expect(withActual.hasActual, true);
      expect(withoutActual.hasActual, false);
    });

    test('variance e variancePercent', () {
      final entry = BudgetEntry(
        simulationId: 'sim-1',
        month: DateTime(2026, 1),
        category: 'ricavi_d2c',
        budgetAmount: 10000,
        actualAmount: 12000,
      );

      expect(entry.variance, 2000);
      expect(entry.variancePercent, 20.0);
      expect(entry.isOverBudget, true);
      expect(entry.isSignificantVariance, true);
    });

    test('variance zero senza actual', () {
      final entry = BudgetEntry(
        simulationId: 'sim-1',
        month: DateTime(2026, 1),
        category: 'ricavi_d2c',
        budgetAmount: 10000,
      );

      expect(entry.variance, 0);
      expect(entry.variancePercent, 0);
      expect(entry.isOverBudget, false);
    });

    test('isSignificantVariance sotto soglia 15%', () {
      final entry = BudgetEntry(
        simulationId: 'sim-1',
        month: DateTime(2026, 1),
        category: 'ricavi_d2c',
        budgetAmount: 10000,
        actualAmount: 11000, // +10%
      );

      expect(entry.isSignificantVariance, false);
    });

    test('copyWith mantiene campi invariati', () {
      final original = BudgetEntry(
        simulationId: 'sim-1',
        month: DateTime(2026, 1),
        category: 'ricavi_d2c',
        budgetAmount: 10000,
      );

      final copied = original.copyWith(budgetAmount: 15000);

      expect(copied.simulationId, 'sim-1');
      expect(copied.category, 'ricavi_d2c');
      expect(copied.budgetAmount, 15000);
    });

    test('toRow esclude campi null', () {
      final entry = BudgetEntry(
        simulationId: 'sim-1',
        month: DateTime(2026, 1),
        category: 'ricavi_d2c',
        budgetAmount: 10000,
      );

      final row = entry.toRow();
      expect(row.containsKey('actual_amount'), false);
      expect(row.containsKey('subcategory'), false);
      expect(row.containsKey('notes'), false);
      expect(row.containsKey('ce_code'), false);
    });

    test('fromRow gestisce valori null', () {
      final row = {
        'simulation_id': 'sim-1',
        'month': '2026-01-01',
        'category': 'ricavi_d2c',
      };

      final entry = BudgetEntry.fromRow(row);
      expect(entry.id, isNull);
      expect(entry.budgetAmount, 0);
      expect(entry.actualAmount, isNull);
      expect(entry.phase, 'post_round');
    });
  });

  // ══════════════════════════════════════════
  //  BudgetCategoriesConfig
  // ══════════════════════════════════════════

  group('BudgetCategoriesConfig', () {
    final config = BudgetCategoriesConfig(
      revenue: [
        const CategoryDef(id: 'ricavi_d2c', label: 'Ricavi D2C', ceCode: 'A1'),
        const CategoryDef(id: 'ricavi_b2b', label: 'Ricavi B2B', ceCode: 'A1'),
        const CategoryDef(id: 'altri_ricavi', label: 'Altri Ricavi', ceCode: 'A5'),
      ],
      variableCosts: [
        const CategoryDef(id: 'costo_prodotto', label: 'COGS', ceCode: 'B6'),
        const CategoryDef(id: 'logistica', label: 'Logistica', ceCode: 'B7'),
      ],
      fixedCosts: [
        const CategoryDef(id: 'team', label: 'Team', ceCode: 'B9'),
        const CategoryDef(id: 'marketing', label: 'Marketing', ceCode: 'B7'),
      ],
      financial: [
        const CategoryDef(id: 'financial_income', label: 'Proventi', ceCode: 'C15'),
        const CategoryDef(id: 'financial_expense', label: 'Oneri', ceCode: 'C17'),
      ],
      taxes: [
        const CategoryDef(id: 'imposte', label: 'Imposte', ceCode: '22'),
      ],
      ceCodeLabels: {
        'A1': 'Ricavi vendite',
        'A5': 'Altri ricavi',
        'B6': 'Materie prime',
        'B7': 'Servizi',
        'B9': 'Personale',
        'C15': 'Proventi finanziari',
        'C17': 'Oneri finanziari',
        '22': 'Imposte',
      },
    );

    test('revenueIds contiene 3 categorie', () {
      expect(config.revenueIds.length, 3);
      expect(config.revenueIds, contains('ricavi_d2c'));
      expect(config.revenueIds, contains('ricavi_b2b'));
      expect(config.revenueIds, contains('altri_ricavi'));
    });

    test('allCostIds = variableCostIds + fixedCostIds', () {
      expect(
        config.allCostIds.length,
        config.variableCostIds.length + config.fixedCostIds.length,
      );
    });

    test('ogni categoria ha un label', () {
      final labels = config.labels;
      for (final cat in config.revenueIds) {
        expect(labels.containsKey(cat), true,
            reason: '$cat manca label');
      }
      for (final cat in config.allCostIds) {
        expect(labels.containsKey(cat), true,
            reason: '$cat manca label');
      }
    });

    test('ogni categoria ha un ceCode', () {
      final codes = config.ceCodes;
      for (final cat in config.revenueIds) {
        expect(codes.containsKey(cat), true,
            reason: '$cat manca ceCode');
      }
      for (final cat in config.allCostIds) {
        expect(codes.containsKey(cat), true,
            reason: '$cat manca ceCode');
      }
    });

    test('financialIds include income and expense', () {
      expect(config.financialIds, contains('financial_income'));
      expect(config.financialIds, contains('financial_expense'));
    });

    test('financialIncomeIds filters correctly', () {
      expect(config.financialIncomeIds, contains('financial_income'));
      expect(config.financialIncomeIds.length, 1);
    });

    test('financialExpenseIds filters correctly', () {
      expect(config.financialExpenseIds, contains('financial_expense'));
      expect(config.financialExpenseIds.length, 1);
    });

    test('allCategories returns all', () {
      // 3 revenue + 2 variable + 2 fixed + 2 financial + 1 taxes = 10
      expect(config.allCategories.length, 10);
    });
  });

  // ══════════════════════════════════════════
  //  CashFlowEntry
  // ══════════════════════════════════════════

  group('CashFlowEntry', () {
    test('fromRow e toRow round-trip', () {
      final row = {
        'id': 'cf-1',
        'simulation_id': 'sim-1',
        'month': '2026-02-01',
        'section': 'operating',
        'line_item': 'risultato_netto',
        'budget_amount': -8000,
        'actual_amount': -7500,
        'phase': 'pre_round',
      };

      final entry = CashFlowEntry.fromRow(row);

      expect(entry.id, 'cf-1');
      expect(entry.section, 'operating');
      expect(entry.lineItem, 'risultato_netto');
      expect(entry.budgetAmount, -8000);
      expect(entry.actualAmount, -7500);
      expect(entry.phase, 'pre_round');
    });

    test('variance con actual', () {
      final entry = CashFlowEntry(
        simulationId: 'sim-1',
        month: DateTime(2026, 1),
        section: 'operating',
        lineItem: 'risultato_netto',
        budgetAmount: -5000,
        actualAmount: -4000,
      );

      expect(entry.variance, 1000); // -4000 - (-5000) = 1000
    });

    test('copyWith funziona', () {
      final entry = CashFlowEntry(
        simulationId: 'sim-1',
        month: DateTime(2026, 1),
        section: 'operating',
        lineItem: 'risultato_netto',
        budgetAmount: -5000,
      );

      final copied = entry.copyWith(actualAmount: -4500);
      expect(copied.budgetAmount, -5000);
      expect(copied.actualAmount, -4500);
    });
  });

  // ══════════════════════════════════════════
  //  CfSection & CfLineItem
  // ══════════════════════════════════════════

  group('CfSection & CfLineItem', () {
    test('ogni sezione ha un label', () {
      expect(CfSection.labels.containsKey('operating'), true);
      expect(CfSection.labels.containsKey('investing'), true);
      expect(CfSection.labels.containsKey('financing'), true);
    });

    test('operatingItems contiene 6 elementi', () {
      expect(CfLineItem.operatingItems.length, 6);
    });

    test('investingItems contiene 3 elementi', () {
      expect(CfLineItem.investingItems.length, 3);
    });

    test('financingItems contiene 3 elementi', () {
      expect(CfLineItem.financingItems.length, 3);
    });

    test('ogni line item ha un label', () {
      for (final item in CfLineItem.operatingItems) {
        expect(CfLineItem.labels.containsKey(item), true,
            reason: '$item manca label');
      }
      for (final item in CfLineItem.investingItems) {
        expect(CfLineItem.labels.containsKey(item), true,
            reason: '$item manca label');
      }
      for (final item in CfLineItem.financingItems) {
        expect(CfLineItem.labels.containsKey(item), true,
            reason: '$item manca label');
      }
    });
  });

  // ══════════════════════════════════════════
  //  BudgetAssumption
  // ══════════════════════════════════════════

  group('BudgetAssumption', () {
    test('fromRow corretto', () {
      final row = {
        'id': 'a-1',
        'simulation_id': 'sim-1',
        'assumption_type': 'revenue',
        'key': 'ARPU D2C',
        'value': 9.90,
        'unit': '\u20AC/mese',
        'benchmark_value': 8.50,
        'benchmark_source': 'SaaS Benchmarks 2025',
        'notes': 'Prezzo medio abbonamento',
      };

      final a = BudgetAssumption.fromRow(row);

      expect(a.key, 'ARPU D2C');
      expect(a.value, 9.90);
      expect(a.benchmarkValue, 8.50);
      expect(a.hasBenchmark, true);
    });

    test('benchmarkDelta e benchmarkDeltaPercent', () {
      final a = BudgetAssumption(
        simulationId: 'sim-1',
        assumptionType: 'revenue',
        key: 'ARPU',
        value: 10.0,
        benchmarkValue: 8.0,
      );

      expect(a.benchmarkDelta, 2.0);
      expect(a.benchmarkDeltaPercent, 25.0);
    });

    test('senza benchmark: delta zero', () {
      final a = BudgetAssumption(
        simulationId: 'sim-1',
        assumptionType: 'revenue',
        key: 'ARPU',
        value: 10.0,
      );

      expect(a.hasBenchmark, false);
      expect(a.benchmarkDelta, 0);
      expect(a.benchmarkDeltaPercent, 0);
    });

    test('toRow esclude campi null', () {
      final a = BudgetAssumption(
        simulationId: 'sim-1',
        assumptionType: 'cost',
        key: 'CAC',
        value: 35.0,
      );

      final row = a.toRow();
      expect(row.containsKey('benchmark_value'), false);
      expect(row.containsKey('benchmark_source'), false);
      expect(row.containsKey('notes'), false);
    });
  });

  // ══════════════════════════════════════════
  //  BudgetMilestone
  // ══════════════════════════════════════════

  group('BudgetMilestone', () {
    test('fromRow corretto', () {
      final row = {
        'id': 'm-1',
        'simulation_id': 'sim-1',
        'phase_number': 1,
        'description': '500 utenti paganti',
        'metric_key': 'paying_users',
        'target_value': 500,
        'actual_value': 350,
        'target_date': '2026-06-30',
        'status': 'inProgress',
      };

      final m = BudgetMilestone.fromRow(row);

      expect(m.description, '500 utenti paganti');
      expect(m.targetValue, 500);
      expect(m.actualValue, 350);
      expect(m.status, MilestoneStatus.inProgress);
      expect(m.targetDate, DateTime(2026, 6, 30));
    });

    test('progress calcolato correttamente', () {
      final m = BudgetMilestone(
        simulationId: 'sim-1',
        phaseNumber: 1,
        description: 'Test',
        metricKey: 'test',
        targetValue: 100,
        actualValue: 75,
      );

      expect(m.progress, 0.75);
    });

    test('progress clamped a 1.0', () {
      final m = BudgetMilestone(
        simulationId: 'sim-1',
        phaseNumber: 1,
        description: 'Test',
        metricKey: 'test',
        targetValue: 100,
        actualValue: 150,
      );

      expect(m.progress, 1.0);
    });

    test('progress zero se target zero', () {
      final m = BudgetMilestone(
        simulationId: 'sim-1',
        phaseNumber: 1,
        description: 'Test',
        metricKey: 'test',
        targetValue: 0,
        actualValue: 50,
      );

      expect(m.progress, 0);
    });

    test('isAchieved e isAtRisk', () {
      final achieved = BudgetMilestone(
        simulationId: 'sim-1',
        phaseNumber: 1,
        description: 'Done',
        metricKey: 'test',
        status: MilestoneStatus.achieved,
      );
      final atRisk = BudgetMilestone(
        simulationId: 'sim-1',
        phaseNumber: 1,
        description: 'Risky',
        metricKey: 'test',
        status: MilestoneStatus.atRisk,
      );

      expect(achieved.isAchieved, true);
      expect(achieved.isAtRisk, false);
      expect(atRisk.isAtRisk, true);
      expect(atRisk.isAchieved, false);
    });

    test('toRow formato data corretto', () {
      final m = BudgetMilestone(
        simulationId: 'sim-1',
        phaseNumber: 2,
        description: 'Test',
        metricKey: 'test',
        targetDate: DateTime(2026, 3, 15),
      );

      final row = m.toRow();
      expect(row['target_date'], '2026-03-15');
      expect(row['phase_number'], 2);
      expect(row['status'], 'notStarted');
    });

    test('fromRow status fallback a notStarted', () {
      final row = {
        'simulation_id': 'sim-1',
        'phase_number': 1,
        'description': 'Test',
        'metric_key': 'test',
        'status': 'unknown_status',
      };

      final m = BudgetMilestone.fromRow(row);
      expect(m.status, MilestoneStatus.notStarted);
    });
  });

  // ══════════════════════════════════════════
  //  DefaultMilestones
  // ══════════════════════════════════════════

  group('DefaultMilestones', () {
    test('fase 1 ha 5 milestone', () {
      expect(DefaultMilestones.phase1.length, 5);
    });

    test('fase 2 ha 5 milestone', () {
      expect(DefaultMilestones.phase2.length, 5);
    });

    test('fase 3 ha 4 milestone', () {
      expect(DefaultMilestones.phase3.length, 4);
    });

    test('tutte le milestone hanno campi obbligatori', () {
      for (final m in DefaultMilestones.phase1) {
        expect(m.desc.isNotEmpty, true);
        expect(m.metric.isNotEmpty, true);
        expect(m.target, greaterThan(0));
      }
    });
  });

  // ══════════════════════════════════════════
  //  BudgetConfig
  // ══════════════════════════════════════════

  group('BudgetConfig', () {
    test('fromRow corretto', () {
      final row = {
        'id': 'cfg-1',
        'simulation_id': 'sim-1',
        'phase': 'preRound',
        'closing_date': '2026-06-30',
        'initial_cash': 200000,
        'runway_alert_months': 6,
        'runway_critical_months': 3,
        'burn_rate_alert_threshold': 1.5,
        'churn_alert_threshold': 0.05,
      };

      final cfg = BudgetConfig.fromRow(row);

      expect(cfg.simulationId, 'sim-1');
      expect(cfg.phase, BudgetPhase.preRound);
      expect(cfg.initialCash, 200000);
      expect(cfg.runwayAlertMonths, 6);
      expect(cfg.runwayCriticalMonths, 3);
      expect(cfg.burnRateAlertThreshold, 1.5);
      expect(cfg.churnAlertThreshold, 0.05);
      expect(cfg.closingDate, DateTime(2026, 6, 30));
    });

    test('fase default preRound con phase sconosciuto', () {
      final row = {
        'simulation_id': 'sim-1',
        'phase': 'unknown',
      };

      final cfg = BudgetConfig.fromRow(row);
      expect(cfg.phase, BudgetPhase.preRound);
    });

    test('toRow formato corretto', () {
      final cfg = BudgetConfig(
        simulationId: 'sim-1',
        phase: BudgetPhase.preRound,
        initialCash: 150000,
        closingDate: DateTime(2026, 3, 1),
      );

      final row = cfg.toRow();
      expect(row['phase'], 'preRound');
      expect(row['initial_cash'], 150000);
    });
  });

  // ══════════════════════════════════════════
  //  BalanceSheetSnapshot
  // ══════════════════════════════════════════

  group('BalanceSheetSnapshot', () {
    test('fromRow e totali calcolati', () {
      final row = {
        'id': 'bs-1',
        'simulation_id': 'sim-1',
        'quarter_end': '2026-03-31',
        'data': {
          'immateriali_nette': 15000.0,
          'materiali_nette': 5000.0,
          'crediti_clienti_d2c': 8000.0,
          'crediti_clienti_b2b': 12000.0,
          'rimanenze': 3000.0,
          'crediti_iva': 2000.0,
          'ratei_risconti_attivi': 1000.0,
          'disponibilita_liquide': 100000.0,
          'capitale_sociale': 50000.0,
          'riserva_sovrapprezzo': 0.0,
          'utile_perdita_precedenti': 0.0,
          'utile_perdita_esercizio': -10000.0,
          'fondo_rischi': 2000.0,
          'fondo_tfr': 3000.0,
          'debiti_fornitori': 15000.0,
          'debiti_erario': 5000.0,
          'debito_convertibile': 50000.0,
          'altri_debiti': 1000.0,
          'ratei_risconti_passivi': 20000.0,
        },
      };

      final bs = BalanceSheetSnapshot.fromRow(row);

      expect(bs.quarterEnd, DateTime(2026, 3, 31));

      // Totale Immobilizzazioni = 15k + 5k = 20k
      expect(bs.totaleImmobilizzazioni, 20000);

      // Totale Circolante = 8k + 12k + 3k + 2k + 1k + 100k = 126k
      expect(bs.totaleCircolante, 126000);

      // Totale Attivo = 20k + 126k = 146k
      expect(bs.totaleAttivo, 146000);

      // Totale PN = 50k + 0 + 0 + (-10k) = 40k
      expect(bs.totalePatrimonioNetto, 40000);

      // Totale Fondi = 2k + 3k = 5k
      expect(bs.totaleFondi, 5000);

      // Totale Debiti = 15k + 5k + 50k + 1k = 71k
      expect(bs.totaleDebiti, 71000);

      // Totale Passivo = 40k + 5k + 71k + 20k = 136k
      expect(bs.totalePassivo, 136000);
    });

    test('isBalanced quando quadra', () {
      final row = {
        'simulation_id': 'sim-1',
        'quarter_end': '2026-03-31',
        'data': {
          'immateriali_nette': 0.0,
          'materiali_nette': 0.0,
          'crediti_clienti_d2c': 0.0,
          'crediti_clienti_b2b': 0.0,
          'rimanenze': 0.0,
          'crediti_iva': 0.0,
          'ratei_risconti_attivi': 0.0,
          'disponibilita_liquide': 100000.0,
          'capitale_sociale': 100000.0,
          'riserva_sovrapprezzo': 0.0,
          'utile_perdita_precedenti': 0.0,
          'utile_perdita_esercizio': 0.0,
          'fondo_rischi': 0.0,
          'fondo_tfr': 0.0,
          'debiti_fornitori': 0.0,
          'debiti_erario': 0.0,
          'debito_convertibile': 0.0,
          'altri_debiti': 0.0,
          'ratei_risconti_passivi': 0.0,
        },
      };

      final bs = BalanceSheetSnapshot.fromRow(row);
      expect(bs.totaleAttivo, 100000);
      expect(bs.totalePassivo, 100000);
      expect(bs.isBalanced, true);
    });

    test('indicatori finanziari', () {
      final row = {
        'simulation_id': 'sim-1',
        'quarter_end': '2026-03-31',
        'data': {
          'immateriali_nette': 0.0,
          'materiali_nette': 0.0,
          'crediti_clienti_d2c': 20000.0,
          'crediti_clienti_b2b': 30000.0,
          'rimanenze': 10000.0,
          'crediti_iva': 0.0,
          'ratei_risconti_attivi': 0.0,
          'disponibilita_liquide': 40000.0,
          'capitale_sociale': 50000.0,
          'riserva_sovrapprezzo': 0.0,
          'utile_perdita_precedenti': 0.0,
          'utile_perdita_esercizio': 0.0,
          'fondo_rischi': 0.0,
          'fondo_tfr': 0.0,
          'debiti_fornitori': 30000.0,
          'debiti_erario': 10000.0,
          'debito_convertibile': 0.0,
          'altri_debiti': 0.0,
          'ratei_risconti_passivi': 0.0,
        },
      };

      final bs = BalanceSheetSnapshot.fromRow(row);

      // Circolante: 20k+30k+10k+0+0+40k = 100k
      // Debiti: 30k+10k = 40k
      // Current Ratio = 100k / 40k = 2.5
      expect(bs.currentRatio, 2.5);

      // Quick Ratio = (100k - 10k) / 40k = 2.25
      expect(bs.quickRatio, 2.25);

      // D/E = 40k / 50k = 0.8
      expect(bs.debtToEquity, 0.8);

      // CCN = 100k - 40k = 60k
      expect(bs.capitaleCircolanteNetto, 60000);
    });

    test('current ratio zero con debiti zero', () {
      final row = {
        'simulation_id': 'sim-1',
        'quarter_end': '2026-03-31',
        'data': {
          'immateriali_nette': 0.0,
          'materiali_nette': 0.0,
          'crediti_clienti_d2c': 0.0,
          'crediti_clienti_b2b': 0.0,
          'rimanenze': 0.0,
          'crediti_iva': 0.0,
          'ratei_risconti_attivi': 0.0,
          'disponibilita_liquide': 50000.0,
          'capitale_sociale': 50000.0,
          'riserva_sovrapprezzo': 0.0,
          'utile_perdita_precedenti': 0.0,
          'utile_perdita_esercizio': 0.0,
          'fondo_rischi': 0.0,
          'fondo_tfr': 0.0,
          'debiti_fornitori': 0.0,
          'debiti_erario': 0.0,
          'debito_convertibile': 0.0,
          'altri_debiti': 0.0,
          'ratei_risconti_passivi': 0.0,
        },
      };

      final bs = BalanceSheetSnapshot.fromRow(row);
      expect(bs.currentRatio, 0);
      expect(bs.quickRatio, 0);
      expect(bs.debtToEquity, 0);
    });
  });
}
