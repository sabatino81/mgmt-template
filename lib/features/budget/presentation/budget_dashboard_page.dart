import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/features/budget/engine/budget_engine.dart';
import 'package:mgmt_template/features/budget/providers/budget_providers.dart';
import 'package:mgmt_template/features/budget/presentation/widgets/cash_runway_bar.dart';
import 'package:mgmt_template/features/budget/presentation/widgets/ce_trend_chart.dart';
import 'package:mgmt_template/features/budget/presentation/widgets/cf_area_chart.dart';
import 'package:mgmt_template/features/budget/presentation/widgets/kpi_card.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';

class BudgetDashboardPage extends ConsumerWidget {
  const BudgetDashboardPage({super.key});

  static final _eur = NumberFormat.currency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final companyId = ref.watch(companyBudgetIdProvider);

    final kpi = ref.watch(budgetDashboardKpiProvider(companyId));
    final pnls = ref.watch(monthlyPnLProvider(companyId));
    final trajectory = ref.watch(cashTrajectoryProvider(companyId));
    final configAsync = ref.watch(budgetConfigProvider(companyId));
    final cashOverride = ref.watch(initialCashOverrideProvider);
    final cashM0 = cashOverride ??
        configAsync.whenOrNull(data: (c) => c?.initialCash) ??
        400000.0;
    final cashM18 = trajectory.isNotEmpty ? trajectory.last.cashEnd : 0.0;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Cash Runway Bar ──
            CashRunwayBar(
              currentCash: kpi.currentCash,
              runwayMonths: kpi.runwayMonths,
              burnRate: kpi.cashBurn,
              cashM0: cashM0,
              cashM18: cashM18,
              onCashM0Changed: (v) =>
                  ref.read(initialCashOverrideProvider.notifier).set(v),
            ),
            const SizedBox(height: 20),

            // ── KPI Cards ──
            LayoutBuilder(builder: (context, constraints) {
              final cols = constraints.maxWidth > 1100
                  ? 6
                  : constraints.maxWidth > 700
                      ? 3
                      : 2;
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: constraints.maxWidth > 1100 ? 1.05 : 1.4,
                children: [
                  BudgetKpiCard(
                    title: l.mrr,
                    value: _eur.format(kpi.mrr),
                    icon: Icons.trending_up_rounded,
                    deltaPrev: kpi.mrrDelta,
                    deltaBudget: kpi.revenueDeltaVsBudget,
                  ),
                  BudgetKpiCard(
                    title: l.arrProjected,
                    value: _eur.format(kpi.arr),
                    icon: Icons.calendar_month_rounded,
                  ),
                  BudgetKpiCard(
                    title: l.revenueMonth,
                    value: _eur.format(kpi.totalRevenue),
                    icon: Icons.euro_rounded,
                    deltaBudget: kpi.revenueDeltaVsBudget,
                  ),
                  BudgetKpiCard(
                    title: l.costsMonth,
                    value: _eur.format(kpi.totalCosts),
                    icon: Icons.receipt_long_rounded,
                    deltaBudget: kpi.costsDeltaVsBudget,
                    valueColor: const Color(0xFFC62828),
                  ),
                  BudgetKpiCard(
                    title: l.ebitdaMonth,
                    value: _eur.format(kpi.ebitda),
                    icon: Icons.show_chart_rounded,
                    deltaBudget: kpi.ebitdaDeltaVsBudget,
                    valueColor: kpi.ebitda >= 0
                        ? const Color(0xFF2D6A4F)
                        : const Color(0xFFC62828),
                  ),
                  BudgetKpiCard(
                    title: l.cashBurnNet,
                    value: _eur.format(kpi.cashBurn),
                    icon: Icons.local_fire_department_rounded,
                    valueColor: const Color(0xFFE65100),
                  ),
                ],
              );
            }),
            const SizedBox(height: 24),

            // ── CE Trend Chart ──
            if (pnls.isNotEmpty) ...[
              CeTrendChart(pnls: pnls),
              const SizedBox(height: 24),
            ],

            // ── Conto Economico (18 Mesi) ──
            if (pnls.isNotEmpty) ...[
              Text(l.incomeStatement18m,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              _DashboardCeTable(pnls: pnls),
              const SizedBox(height: 24),
            ],

            // ── Cash trajectory chart ──
            if (trajectory.isNotEmpty) ...[
              CfAreaChart(trajectory: trajectory, cashM0: cashM0),
              const SizedBox(height: 24),
            ],

            // ── Budget vs Actual mini table ──
            if (pnls.isNotEmpty) ...[
              Text(l.budgetVsActual,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              _BudgetVsActualMini(pnl: pnls.last),
            ],
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//  Mini budget vs actual table
// ══════════════════════════════════════════

class _BudgetVsActualMini extends StatelessWidget {
  const _BudgetVsActualMini({required this.pnl});
  final MonthlyPnL pnl;

  static final _eur = NumberFormat.currency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(2),
          1: FlexColumnWidth(1.2),
          2: FlexColumnWidth(1.2),
          3: FlexColumnWidth(1.2),
          4: FlexColumnWidth(1),
        },
        children: [
          _headerRow(theme, l),
          _dataRow(l.bgRevenue, pnl.revenueBudget, pnl.revenueActual, theme),
          _dataRow(l.bgCogs, pnl.cogsBudget, pnl.cogsActual, theme,
              invertColor: true),
          _dataRow(
              l.bgGrossProfit, pnl.grossProfitBudget, pnl.grossProfitActual, theme),
          _dataRow(l.bgOpex, pnl.opexBudget, pnl.opexActual, theme,
              invertColor: true),
          _dataRow(l.bgEbitda, pnl.ebitdaBudget, pnl.ebitdaActual, theme,
              bold: true),
        ],
      ),
    );
  }

  TableRow _headerRow(ThemeData theme, AppLocalizations l) {
    const style = TextStyle(fontSize: 11, fontWeight: FontWeight.w700);
    return TableRow(
      decoration: BoxDecoration(
        border: Border(
            bottom: BorderSide(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3))),
      ),
      children: [
        Padding(
            padding: const EdgeInsets.only(bottom: 8), child: Text(l.bgVoce, style: style)),
        Text(l.bgBudget, style: style, textAlign: TextAlign.right),
        Text(l.bgActual, style: style, textAlign: TextAlign.right),
        Text(l.bgDeltaEur, style: style, textAlign: TextAlign.right),
        Text(l.bgDeltaPct, style: style, textAlign: TextAlign.right),
      ],
    );
  }

  TableRow _dataRow(
    String label,
    double budget,
    double? actual,
    ThemeData theme, {
    bool invertColor = false,
    bool bold = false,
  }) {
    final variance = actual != null ? actual - budget : 0.0;
    final variancePct = budget != 0 ? variance / budget * 100 : 0.0;
    final isSignificant = variancePct.abs() > 15;
    final isPositive = invertColor ? variance <= 0 : variance >= 0;
    final varColor = !isSignificant
        ? Colors.grey[500]!
        : isPositive
            ? const Color(0xFF2D6A4F)
            : const Color(0xFFC62828);

    final textStyle = TextStyle(
      fontSize: 12,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
    );

    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(label, style: textStyle),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(_eur.format(budget),
              style: textStyle.copyWith(color: Colors.grey[600]),
              textAlign: TextAlign.right),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
              actual != null ? _eur.format(actual) : '-',
              style: textStyle,
              textAlign: TextAlign.right),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
              actual != null ? _eur.format(variance) : '-',
              style: textStyle.copyWith(color: varColor),
              textAlign: TextAlign.right),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: actual != null
              ? Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: isSignificant
                        ? varColor.withValues(alpha: 0.08)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${variancePct >= 0 ? '+' : ''}${variancePct.toStringAsFixed(1)}%',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: varColor),
                    textAlign: TextAlign.right,
                  ),
                )
              : const Text('-', textAlign: TextAlign.right),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════
//  Dashboard CE Table (18 mesi, solo base)
// ══════════════════════════════════════════

class _DashboardCeTable extends StatelessWidget {
  const _DashboardCeTable({required this.pnls});
  final List<MonthlyPnL> pnls;

  static final _compact = NumberFormat.compactCurrency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final borderColor =
        theme.colorScheme.outlineVariant.withValues(alpha: 0.3);
    final borderSide = BorderSide(color: borderColor, width: 0.5);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Table(
        columnWidths: {
          0: const FixedColumnWidth(56),
          for (var i = 1; i <= pnls.length; i++)
            i: const FlexColumnWidth(),
        },
        defaultColumnWidth: const FlexColumnWidth(),
        border: TableBorder(
          verticalInside: borderSide,
          horizontalInside: borderSide,
        ),
        children: [
          TableRow(
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
            ),
            children: [
              _headerCell(l.bgVoce),
              for (var i = 0; i < pnls.length; i++)
                _headerCell('M${i + 1}'),
            ],
          ),
          _tableRow(l.bgRevenue, pnls.map((p) => p.revenueBudget),
              color: const Color(0xFF2D6A4F)),
          _tableRow(l.bgCogs, pnls.map((p) => p.cogsBudget),
              color: const Color(0xFFC62828)),
          _tableRow(l.bgMargin, pnls.map((p) => p.grossProfitBudget),
              bold: true),
          _tableRow(l.bgOpex, pnls.map((p) => p.opexBudget),
              color: const Color(0xFFC62828)),
          _tableRow(l.bgEbitda, pnls.map((p) => p.ebitdaBudget),
              bold: true),
        ],
      ),
    );
  }

  Widget _headerCell(String label, {bool extraBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
      child: Text(label,
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 9,
              fontWeight: extraBold ? FontWeight.w800 : FontWeight.w700)),
    );
  }

  TableRow _tableRow(String label, Iterable<double> values,
      {Color? color, bool bold = false}) {
    final style = TextStyle(
      fontSize: 9,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
      color: color,
    );

    Widget cell(double v) {
      final c = bold
          ? (v >= 0 ? const Color(0xFF2D6A4F) : const Color(0xFFC62828))
          : color;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
        child: Text(_compact.format(v),
            textAlign: TextAlign.center,
            style: style.copyWith(color: c)),
      );
    }

    return TableRow(children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
        child: Text(label, style: style),
      ),
      for (final v in values) cell(v),
    ]);
  }
}

