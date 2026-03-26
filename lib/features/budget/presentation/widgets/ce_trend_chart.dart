import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/features/budget/engine/budget_engine.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';

// ── Budget phases ──

class _Phase {
  const _Phase(this.label, this.icon, this.color, this.start, this.span);
  final String label;
  final IconData icon;
  final Color color;
  final int start; // 0-based month index
  final int span;
  int get end => start + span;
}

List<_Phase> _buildPhases(AppLocalizations l) => [
  _Phase(l.bgPhasePreLaunch, Icons.rocket_launch_rounded,   const Color(0xFF5C6BC0), 0,  3),
  _Phase(l.bgPhaseLaunch,    Icons.play_circle_rounded,     const Color(0xFF1565C0), 3,  3),
  _Phase(l.bgPhaseTraction,  Icons.trending_up_rounded,     const Color(0xFF00897B), 6,  3),
  _Phase(l.bgPhaseConsolidation, Icons.shield_rounded,      const Color(0xFFEF6C00), 9,  3),
  _Phase(l.bgPhaseScaling,   Icons.speed_rounded,           const Color(0xFF2E7D32), 12, 3),
  _Phase(l.bgPhaseGrowth,    Icons.auto_graph_rounded,      const Color(0xFF1B5E20), 15, 3),
];

/// P&L trend chart — 3 lines over 18 months with phase background bands
/// and phase chips below the chart aligned to the bands.
class CeTrendChart extends StatelessWidget {
  const CeTrendChart({super.key, required this.pnls});
  final List<MonthlyPnL> pnls;

  static const _leftReserved = 52.0;

  static final _compact = NumberFormat.compactCurrency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    if (pnls.length < 2) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;
    final n = pnls.length;
    final phases = _buildPhases(l);

    final revenueSpots = <FlSpot>[];
    final costsSpots = <FlSpot>[];
    final ebitdaSpots = <FlSpot>[];

    for (var i = 0; i < n; i++) {
      final p = pnls[i];
      revenueSpots.add(FlSpot(i.toDouble(), p.revenueBudget));
      costsSpots.add(FlSpot(i.toDouble(), p.cogsBudget + p.opexBudget));
      ebitdaSpots.add(FlSpot(i.toDouble(), p.ebitdaBudget));
    }

    final visiblePhases = phases.where((p) => p.start < n).toList();

    // ── Colored background bands ──
    final bandAnnotations = <VerticalRangeAnnotation>[
      for (final p in visiblePhases)
        VerticalRangeAnnotation(
          x1: (p.start - 0.5).clamp(-0.5, n - 0.5),
          x2: (p.end - 0.5).clamp(-0.5, n - 0.5),
          color: p.color.withValues(alpha: isDark ? 0.18 : 0.10),
        ),
    ];

    // ── Phase separator lines ──
    final verticalLines = <VerticalLine>[
      for (final p in visiblePhases)
        if (p.start > 0 && p.start < n)
          VerticalLine(
            x: p.start - 0.5,
            color: p.color.withValues(alpha: isDark ? 0.35 : 0.22),
            strokeWidth: 1,
            dashArray: [3, 3],
          ),
    ];

    return Container(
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
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Title + line legend ──
          Row(
            children: [
              Text(l.bgTrendPL,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface)),
              const Spacer(),
              _lineLegend(l.bgRevenueChart, const Color(0xFF2D6A4F)),
              const SizedBox(width: 12),
              _lineLegend(l.bgCostsChart, const Color(0xFFC62828)),
              const SizedBox(width: 12),
              _lineLegend(l.bgEbitdaChart, const Color(0xFF1565C0)),
            ],
          ),
          const SizedBox(height: 12),
          // ── Chart ──
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                lineBarsData: [
                  _line(revenueSpots, const Color(0xFF2D6A4F)),
                  _line(costsSpots, const Color(0xFFC62828)),
                  _line(ebitdaSpots, const Color(0xFF1565C0), dashed: true),
                ],
                rangeAnnotations: RangeAnnotations(
                    verticalRangeAnnotations: bandAnnotations),
                extraLinesData: ExtraLinesData(
                  verticalLines: verticalLines,
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: n > 12 ? 3 : 1,
                      reservedSize: 22,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= n) {
                          return const SizedBox.shrink();
                        }
                        return Text(
                          'M${i + 1}',
                          style: TextStyle(
                              fontSize: 9, color: Colors.grey[500]),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: _leftReserved,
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
                clipData: const FlClipData.all(),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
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
                    maxContentWidth: 220,
                    getTooltipItems: (spots) {
                      final labels = [l.bgRevenueChart, l.bgCostsChart, l.bgEbitdaChart];
                      final month = 'M${spots.first.x.toInt() + 1}';
                      return spots.asMap().entries.map((e) {
                        final label =
                            e.key < labels.length ? labels[e.key] : '';
                        return LineTooltipItem(
                          '${e.key == 0 ? '$month\n' : ''}$label: ${_compact.format(e.value.y)}',
                          TextStyle(
                              fontSize: 13,
                              color: e.value.bar.color,
                              fontWeight: FontWeight.w700,
                              height: 1.4),
                        );
                      }).toList();
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          // ── Phase chips centered under each band ──
          Padding(
            padding: const EdgeInsets.only(left: _leftReserved),
            child: Row(
              children: [
                for (var i = 0; i < visiblePhases.length; i++)
                  Expanded(
                    flex: visiblePhases[i].span,
                    child: Center(child: _PhaseChip(phase: visiblePhases[i])),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ──

  Widget _lineLegend(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: 10,
            height: 3,
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
      ],
    );
  }

  LineChartBarData _line(List<FlSpot> spots, Color color,
      {bool dashed = false}) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      curveSmoothness: 0.2,
      color: color,
      barWidth: 2,
      dotData: const FlDotData(show: false),
      dashArray: dashed ? [6, 3] : null,
    );
  }
}

class _PhaseChip extends StatelessWidget {
  const _PhaseChip({required this.phase});
  final _Phase phase;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: phase.color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: phase.color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(phase.icon, size: 9, color: phase.color),
          const SizedBox(width: 2),
          Text(
            phase.label,
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              color: phase.color,
            ),
          ),
        ],
      ),
    );
  }
}
