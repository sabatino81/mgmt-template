import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/features/budget/models/balance_sheet.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';

/// Balance sheet composition donuts + equity/debt trend line chart.
class SpCompositionRow extends StatelessWidget {
  const SpCompositionRow({super.key, required this.snapshots});
  final List<BalanceSheetSnapshot> snapshots;

  @override
  Widget build(BuildContext context) {
    if (snapshots.isEmpty) return const SizedBox.shrink();

    final latest = snapshots.last;
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;

    return SizedBox(
      height: 200,
      child: Row(
        children: [
          Expanded(
              child: _DonutCard(
            title: l.bgAssetsComposition,
            sections: [
              _S(l.bgFixedAssetsChart, latest.totaleImmobilizzazioni,
                  const Color(0xFF455A64)),
              _S(
                  l.bgReceivables,
                  latest.creditiClientiD2C + latest.creditiClientiB2B,
                  const Color(0xFF1565C0)),
              _S(l.bgInventoryChart, latest.rimanenze, const Color(0xFF6D4C41)),
              _S(l.bgLiquidity, latest.disponibilitaLiquide,
                  const Color(0xFF2D6A4F)),
              _S(
                  l.bgOther,
                  latest.creditiIva + latest.rateiRiscontiAttivi,
                  const Color(0xFF78909C)),
            ],
            theme: theme,
          )),
          const SizedBox(width: 12),
          Expanded(
              child: _DonutCard(
            title: l.bgLiabilitiesComposition,
            sections: [
              _S(l.bgEquityChart, latest.totalePatrimonioNetto,
                  const Color(0xFF2D6A4F)),
              _S(l.bgProvisionsChart, latest.totaleFondi, const Color(0xFFE65100)),
              _S(l.bgDebtsChart, latest.totaleDebiti, const Color(0xFFC62828)),
              _S(l.bgAccruedDeferred, latest.rateiRiscontiPassivi,
                  const Color(0xFF78909C)),
            ],
            theme: theme,
          )),
          const SizedBox(width: 12),
          Expanded(
              child:
                  _TrendCard(snapshots: snapshots, theme: theme)),
        ],
      ),
    );
  }
}

class _S {
  const _S(this.label, this.value, this.color);
  final String label;
  final double value;
  final Color color;
}

class _DonutCard extends StatelessWidget {
  const _DonutCard(
      {required this.title, required this.sections, required this.theme});
  final String title;
  final List<_S> sections;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final total = sections.fold<double>(0, (s, e) => s + e.value.abs());
    final valid = sections.where((s) => s.value.abs() > 0).toList();

    return Container(
      padding: const EdgeInsets.all(12),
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
          Text(title,
              style: const TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: PieChart(PieChartData(
                    sections: valid
                        .map((s) => PieChartSectionData(
                              value: s.value.abs(),
                              color: s.color,
                              radius: 28,
                              title: '',
                            ))
                        .toList(),
                    centerSpaceRadius: 22,
                    sectionsSpace: 1.5,
                  )),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 4,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final s in valid)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Row(
                            children: [
                              Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                      color: s.color,
                                      borderRadius:
                                          BorderRadius.circular(2))),
                              const SizedBox(width: 4),
                              Expanded(
                                  child: Text(s.label,
                                      style: const TextStyle(fontSize: 8),
                                      overflow: TextOverflow.ellipsis)),
                              Text(
                                total > 0
                                    ? '${(s.value.abs() / total * 100).toStringAsFixed(0)}%'
                                    : '-',
                                style: TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.snapshots, required this.theme});
  final List<BalanceSheetSnapshot> snapshots;
  final ThemeData theme;

  static final _compact = NumberFormat.compactCurrency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);
  static final _mFmt = DateFormat('MMM', 'it_IT');

  @override
  Widget build(BuildContext context) {
    if (snapshots.length < 2) return const SizedBox.shrink();

    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(12),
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
                Text(l.bgTrendEquityDebt,
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w700)),
                const Spacer(),
                _legend(l.bgEquityShort, const Color(0xFF2D6A4F)),
                const SizedBox(width: 8),
                _legend(l.bgDebtsShort, const Color(0xFFC62828)),
              ],
            );
          }),
          const SizedBox(height: 8),
          Expanded(
            child: LineChart(LineChartData(
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    for (var i = 0; i < snapshots.length; i++)
                      FlSpot(i.toDouble(),
                          snapshots[i].totalePatrimonioNetto)
                  ],
                  isCurved: true,
                  curveSmoothness: 0.2,
                  color: const Color(0xFF2D6A4F),
                  barWidth: 2,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color:
                        const Color(0xFF2D6A4F).withValues(alpha: 0.08),
                  ),
                ),
                LineChartBarData(
                  spots: [
                    for (var i = 0; i < snapshots.length; i++)
                      FlSpot(
                          i.toDouble(), snapshots[i].totaleDebiti)
                  ],
                  isCurved: true,
                  curveSmoothness: 0.2,
                  color: const Color(0xFFC62828),
                  barWidth: 2,
                  dotData: const FlDotData(show: false),
                ),
              ],
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                  showTitles: true,
                  interval: snapshots.length > 12 ? 3 : 1,
                  reservedSize: 20,
                  getTitlesWidget: (v, _) {
                    final i = v.toInt();
                    if (i < 0 || i >= snapshots.length) {
                      return const SizedBox.shrink();
                    }
                    return Text(
                        _mFmt.format(snapshots[i].quarterEnd),
                        style: TextStyle(
                            fontSize: 8, color: Colors.grey[500]));
                  },
                )),
                leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 44,
                  getTitlesWidget: (v, _) => Text(
                      _compact.format(v),
                      style: TextStyle(
                          fontSize: 8, color: Colors.grey[500])),
                )),
                topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: isDark
                      ? Colors.white10
                      : Colors.grey.withValues(alpha: 0.15),
                  strokeWidth: 0.5,
                ),
              ),
              borderData: FlBorderData(show: false),
            )),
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
            width: 8,
            height: 3,
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 3),
        Text(label,
            style: TextStyle(fontSize: 9, color: Colors.grey[600])),
      ],
    );
  }
}
