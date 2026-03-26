import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/features/budget/engine/budget_engine.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';

/// Cash position bar chart — green above zero, red below.
class CfAreaChart extends StatelessWidget {
  const CfAreaChart({
    super.key,
    required this.trajectory,
    this.cashM0,
  });
  final List<MonthlyCash> trajectory;
  final double? cashM0;

  static final _compact = NumberFormat.compactCurrency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    if (trajectory.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // M0 (cassa iniziale) + M1..M18 (cashEnd)
    final values = [
      if (cashM0 != null) cashM0!,
      for (final t in trajectory) t.cashEnd,
    ];
    final minY = values.reduce((a, b) => a < b ? a : b);
    final maxY = values.reduce((a, b) => a > b ? a : b);
    final anyNeg = minY < 0;

    const green = Color(0xFF2D6A4F);
    const red = Color(0xFFC62828);

    return Container(
      height: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color:
                theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Builder(builder: (context) {
            final l = AppLocalizations.of(context)!;
            return Row(
              children: [
                Text(l.bgCashPosition,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface)),
                const Spacer(),
                _legend(l.bgPositive, green),
                if (anyNeg) ...[
                  const SizedBox(width: 12),
                  _legend(l.bgNegative, red),
                ],
              ],
            );
          }),
          const SizedBox(height: 12),
          Expanded(
            child: BarChart(
              BarChartData(
                barGroups: [
                  for (var i = 0; i < values.length; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: values[i],
                          fromY: 0,
                          width: trajectory.length > 12 ? 10 : 16,
                          borderRadius: BorderRadius.vertical(
                            top: values[i] >= 0
                                ? const Radius.circular(4)
                                : Radius.zero,
                            bottom: values[i] < 0
                                ? const Radius.circular(4)
                                : Radius.zero,
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: values[i] >= 0
                                ? [
                                    green.withValues(alpha: 0.5),
                                    green,
                                  ]
                                : [
                                    red,
                                    red.withValues(alpha: 0.5),
                                  ],
                          ),
                        ),
                      ],
                    ),
                ],
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      reservedSize: 22,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= values.length) {
                          return const SizedBox.shrink();
                        }
                        final hasM0 = cashM0 != null;
                        final label = hasM0 ? 'M$i' : 'M${i + 1}';
                        // Show every label if <= 12, otherwise every 3rd
                        if (values.length > 14 && i % 3 != 0) {
                          return const SizedBox.shrink();
                        }
                        return Text(
                          label,
                          style: TextStyle(
                              fontSize: 9, color: Colors.grey[500]),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 52,
                      getTitlesWidget: (value, meta) => Text(
                        _compact.format(value),
                        style:
                            TextStyle(fontSize: 9, color: Colors.grey[500]),
                      ),
                    ),
                  ),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: isDark
                        ? Colors.white10
                        : Colors.grey.withValues(alpha: 0.15),
                    strokeWidth: 0.5,
                  ),
                ),
                borderData: FlBorderData(show: false),
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: 0,
                      color: Colors.grey.withValues(alpha: 0.4),
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                  ],
                ),
                minY: minY < 0 ? minY * 1.1 : 0,
                maxY: maxY * 1.1,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipColor: (_) => isDark
                        ? const Color(0xF01E1E2E)
                        : const Color(0xF0FFFFFF),
                    tooltipBorder: BorderSide(
                      color: isDark
                          ? Colors.white24
                          : Colors.grey.shade300,
                    ),
                    tooltipPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    tooltipMargin: 14,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final v = rod.toY;
                      final hasM0 = cashM0 != null;
                      final mLabel = hasM0 ? 'M${group.x}' : 'M${group.x + 1}';
                      return BarTooltipItem(
                        '$mLabel: ${_compact.format(v)}',
                        TextStyle(
                            fontSize: 13,
                            color: v >= 0 ? green : red,
                            fontWeight: FontWeight.w700),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legend(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
      ],
    );
  }
}
