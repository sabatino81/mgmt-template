import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/features/budget/engine/budget_engine.dart';
import 'package:mgmt_template/features/budget/providers/budget_providers.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';

class StressTestPage extends ConsumerWidget {
  const StressTestPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final companyId = ref.watch(companyBudgetIdProvider);

    final stressResults = ref.watch(stressTestProvider(companyId));
    final burn = ref.watch(burnRateProvider(companyId));
    final runway = ref.watch(runwayProvider(companyId));

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.bgStressTitle,
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(l.bgStressSubtitle,
                    style:
                        TextStyle(fontSize: 13, color: Colors.grey[500])),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: stressResults.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.warning_amber,
                            size: 48, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        Text(l.bgStressEmpty,
                            style: TextStyle(
                                fontSize: 14, color: Colors.grey[500])),
                        const SizedBox(height: 6),
                        Text(l.bgStressEmptyHint,
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[400])),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Scenario cards
                        _ScenarioCards(
                          results: stressResults,
                          currentBurn: burn,
                          currentRunway: runway,
                        ),
                        const SizedBox(height: 24),

                        // Comparison table
                        Text(l.bgStressComparison,
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        _ComparisonTable(results: stressResults),
                        const SizedBox(height: 24),

                        // Cash trajectory overlay
                        if (stressResults.any(
                            (r) => r.cashTrajectory.isNotEmpty)) ...[
                          Text(l.bgStressCashProjection,
                              style: theme.textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 12),
                          _CashProjectionChart(results: stressResults),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//  Scenario Cards
// ══════════════════════════════════════════

class _ScenarioCards extends StatelessWidget {
  const _ScenarioCards({
    required this.results,
    required this.currentBurn,
    required this.currentRunway,
  });
  final List<StressResult> results;
  final double currentBurn;
  final double currentRunway;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final cols = constraints.maxWidth > 900
          ? results.length
          : constraints.maxWidth > 500
              ? 2
              : 1;
      return GridView.count(
        crossAxisCount: cols,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.8,
        children: [
          for (final r in results)
            _ScenarioCard(result: r),
        ],
      );
    });
  }
}

class _ScenarioCard extends StatelessWidget {
  const _ScenarioCard({required this.result});
  final StressResult result;

  static final _eur = NumberFormat.currency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final isBase = result.revenueMultiplier == 1.0;
    final runwayOk = result.runwayMonths > 12;
    final runwayWarn =
        result.runwayMonths > 6 && result.runwayMonths <= 12;

    final statusColor = runwayOk
        ? const Color(0xFF2D6A4F)
        : runwayWarn
            ? const Color(0xFFE65100)
            : const Color(0xFFC62828);

    final statusLabel = runwayOk
        ? l.bgStatusSafe
        : runwayWarn
            ? l.bgStatusWarning
            : l.bgStatusCritical;

    final statusIcon = runwayOk
        ? Icons.check_circle_rounded
        : runwayWarn
            ? Icons.warning_rounded
            : Icons.error_rounded;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isBase
              ? theme.colorScheme.primary.withValues(alpha: 0.3)
              : statusColor.withValues(alpha: 0.3),
          width: isBase ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(result.label,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isBase
                            ? theme.colorScheme.primary
                            : null)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 12, color: statusColor),
                    const SizedBox(width: 4),
                    Text(statusLabel,
                        style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: statusColor)),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.bgBurnRate,
                        style: TextStyle(
                            fontSize: 10, color: Colors.grey[500])),
                    Text(_eur.format(result.adjustedBurn),
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFE65100))),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.bgRunway,
                        style: TextStyle(
                            fontSize: 10, color: Colors.grey[500])),
                    Text(
                        result.runwayMonths.isFinite
                            ? '${result.runwayMonths.toStringAsFixed(1)} ${l.bgMonths}'
                            : l.bgMoreThan24,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: statusColor)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Revenue multiplier indicator
          Text(
            l.bgRevenueOfPlan((result.revenueMultiplier * 100).toStringAsFixed(0)),
            style: TextStyle(fontSize: 10, color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//  Comparison Table
// ══════════════════════════════════════════

class _ComparisonTable extends StatelessWidget {
  const _ComparisonTable({required this.results});
  final List<StressResult> results;

  static final _eur = NumberFormat.currency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color:
                theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowHeight: 36,
          dataRowMinHeight: 34,
          dataRowMaxHeight: 34,
          columnSpacing: 24,
          horizontalMargin: 14,
          headingTextStyle:
              const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          dataTextStyle: const TextStyle(fontSize: 11),
          columns: [
            DataColumn(
                label: SizedBox(width: 180, child: Text(l.bgMetric))),
            for (final r in results)
              DataColumn(label: Text(r.label), numeric: true),
          ],
          rows: [
            _metricRow(l.bgRevenuePercent, (r) =>
                '${(r.revenueMultiplier * 100).toStringAsFixed(0)}%'),
            _metricRow(l.bgMonthlyBurnRate, (r) =>
                _eur.format(r.adjustedBurn)),
            _metricRow(l.bgRunwayMonths, (r) =>
                r.runwayMonths.isFinite
                    ? r.runwayMonths.toStringAsFixed(1)
                    : '> 24',
                colorFn: (r) => r.runwayMonths > 12
                    ? const Color(0xFF2D6A4F)
                    : r.runwayMonths > 6
                        ? const Color(0xFFE65100)
                        : const Color(0xFFC62828)),
            _metricRow(l.bgFinalCash, (r) =>
                r.cashTrajectory.isNotEmpty
                    ? _eur.format(r.cashTrajectory.last.cashEnd)
                    : '-',
                colorFn: (r) {
                  if (r.cashTrajectory.isEmpty) return null;
                  return r.cashTrajectory.last.cashEnd > 0
                      ? const Color(0xFF2D6A4F)
                      : const Color(0xFFC62828);
                }),
            _metricRow(l.bgStatusLabel, (r) {
              if (r.runwayMonths > 12) return l.bgSafe;
              if (r.runwayMonths > 6) return l.bgWarning;
              return l.bgCritical;
            }, colorFn: (r) => r.runwayMonths > 12
                ? const Color(0xFF2D6A4F)
                : r.runwayMonths > 6
                    ? const Color(0xFFE65100)
                    : const Color(0xFFC62828)),
          ],
        ),
      ),
    );
  }

  DataRow _metricRow(
    String label,
    String Function(StressResult) format, {
    Color? Function(StressResult)? colorFn,
  }) {
    return DataRow(cells: [
      DataCell(Text(label,
          style: const TextStyle(fontWeight: FontWeight.w500))),
      for (final r in results)
        DataCell(Text(
          format(r),
          textAlign: TextAlign.right,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: colorFn?.call(r),
          ),
        )),
    ]);
  }
}

// ══════════════════════════════════════════
//  Cash Projection Chart (bar overlay)
// ══════════════════════════════════════════

class _CashProjectionChart extends StatelessWidget {
  const _CashProjectionChart({required this.results});
  final List<StressResult> results;

  static const _scenarioColors = [
    Color(0xFF1565C0), // base - blue
    Color(0xFFE65100), // -50% - orange
    Color(0xFFC62828), // -30% - red
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseTrajectory = results.first.cashTrajectory;
    if (baseTrajectory.isEmpty) return const SizedBox.shrink();

    // Find max cash across all scenarios for scaling
    var maxCash = 1.0;
    for (final r in results) {
      for (final m in r.cashTrajectory) {
        if (m.cashEnd.abs() > maxCash) maxCash = m.cashEnd.abs();
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color:
                theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          // Legend
          Row(
            children: [
              for (var i = 0; i < results.length; i++) ...[
                if (i > 0) const SizedBox(width: 16),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _scenarioColors[i % _scenarioColors.length],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 4),
                Text(results[i].label,
                    style: TextStyle(
                        fontSize: 10, color: Colors.grey[600])),
              ],
            ],
          ),
          const SizedBox(height: 16),

          // Chart
          SizedBox(
            height: 180,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var mi = 0;
                    mi < baseTrajectory.length;
                    mi++) ...[
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Stacked mini bars per scenario
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (var si = 0;
                                si < results.length;
                                si++)
                              if (mi < results[si].cashTrajectory.length)
                                Flexible(
                                  child: Container(
                                    width: 8,
                                    height: (results[si]
                                                .cashTrajectory[mi]
                                                .cashEnd
                                                .abs() /
                                            maxCash *
                                            140)
                                        .clamp(2.0, 140.0),
                                    margin:
                                        const EdgeInsets.symmetric(
                                            horizontal: 1),
                                    decoration: BoxDecoration(
                                      color: _scenarioColors[
                                              si %
                                                  _scenarioColors
                                                      .length]
                                          .withValues(
                                              alpha: results[si]
                                                          .cashTrajectory[
                                                              mi]
                                                          .cashEnd >=
                                                      0
                                                  ? 0.7
                                                  : 0.3),
                                      borderRadius:
                                          const BorderRadius.vertical(
                                              top: Radius.circular(2)),
                                    ),
                                  ),
                                ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('M${mi + 1}',
                            style: TextStyle(
                                fontSize: 8,
                                color: Colors.grey[500])),
                      ],
                    ),
                  ),
                  if (mi < baseTrajectory.length - 1)
                    const SizedBox(width: 1),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
