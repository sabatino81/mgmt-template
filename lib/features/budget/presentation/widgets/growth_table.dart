import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/features/budget/models/growth_metrics.dart';
import 'package:mgmt_template/features/budget/presentation/widgets/frozen_table.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';

// ── Phase definitions (same as CE) ──

class _Phase {
  const _Phase(this.label, this.icon, this.color, this.start, this.span);
  final String label;
  final IconData icon;
  final Color color;
  final int start;
  final int span;
}

List<_Phase> _buildPhases(AppLocalizations l) => [
  _Phase(l.bgPhasePreLaunch, Icons.rocket_launch_rounded,   const Color(0xFF5C6BC0), 0,  3),
  _Phase(l.bgPhaseLaunch,    Icons.play_circle_rounded,     const Color(0xFF1565C0), 3,  3),
  _Phase(l.bgPhaseTraction,  Icons.trending_up_rounded,     const Color(0xFF00897B), 6,  3),
  _Phase(l.bgPhaseConsolidation, Icons.shield_rounded,      const Color(0xFFEF6C00), 9,  3),
  _Phase(l.bgPhaseScaling,   Icons.speed_rounded,           const Color(0xFF2E7D32), 12, 3),
  _Phase(l.bgPhaseGrowth,    Icons.auto_graph_rounded,      const Color(0xFF1B5E20), 15, 3),
];

/// Growth driver table — shows subscriber, slot, hectare, and vasetti
/// metrics M1-M18 in a FrozenTable with phase overlay.
class GrowthTable extends StatelessWidget {
  const GrowthTable({super.key, required this.metrics, this.quarterly = false});
  final List<GrowthMetrics> metrics;
  final bool quarterly;

  static final _numFmt = NumberFormat('#,##0', 'it_IT');
  static final _decFmt = NumberFormat('#,##0.00', 'it_IT');

  @override
  Widget build(BuildContext context) {
    if (metrics.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final phases = _buildPhases(l);
    final n = metrics.length;

    // Build periods (monthly or quarterly)
    final periods = quarterly ? _buildQuarterly(metrics) : _buildMonthly(metrics);

    // ── Row definitions ──
    final rowDefs = <_RowDef>[
      _RowDef.section(l.bgSubscribers),
      _RowDef(l.bgB2bNew, (m) => m.b2bNew.toDouble(), color: const Color(0xFF2D6A4F)),
      _RowDef(l.bgB2bChurn, (m) => m.b2bChurn.toDouble(), color: const Color(0xFFC62828)),
      _RowDef(l.bgB2bNet, (m) => m.b2bNet.toDouble(), bold: true, isStock: true),
      _RowDef(l.bgB2cNew, (m) => m.b2cNew.toDouble(), color: const Color(0xFF2D6A4F)),
      _RowDef(l.bgB2cChurn, (m) => m.b2cChurn.toDouble(), color: const Color(0xFFC62828)),
      _RowDef(l.bgB2cNet, (m) => m.b2cNet.toDouble(), bold: true, isStock: true),
      _RowDef(l.bgTotalSubscribers, (m) => m.totalSubs.toDouble(),
          bold: true, highlight: const Color(0xFF1565C0), isStock: true),
      _RowDef.section(l.bgSlotsHectares),
      _RowDef(l.bgSlotMultiplier, (m) => m.slotMultiplier, isDecimal: true, isStock: true),
      _RowDef(l.bgTotalSlots, (m) => m.totalSlots.toDouble(), bold: true, isStock: true),
      _RowDef(l.bgHectares, (m) => m.hectares, isDecimal: true,
          highlight: const Color(0xFF00897B), isStock: true),
      _RowDef.section(l.bgProductionSection),
      _RowDef(l.bgMatureSlots, (m) => m.matureSlots.toDouble(), isStock: true),
      _RowDef(l.bgJarsPerSlot, (m) => m.vasettiPerSlot.toDouble(), isStock: true),
      _RowDef(l.bgTotalJars, (m) => m.totalVasetti.toDouble(),
          bold: true, highlight: const Color(0xFFEF6C00)),
    ];

    // ── Build FrozenRows ──
    final headerRow = _buildHeaderRow(periods, l);
    final dataRows = <FrozenRow>[
      FrozenRow.fromTableRow(headerRow, height: 36),
      for (final def in rowDefs)
        if (def.isSection)
          _sectionFrozenRow(def.label, periods.length)
        else
          _dataFrozenRow(def, periods),
    ];

    // ── Phase overlay ──
    final colWidth = 80.0;
    Widget phaseOverlay;
    if (quarterly) {
      phaseOverlay = Row(
        children: [
          for (final p in phases)
            SizedBox(width: colWidth, child: _PhasePill(phase: p)),
        ],
      );
    } else {
      phaseOverlay = Row(
        children: [
          for (final p in phases.where((p) => p.start < n))
            SizedBox(
              width: colWidth * p.span,
              child: _PhasePill(phase: p),
            ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.show_chart_rounded,
                        size: 14, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  Text(l.bgGrowthDrivers,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.onSurface)),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1565C0).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'M1–M${metrics.length}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1565C0),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            FrozenTable(
              rows: dataRows,
              frozenColumnWidth: 170,
              dataColumnWidth: colWidth,
              topOverlay: phaseOverlay,
              topOverlayFrozen: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(l.bgPhaseHeader,
                      style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: Color(0xFF9E9E9E))),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Build header row ──

  TableRow _buildHeaderRow(List<_Period> periods, AppLocalizations l) {
    const style = TextStyle(fontSize: 11, fontWeight: FontWeight.w700);
    return TableRow(
      decoration: BoxDecoration(
        border: Border(
            bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.2))),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(l.bgMetricHeader, style: style),
        ),
        for (final p in periods)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text(p.label, style: style, textAlign: TextAlign.right),
          ),
      ],
    );
  }

  // ── Section row ──

  FrozenRow _sectionFrozenRow(String label, int colCount) {
    final row = TableRow(
      decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.06)),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          child: Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 10,
                  letterSpacing: 0.5)),
        ),
        for (var i = 0; i < colCount; i++) const SizedBox.shrink(),
      ],
    );
    return FrozenRow.fromTableRow(row, height: 28);
  }

  // ── Data row ──

  FrozenRow _dataFrozenRow(_RowDef def, List<_Period> periods) {
    final style = TextStyle(
      fontSize: 11,
      fontWeight: def.bold ? FontWeight.w700 : FontWeight.w500,
      color: def.color,
    );

    final cells = <Widget>[
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: Text(def.label, style: style, overflow: TextOverflow.ellipsis),
      ),
      for (final p in periods)
        () {
          // For quarterly: take last month's snapshot (not sum)
          final val = p.metrics.length == 1
              ? def.getValue(p.metrics.first)
              : _periodValue(def, p);
          final formatted = def.isDecimal ? _decFmt.format(val) : _numFmt.format(val);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
            child: Text(
              formatted,
              style: TextStyle(
                fontSize: 11,
                fontWeight: def.bold ? FontWeight.w700 : FontWeight.w500,
                color: def.highlight ?? def.color,
              ),
              textAlign: TextAlign.right,
            ),
          );
        }(),
    ];

    final row = TableRow(
      decoration: def.highlight != null
          ? BoxDecoration(color: def.highlight!.withValues(alpha: 0.04))
          : null,
      children: cells,
    );
    return FrozenRow.fromTableRow(row, height: 30);
  }

  /// For quarterly view: stock metrics take the last month's value;
  /// flow metrics (new, churn, vasetti) are summed.
  double _periodValue(_RowDef def, _Period p) {
    if (def.isStock) {
      return def.getValue(p.metrics.last);
    }
    // Flow fields: sum
    return p.metrics.fold(0.0, (sum, m) => sum + def.getValue(m));
  }

  // ── Period builders ──

  static List<_Period> _buildMonthly(List<GrowthMetrics> metrics) {
    return [
      for (int i = 0; i < metrics.length; i++)
        _Period(label: 'M${i + 1}', metrics: [metrics[i]]),
    ];
  }

  static List<_Period> _buildQuarterly(List<GrowthMetrics> metrics) {
    final result = <_Period>[];
    for (int i = 0; i < metrics.length; i += 3) {
      final end = (i + 3).clamp(0, metrics.length);
      result.add(_Period(
        label: 'Q${result.length + 1}',
        metrics: metrics.sublist(i, end),
      ));
    }
    return result;
  }
}

// ── Helpers ──

class _Period {
  const _Period({required this.label, required this.metrics});
  final String label;
  final List<GrowthMetrics> metrics;
}

class _RowDef {
  const _RowDef(
    this.label,
    this.getValue, {
    this.color,
    this.bold = false,
    this.highlight,
    this.isDecimal = false,
    this.isSection = false,
    this.isStock = false,
  });

  const _RowDef.section(this.label)
      : getValue = _zero,
        color = null,
        bold = false,
        highlight = null,
        isDecimal = false,
        isSection = true,
        isStock = false;

  final String label;
  final double Function(GrowthMetrics) getValue;
  final Color? color;
  final bool bold;
  final Color? highlight;
  final bool isDecimal;
  final bool isSection;
  final bool isStock;

  static double _zero(GrowthMetrics m) => 0;
}

class _PhasePill extends StatelessWidget {
  const _PhasePill({required this.phase});
  final _Phase phase;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              phase.color.withValues(alpha: 0.12),
              phase.color.withValues(alpha: 0.06),
            ],
          ),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: phase.color.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(phase.icon, size: 10, color: phase.color),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                phase.label,
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  color: phase.color,
                  letterSpacing: 0.3,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
