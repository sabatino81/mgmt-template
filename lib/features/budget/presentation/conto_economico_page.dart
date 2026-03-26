import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/core/config/config_providers.dart';
import 'package:mgmt_template/core/config/models/budget_categories_config.dart';
import 'package:mgmt_template/features/budget/engine/budget_engine.dart';
import 'package:mgmt_template/features/budget/models/budget_entry.dart';
import 'package:mgmt_template/features/budget/presentation/widgets/ce_trend_chart.dart';
import 'package:mgmt_template/features/budget/presentation/widgets/frozen_table.dart';
import 'package:mgmt_template/features/budget/presentation/widgets/growth_table.dart';
import 'package:mgmt_template/features/budget/providers/budget_providers.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';

class ContoEconomicoPage extends ConsumerWidget {
  const ContoEconomicoPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final companyId = ref.watch(companyBudgetIdProvider);

    final viewMode = ref.watch(ceViewModeProvider);
    final timeView = ref.watch(budgetTimeViewProvider);
    final entriesAsync = ref.watch(budgetEntriesProvider(companyId));
    final pnls = ref.watch(monthlyPnLProvider(companyId));
    final growthAsync = ref.watch(growthMetricsProvider(companyId));
    final budgetCategories = ref.watch(budgetCategoriesProvider);

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.bgCeTitle,
                          style: theme.textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(
                          viewMode == CeViewMode.gestionale
                              ? l.bgCeViewGestionale
                              : l.bgCeViewCivilistica,
                          style: TextStyle(
                              fontSize: 13, color: Colors.grey[500])),
                    ],
                  ),
                ),
                _TimeToggle(timeView: timeView, ref: ref),
                const SizedBox(width: 8),
                _ViewModeToggle(viewMode: viewMode, ref: ref),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: entriesAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(l.errorGeneric(e.toString()))),
              data: (entries) {
                if (entries.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.table_chart_outlined,
                            size: 48, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        Text(l.bgCeNoData,
                            style: TextStyle(
                                fontSize: 14, color: Colors.grey[500])),
                      ],
                    ),
                  );
                }
                return SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 80),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // KPI Strip
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _CeKpiStrip(pnls: pnls),
                      ),
                      const SizedBox(height: 16),
                      // Trend Chart
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: CeTrendChart(pnls: pnls),
                      ),
                      const SizedBox(height: 20),
                      // Growth Metrics Table (driver operativi)
                      growthAsync.when(
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                        data: (gm) => gm.isEmpty
                            ? const SizedBox.shrink()
                            : GrowthTable(
                                metrics: gm,
                                quarterly:
                                    timeView == BudgetTimeView.trimestrale,
                              ),
                      ),
                      const SizedBox(height: 20),
                      // CE Table
                      viewMode == CeViewMode.gestionale
                          ? _GestionaleTable(
                              entries: entries,
                              quarterly: timeView == BudgetTimeView.trimestrale,
                              categories: budgetCategories)
                          : _CivilisticaTable(
                              entries: entries,
                              quarterly: timeView == BudgetTimeView.trimestrale,
                              categories: budgetCategories),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//  Time Toggle (Mensile / Trimestrale)
// ══════════════════════════════════════════

class _TimeToggle extends StatelessWidget {
  const _TimeToggle({required this.timeView, required this.ref});
  final BudgetTimeView timeView;
  final WidgetRef ref;

  static const _accent = Color(0xFF1565C0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _accent.withAlpha(60)),
        boxShadow: [
          BoxShadow(
            color: _accent.withAlpha(12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_accent, _accent.withValues(alpha: 0.7)],
              ),
              borderRadius: BorderRadius.circular(7),
            ),
            child: const Icon(Icons.schedule_rounded,
                size: 13, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ToggleChip(
                  label: AppLocalizations.of(context)!.bgMonthly,
                  icon: Icons.calendar_month_rounded,
                  selected: timeView == BudgetTimeView.mensile,
                  accent: _accent,
                  onTap: () => ref
                      .read(budgetTimeViewProvider.notifier)
                      .set(BudgetTimeView.mensile),
                ),
                _ToggleChip(
                  label: AppLocalizations.of(context)!.bgQuarterly,
                  icon: Icons.date_range_rounded,
                  selected: timeView == BudgetTimeView.trimestrale,
                  accent: _accent,
                  onTap: () => ref
                      .read(budgetTimeViewProvider.notifier)
                      .set(BudgetTimeView.trimestrale),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//  View Mode Toggle (Gestionale / Civilistica)
// ══════════════════════════════════════════

class _ViewModeToggle extends StatelessWidget {
  const _ViewModeToggle({required this.viewMode, required this.ref});
  final CeViewMode viewMode;
  final WidgetRef ref;

  static const _accent = Color(0xFF00897B);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _accent.withAlpha(60)),
        boxShadow: [
          BoxShadow(
            color: _accent.withAlpha(12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_accent, _accent.withValues(alpha: 0.7)],
              ),
              borderRadius: BorderRadius.circular(7),
            ),
            child: const Icon(Icons.view_module_rounded,
                size: 13, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ToggleChip(
                  label: AppLocalizations.of(context)!.bgManagement,
                  icon: Icons.view_list_rounded,
                  selected: viewMode == CeViewMode.gestionale,
                  accent: _accent,
                  onTap: () => ref
                      .read(ceViewModeProvider.notifier)
                      .set(CeViewMode.gestionale),
                ),
                _ToggleChip(
                  label: AppLocalizations.of(context)!.bgStatutory,
                  icon: Icons.gavel_rounded,
                  selected: viewMode == CeViewMode.civilistica,
                  accent: _accent,
                  onTap: () => ref
                      .read(ceViewModeProvider.notifier)
                      .set(CeViewMode.civilistica),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.accent,
  });
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  colors: [accent.withAlpha(30), accent.withAlpha(15)])
              : null,
          color: selected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? accent.withAlpha(80) : Colors.transparent,
            width: selected ? 1.5 : 1,
          ),
          boxShadow: selected
              ? [BoxShadow(color: accent.withAlpha(20), blurRadius: 4)]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 14,
                color: selected ? accent : Colors.grey[500]),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? accent : Colors.grey[500],
                )),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//  Budget Phases — overlay sopra le colonne
// ══════════════════════════════════════════

class _BudgetPhase {
  const _BudgetPhase(this.label, this.icon, this.color, this.startMonth, this.monthSpan);
  final String label;
  final IconData icon;
  final Color color;
  final int startMonth; // 0-based
  final int monthSpan;
}

List<_BudgetPhase> _buildCePhases(AppLocalizations l) => [
  _BudgetPhase(l.bgPhasePreLaunch, Icons.rocket_launch_rounded,   const Color(0xFF5C6BC0), 0,  3),
  _BudgetPhase(l.bgPhaseLaunch,    Icons.play_circle_rounded,     const Color(0xFF1565C0), 3,  3),
  _BudgetPhase(l.bgPhaseTraction,  Icons.trending_up_rounded,     const Color(0xFF00897B), 6,  3),
  _BudgetPhase(l.bgPhaseConsolidation, Icons.shield_rounded,      const Color(0xFFEF6C00), 9,  3),
  _BudgetPhase(l.bgPhaseScaling,   Icons.speed_rounded,           const Color(0xFF2E7D32), 12, 3),
  _BudgetPhase(l.bgPhaseGrowth,    Icons.auto_graph_rounded,      const Color(0xFF1B5E20), 15, 3),
];

/// Builds the scrollable phase overlay row for the data columns.
/// [colWidth] is the width of each data column.
/// [quarterly] toggles between monthly (18 cols) and quarterly (6 cols) views.
Widget _buildPhaseOverlay(double colWidth, bool quarterly, AppLocalizations l) {
  final phases = _buildCePhases(l);
  if (quarterly) {
    // Each quarter = one phase
    return Row(
      children: [
        for (final p in phases)
          SizedBox(
            width: colWidth, // 1 column per phase
            child: _PhasePill(phase: p),
          ),
      ],
    );
  }
  // Monthly: each phase spans 3 columns
  return Row(
    children: [
      for (final p in phases)
        SizedBox(
          width: colWidth * p.monthSpan,
          child: _PhasePill(phase: p),
        ),
    ],
  );
}

/// Frozen-side label aligned with the phase overlay.
Widget _buildPhaseOverlayFrozen(AppLocalizations l) {
  return Padding(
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
  );
}

class _PhasePill extends StatelessWidget {
  const _PhasePill({required this.phase});
  final _BudgetPhase phase;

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

// ══════════════════════════════════════════
//  Quarter helpers
// ══════════════════════════════════════════

/// Groups months into quarters. Returns list of (label, months) pairs.
List<_TimePeriod> _buildPeriods(List<DateTime> months, bool quarterly) {
  if (!quarterly) {
    return [
      for (int i = 0; i < months.length; i++)
        _TimePeriod(label: 'M${i + 1}', months: [months[i]]),
    ];
  }

  // Group consecutive months into quarters of 3
  final result = <_TimePeriod>[];
  for (int i = 0; i < months.length; i += 3) {
    final end = (i + 3).clamp(0, months.length);
    final qMonths = months.sublist(i, end);
    result.add(_TimePeriod(
      label: 'Q${result.length + 1}',
      months: qMonths,
    ));
  }
  return result;
}

class _TimePeriod {
  const _TimePeriod({required this.label, required this.months});
  final String label;
  final List<DateTime> months;
}

// ══════════════════════════════════════════
//  Shared table helpers
// ══════════════════════════════════════════

Map<int, TableColumnWidth> _columnWidths(int periodCount) {
  return {
    0: const FlexColumnWidth(2.2),
    for (var i = 1; i <= periodCount; i++) i: const FlexColumnWidth(1),
  };
}

TableRow _tableHeader(List<_TimePeriod> periods, AppLocalizations l) {
  const style = TextStyle(fontSize: 11, fontWeight: FontWeight.w700);
  return TableRow(
    decoration: BoxDecoration(
      border: Border(
          bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.2))),
    ),
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(l.bgVoce, style: style),
      ),
      for (final p in periods)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child:
              Text(p.label, style: style, textAlign: TextAlign.right),
        ),
    ],
  );
}

TableRow _flexDataRow(
  String label,
  List<_TimePeriod> periods,
  double Function(DateTime) getMonthValue, {
  Color? color,
  bool bold = false,
  Color? bgColor,
  double indent = 0,
}) {
  final eur = NumberFormat.currency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);
  final style = TextStyle(
    fontSize: 11,
    fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
    color: color,
  );

  return TableRow(
    decoration: bgColor != null
        ? BoxDecoration(color: bgColor.withValues(alpha: 0.04))
        : null,
    children: [
      Padding(
        padding: EdgeInsets.fromLTRB(12 + indent, 6, 4, 6),
        child: Text(label,
            style: style, overflow: TextOverflow.ellipsis, maxLines: 1),
      ),
      for (final p in periods) ...[
        () {
          final val = p.months.fold<double>(
              0.0, (sum, m) => sum + getMonthValue(m));
          return Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Text(eur.format(val),
                style: bold
                    ? style.copyWith(
                        color: val >= 0
                            ? (color ?? const Color(0xFF2D6A4F))
                            : const Color(0xFFC62828))
                    : style,
                textAlign: TextAlign.right),
          );
        }(),
      ],
    ],
  );
}

TableRow _sectionHeaderRow(String label, int colCount) {
  return TableRow(
    decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.06)),
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.w800, fontSize: 11)),
      ),
      for (var i = 1; i < colCount; i++) const SizedBox.shrink(),
    ],
  );
}

// ══════════════════════════════════════════
//  Gestionale Table
// ══════════════════════════════════════════

class _GestionaleTable extends StatefulWidget {
  const _GestionaleTable({
    required this.entries,
    required this.quarterly,
    required this.categories,
  });
  final List<BudgetEntry> entries;
  final bool quarterly;
  final BudgetCategoriesConfig categories;

  @override
  State<_GestionaleTable> createState() => _GestionaleTableState();
}

class _GestionaleTableState extends State<_GestionaleTable> {
  final _expanded = <String>{};
  static final _eur = NumberFormat.currency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  List<DateTime> get _months {
    final set = <DateTime>{};
    for (final e in widget.entries) {
      set.add(DateTime(e.month.year, e.month.month));
    }
    return set.toList()..sort();
  }

  double _sum(String category, DateTime month) {
    return widget.entries
        .where((e) =>
            e.category == category &&
            e.month.year == month.year &&
            e.month.month == month.month)
        .fold<double>(0, (s, e) => s + e.budgetAmount);
  }

  double _sumCategories(List<String> categories, DateTime month) {
    var total = 0.0;
    for (final c in categories) {
      total += _sum(c, month);
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final months = _months;
    if (months.isEmpty) return const SizedBox.shrink();

    final l = AppLocalizations.of(context)!;
    final periods = _buildPeriods(months, widget.quarterly);
    final theme = Theme.of(context);

    final cats = widget.categories;
    final revIds = cats.revenueIds;
    final varCostIds = cats.variableCostIds;
    final fixCostIds = cats.fixedCostIds;
    final allCostIds = cats.allCostIds;
    final finIncomeIds = cats.financialIncomeIds;
    final finExpenseIds = cats.financialExpenseIds;
    final taxIds = cats.taxIds;

    final allRows = <TableRow>[
      _tableHeader(periods, l),
      for (final cat in revIds)
        ..._categoryRows(cat, periods),
      _flexDataRow(l.bgTotalRevenue, periods,
          (m) => _sumCategories(revIds, m),
          bold: true,
          color: const Color(0xFF2D6A4F),
          bgColor: const Color(0xFF2D6A4F)),
      for (final cat in varCostIds)
        ..._categoryRows(cat, periods),
      _flexDataRow(l.bgGrossProfit, periods, (m) {
        return _sumCategories(revIds, m) -
            _sumCategories(varCostIds, m);
      }, bold: true, bgColor: const Color(0xFF1565C0)),
      _marginRow(l.bgGrossMarginPct, periods, (m) {
        final rev = _sumCategories(revIds, m);
        final cogs = _sumCategories(varCostIds, m);
        return rev > 0 ? (rev - cogs) / rev * 100 : 0;
      }),
      for (final cat in fixCostIds)
        ..._categoryRows(cat, periods),
      _flexDataRow(l.bgTotalOpCosts, periods,
          (m) => _sumCategories(allCostIds, m),
          bold: true,
          color: const Color(0xFFC62828),
          bgColor: const Color(0xFFC62828)),
      _flexDataRow(l.bgEbitda, periods, (m) {
        return _sumCategories(revIds, m) -
            _sumCategories(allCostIds, m);
      }, bold: true, bgColor: const Color(0xFF1565C0)),
      _marginRow(l.bgEbitdaMarginPct, periods, (m) {
        final rev = _sumCategories(revIds, m);
        final costs = _sumCategories(allCostIds, m);
        return rev > 0 ? (rev - costs) / rev * 100 : 0;
      }),
      for (final cat in finIncomeIds)
        ..._categoryRows(cat, periods),
      for (final cat in finExpenseIds)
        ..._categoryRows(cat, periods),
      for (final cat in taxIds)
        ..._categoryRows(cat, periods),
      _flexDataRow(l.bgNetResult, periods, (m) {
        final rev = _sumCategories(revIds, m);
        final costs = _sumCategories(allCostIds, m);
        final fin = _sumCategories(finIncomeIds, m) -
            _sumCategories(finExpenseIds, m);
        final tax = _sumCategories(taxIds, m);
        return rev - costs + fin - tax;
      }, bold: true, bgColor: const Color(0xFF1B5E20)),
      _marginRow(l.bgNetMarginPct, periods, (m) {
        final rev = _sumCategories(revIds, m);
        final costs = _sumCategories(allCostIds, m);
        final fin = _sumCategories(finIncomeIds, m) -
            _sumCategories(finExpenseIds, m);
        final tax = _sumCategories(taxIds, m);
        return rev > 0 ? (rev - costs + fin - tax) / rev * 100 : 0;
      }),
    ];

    final frozenRows = <FrozenRow>[
      for (var i = 0; i < allRows.length; i++)
        FrozenRow.fromTableRow(allRows[i], height: i == 0 ? 36 : 32),
    ];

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
        child: FrozenTable(
          rows: frozenRows,
          frozenColumnWidth: 200,
          dataColumnWidth: 90,
          topOverlay: _buildPhaseOverlay(90, widget.quarterly, l),
          topOverlayFrozen: _buildPhaseOverlayFrozen(l),
        ),
      ),
    );
  }

  List<TableRow> _categoryRows(
      String category, List<_TimePeriod> periods) {
    final label = widget.categories.labels[category] ?? category;
    final hasSubcategories = widget.entries
        .where((e) => e.category == category && e.subcategory != null)
        .isNotEmpty;
    final isExpanded = _expanded.contains(category);

    final rows = <TableRow>[
      TableRow(
        children: [
          GestureDetector(
            onTap: hasSubcategories
                ? () => setState(() {
                      if (isExpanded) {
                        _expanded.remove(category);
                      } else {
                        _expanded.add(category);
                      }
                    })
                : null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasSubcategories)
                    Icon(
                        isExpanded
                            ? Icons.expand_less
                            : Icons.expand_more,
                        size: 16,
                        color: Colors.grey[400])
                  else
                    const SizedBox(width: 16),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(label,
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
          ),
          for (final p in periods)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Text(
                  _eur.format(p.months.fold<double>(
                      0.0, (sum, m) => sum + _sum(category, m))),
                  style: const TextStyle(fontSize: 11),
                  textAlign: TextAlign.right),
            ),
        ],
      ),
    ];

    if (isExpanded) {
      final subs = <String>{};
      for (final e in widget.entries) {
        if (e.category == category && e.subcategory != null) {
          subs.add(e.subcategory!);
        }
      }
      for (final sub in subs) {
        rows.add(TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(40, 4, 4, 4),
              child: Text(sub,
                  style:
                      TextStyle(fontSize: 10, color: Colors.grey[600])),
            ),
            for (final p in periods)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Text(
                  _eur.format(p.months.fold<double>(
                      0.0,
                      (s, m) =>
                          s +
                          widget.entries
                              .where((e) =>
                                  e.category == category &&
                                  e.subcategory == sub &&
                                  e.month.year == m.year &&
                                  e.month.month == m.month)
                              .fold<double>(
                                  0, (s2, e) => s2 + e.budgetAmount))),
                  textAlign: TextAlign.right,
                  style:
                      TextStyle(fontSize: 10, color: Colors.grey[600]),
                ),
              ),
          ],
        ));
      }
    }

    return rows;
  }

  TableRow _marginRow(
      String label, List<_TimePeriod> periods, double Function(DateTime) getPct) {
    return TableRow(
      decoration: BoxDecoration(
          color: const Color(0xFF1565C0).withValues(alpha: 0.02)),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
          child: Text(label,
              style: TextStyle(
                  fontSize: 9,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey[500])),
        ),
        for (final p in periods) ...[
          () {
            final pctValues = p.months.map(getPct).toList();
            // For quarterly view, average the margins; for monthly, just show
            final avgPct = pctValues.isEmpty
                ? 0.0
                : pctValues.reduce((a, b) => a + b) / pctValues.length;
            final isGood = avgPct > 0;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: (isGood ? const Color(0xFF2D6A4F) : const Color(0xFFC62828))
                      .withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  '${avgPct.toStringAsFixed(1)}%',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: isGood
                        ? const Color(0xFF2D6A4F)
                        : const Color(0xFFC62828),
                  ),
                ),
              ),
            );
          }(),
        ],
      ],
    );
  }
}

// ══════════════════════════════════════════
//  Civilistica Table
// ══════════════════════════════════════════

class _CivilisticaTable extends StatelessWidget {
  const _CivilisticaTable({
    required this.entries,
    required this.quarterly,
    required this.categories,
  });
  final List<BudgetEntry> entries;
  final bool quarterly;
  final BudgetCategoriesConfig categories;

  List<DateTime> get _months {
    final set = <DateTime>{};
    for (final e in entries) {
      set.add(DateTime(e.month.year, e.month.month));
    }
    return set.toList()..sort();
  }

  double _sumByCode(String ceCode, DateTime month) {
    return entries
        .where((e) =>
            categories.ceCodes[e.category] == ceCode &&
            e.month.year == month.year &&
            e.month.month == month.month)
        .fold<double>(0, (s, e) => s + e.budgetAmount);
  }

  double _sumByCodes(List<String> codes, DateTime month) {
    var total = 0.0;
    for (final c in codes) {
      total += _sumByCode(c, month);
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final months = _months;
    if (months.isEmpty) return const SizedBox.shrink();

    final l = AppLocalizations.of(context)!;
    final periods = _buildPeriods(months, quarterly);
    final colCount = periods.length + 1;
    final theme = Theme.of(context);

    final allRows = <TableRow>[
      _tableHeader(periods, l),
      _sectionHeaderRow(l.bgCeSectionA, colCount),
      for (final code in ['A1', 'A5']) _codeRow(code, periods),
      _flexDataRow(l.bgCeTotalA, periods,
          (m) => _sumByCodes(['A1', 'A5'], m),
          bold: true,
          color: const Color(0xFF2D6A4F),
          bgColor: const Color(0xFF2D6A4F)),
      _sectionHeaderRow(l.bgCeSectionB, colCount),
      for (final code in ['B6', 'B7', 'B8', 'B9', 'B10', 'B12', 'B14'])
        _codeRow(code, periods),
      _flexDataRow(l.bgCeTotalB, periods,
          (m) => _sumByCodes(
              ['B6', 'B7', 'B8', 'B9', 'B10', 'B12', 'B14'], m),
          bold: true,
          color: const Color(0xFFC62828),
          bgColor: const Color(0xFFC62828)),
      _flexDataRow(l.bgCeDiffAB, periods, (m) {
        return _sumByCodes(['A1', 'A5'], m) -
            _sumByCodes(
                ['B6', 'B7', 'B8', 'B9', 'B10', 'B12', 'B14'], m);
      }, bold: true, bgColor: const Color(0xFF1565C0)),
      _sectionHeaderRow(l.bgCeSectionC, colCount),
      for (final code in ['C15', 'C17']) _codeRow(code, periods),
      _flexDataRow(l.bgCePreTax, periods, (m) {
        final a = _sumByCodes(['A1', 'A5'], m);
        final b = _sumByCodes(
            ['B6', 'B7', 'B8', 'B9', 'B10', 'B12', 'B14'], m);
        final c = _sumByCode('C15', m) - _sumByCode('C17', m);
        return a - b + c;
      }, bold: true, bgColor: const Color(0xFF1565C0)),
      _codeRow('22', periods),
      _flexDataRow(l.bgCeNetResult, periods, (m) {
        final a = _sumByCodes(['A1', 'A5'], m);
        final b = _sumByCodes(
            ['B6', 'B7', 'B8', 'B9', 'B10', 'B12', 'B14'], m);
        final c = _sumByCode('C15', m) - _sumByCode('C17', m);
        final tax = _sumByCode('22', m);
        return a - b + c - tax;
      }, bold: true, bgColor: const Color(0xFF1B5E20)),
    ];

    final frozenRows = <FrozenRow>[
      for (var i = 0; i < allRows.length; i++)
        FrozenRow.fromTableRow(allRows[i], height: i == 0 ? 36 : 32),
    ];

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
        child: FrozenTable(
          rows: frozenRows,
          frozenColumnWidth: 200,
          dataColumnWidth: 90,
          topOverlay: _buildPhaseOverlay(90, quarterly, l),
          topOverlayFrozen: _buildPhaseOverlayFrozen(l),
        ),
      ),
    );
  }

  TableRow _codeRow(String ceCode, List<_TimePeriod> periods) {
    final label = categories.ceCodeLabels[ceCode] ?? ceCode;
    return _flexDataRow(label, periods, (m) => _sumByCode(ceCode, m),
        indent: 12);
  }
}

// ══════════════════════════════════════════
//  CE KPI Strip
// ══════════════════════════════════════════

class _CeKpiStrip extends StatelessWidget {
  const _CeKpiStrip({required this.pnls});
  final List<MonthlyPnL> pnls;

  static final _eur = NumberFormat.currency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    if (pnls.isEmpty) return const SizedBox.shrink();

    final latest = pnls.last;
    final prev = pnls.length > 1 ? pnls[pnls.length - 2] : null;
    final revenue = latest.revenueBudget;
    final costs = latest.cogsBudget + latest.opexBudget;
    final grossMargin = revenue > 0
        ? (latest.grossProfitBudget / revenue * 100)
        : 0.0;
    final ebitdaMargin = revenue > 0
        ? (latest.ebitdaBudget / revenue * 100)
        : 0.0;

    final l = AppLocalizations.of(context)!;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _RevisionChip()),
          const SizedBox(width: 10),
          Expanded(child: _MiniKpi(
            icon: Icons.trending_up_rounded,
            label: l.bgRevenueMonth,
            value: _eur.format(revenue),
            color: const Color(0xFF2D6A4F),
            delta: prev != null && prev.revenueBudget > 0
                ? ((revenue - prev.revenueBudget) / prev.revenueBudget * 100)
                : null,
          )),
          const SizedBox(width: 10),
          Expanded(child: _MiniKpi(
            icon: Icons.pie_chart_outline_rounded,
            label: l.bgGrossMarginLabel,
            value: '${grossMargin.toStringAsFixed(1)}%',
            color: grossMargin > 40 ? const Color(0xFF2D6A4F) : const Color(0xFFE65100),
          )),
          const SizedBox(width: 10),
          Expanded(child: _MiniKpi(
            icon: Icons.show_chart_rounded,
            label: l.bgEbitdaMarginKpi,
            value: '${ebitdaMargin.toStringAsFixed(1)}%',
            color: ebitdaMargin > 0 ? const Color(0xFF2D6A4F) : const Color(0xFFC62828),
          )),
          const SizedBox(width: 10),
          Expanded(child: _MiniKpi(
            icon: Icons.payments_rounded,
            label: l.bgCostsMonth,
            value: _eur.format(costs),
            color: const Color(0xFFC62828),
          )),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//  Revision & Status Chip
// ══════════════════════════════════════════

class _RevisionChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.history_rounded, size: 12, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(l.bgRevisionLabel,
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[500])),
            ],
          ),
          const SizedBox(height: 6),
          const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('Rev 1.0',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1565C0))),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFFF8F00).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                  color: const Color(0xFFFF8F00).withValues(alpha: 0.3)),
            ),
            child: Text(
              l.bgDraftToDiscuss,
              style: const TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w700,
                color: Color(0xFFFF8F00),
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniKpi extends StatelessWidget {
  const _MiniKpi({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.delta,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final double? delta;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(label,
                    style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[500]),
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: color)),
          ),
          if (delta != null) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  delta! >= 0
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  size: 9,
                  color: delta! >= 0
                      ? const Color(0xFF2D6A4F)
                      : const Color(0xFFC62828),
                ),
                Text(
                  '${delta!.abs().toStringAsFixed(1)}% vs prec.',
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                    color: delta! >= 0
                        ? const Color(0xFF2D6A4F)
                        : const Color(0xFFC62828),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
