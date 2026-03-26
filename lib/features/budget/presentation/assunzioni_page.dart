import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/core/widgets/form/form_section_header.dart';
import 'package:mgmt_template/features/budget/data/assumption_translations.dart';
import 'package:mgmt_template/features/budget/models/budget_assumption.dart';
import 'package:mgmt_template/features/budget/providers/budget_providers.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';

class AssunzioniPage extends ConsumerWidget {
  const AssunzioniPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final companyId = ref.watch(companyBudgetIdProvider);
    final assumptionsAsync = ref.watch(budgetAssumptionsProvider(companyId));

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Expanded(
            child: assumptionsAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(AppLocalizations.of(context)!.errorGeneric(e.toString()))),
              data: (assumptions) {
                if (assumptions.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.tune,
                            size: 48, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        Text(AppLocalizations.of(context)!.budgetAssumptionsEmpty,
                            style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[500])),
                        const SizedBox(height: 6),
                        Text(
                            AppLocalizations.of(context)!.budgetAssumptionsHint,
                            style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[400])),
                      ],
                    ),
                  );
                }
                final groups = _groupByType(assumptions);
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final type in groups.entries) ...[
                        _CategoryCard(
                          type: type.key,
                          assumptions: type.value,
                        ),
                        const SizedBox(height: 16),
                      ],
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

  static Map<String, List<BudgetAssumption>> _groupByType(
      List<BudgetAssumption> assumptions) {
    final grouped = <String, List<BudgetAssumption>>{};
    for (final a in assumptions) {
      grouped.putIfAbsent(a.assumptionType, () => []).add(a);
    }
    return grouped;
  }
}

// ══════════════════════════════════════════
//  Category config — colors, icons, labels
// ══════════════════════════════════════════

class _CatConfig {
  const _CatConfig(this.label, this.icon, this.colors);
  final String label;
  final IconData icon;
  final List<Color> colors;

  Color get accent => colors.first;
}

Map<String, _CatConfig> _buildConfigs(AppLocalizations l) => {
  AssumptionType.revenue: _CatConfig(
    l.assumptionRevenue,
    Icons.trending_up_rounded,
    [const Color(0xFF2D6A4F), const Color(0xFF40916C)],
  ),
  AssumptionType.cost: _CatConfig(
    l.assumptionCost,
    Icons.receipt_long_rounded,
    [const Color(0xFFC62828), const Color(0xFFEF5350)],
  ),
  AssumptionType.funnel: _CatConfig(
    l.assumptionFunnel,
    Icons.filter_alt_rounded,
    [const Color(0xFF1565C0), const Color(0xFF42A5F5)],
  ),
  AssumptionType.churn: _CatConfig(
    l.assumptionChurn,
    Icons.sync_alt_rounded,
    [const Color(0xFFE65100), const Color(0xFFFFA726)],
  ),
  AssumptionType.unitEconomics: _CatConfig(
    l.assumptionUnitEconomics,
    Icons.insights_rounded,
    [const Color(0xFF6A1B9A), const Color(0xFFAB47BC)],
  ),
};

// ══════════════════════════════════════════
//  Category Card (like configuratore deal)
// ══════════════════════════════════════════

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.type,
    required this.assumptions,
  });
  final String type;
  final List<BudgetAssumption> assumptions;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final configs = _buildConfigs(l);
    final cfg = configs[type] ??
        _CatConfig(type, Icons.tune, [Colors.grey, Colors.grey.shade400]);
    final accent = cfg.accent;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withAlpha(60)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormSectionHeader(
              title: cfg.label,
              icon: cfg.icon,
              gradientColors: cfg.colors,
              subtitle: l.parameterCount(assumptions.length),
            ),
            _AssumptionTable(
              assumptions: assumptions,
              accent: accent,
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//  Assumption Table
// ══════════════════════════════════════════

class _AssumptionTable extends StatelessWidget {
  const _AssumptionTable({
    required this.assumptions,
    required this.accent,
  });
  final List<BudgetAssumption> assumptions;
  final Color accent;

  static final _numFmt = NumberFormat('#,##0.##', 'it_IT');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;

    return LayoutBuilder(builder: (context, constraints) {
      return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: accent.withAlpha(30)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
              minWidth: constraints.maxWidth > 1000
                  ? constraints.maxWidth
                  : 1000),
          child: DataTable(
            headingRowHeight: 36,
            dataRowMinHeight: 38,
            dataRowMaxHeight: 38,
            columnSpacing: 16,
            horizontalMargin: 12,
            headingRowColor: WidgetStatePropertyAll(
              accent.withAlpha(15),
            ),
            headingTextStyle:
                const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            dataTextStyle: const TextStyle(fontSize: 11),
            columns: [
              DataColumn(
                  label: SizedBox(width: 180, child: Text(l.parameter))),
              DataColumn(label: Text(l.planValue), numeric: true),
              DataColumn(label: Text(l.unit)),
              DataColumn(label: Text(l.benchmark), numeric: true),
              DataColumn(label: Text(l.source)),
              DataColumn(label: Text(l.deltaVsBench), numeric: true),
              DataColumn(label: Text(l.confidence)),
              DataColumn(label: SizedBox(width: 180, child: Text(l.notes))),
            ],
            rows: [
              for (final a in assumptions) _buildRow(a, Localizations.localeOf(context).languageCode),
            ],
          ),
        ),
      ),
    );
    });
  }

  DataRow _buildRow(BudgetAssumption a, String locale) {
    final hasBench = a.hasBenchmark;
    final deltaColor = !hasBench
        ? Colors.grey[500]!
        : a.benchmarkDeltaPercent.abs() > 20
            ? (a.benchmarkDeltaPercent > 0
                ? const Color(0xFF2D6A4F)
                : const Color(0xFFC62828))
            : Colors.grey[600]!;

    final translatedNotes = AssumptionTranslations.notes(a.notes, locale);
    final translatedSource = AssumptionTranslations.benchmarkSource(a.benchmarkSource, locale);

    return DataRow(cells: [
      DataCell(Text(AssumptionTranslations.key(a.key, locale),
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w500))),
      DataCell(Text(_numFmt.format(a.value),
          textAlign: TextAlign.right,
          style: const TextStyle(fontWeight: FontWeight.w600))),
      DataCell(Text(AssumptionTranslations.unit(a.unit, locale) ?? '-',
          style: TextStyle(fontSize: 10, color: Colors.grey[500]))),
      DataCell(Text(
          hasBench ? _numFmt.format(a.benchmarkValue!) : '-',
          textAlign: TextAlign.right)),
      DataCell(Text(translatedSource ?? '-',
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 10, color: Colors.grey[500]))),
      DataCell(
        hasBench
            ? Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: deltaColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${a.benchmarkDeltaPercent >= 0 ? '+' : ''}${a.benchmarkDeltaPercent.toStringAsFixed(1)}%',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: deltaColor),
                ),
              )
            : const Text('-'),
      ),
      DataCell(_ConfidenceBadge(level: a.confidence)),
      DataCell(
        translatedNotes != null
            ? Tooltip(
                message: translatedNotes,
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 14, color: Colors.grey[400]),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        translatedNotes,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: TextStyle(
                            fontSize: 10, color: Colors.grey[500]),
                      ),
                    ),
                  ],
                ),
              )
            : const Text('-'),
      ),
    ]);
  }
}

// ══════════════════════════════════════════
//  Confidence Badge
// ══════════════════════════════════════════

class _ConfidenceBadge extends StatelessWidget {
  const _ConfidenceBadge({required this.level});
  final String? level;

  static const _colors = <String, (Color, IconData)>{
    'high': (Color(0xFF2D6A4F), Icons.verified_rounded),
    'medium': (Color(0xFF1565C0), Icons.check_circle_outline_rounded),
    'low': (Color(0xFFE65100), Icons.warning_amber_rounded),
  };

  static String _label(String key, AppLocalizations l) => switch (key) {
    'high' => l.confidenceHigh,
    'medium' => l.confidenceMedium,
    'low' => l.confidenceLow,
    _ => key,
  };

  @override
  Widget build(BuildContext context) {
    final style = _colors[level];
    if (style == null) return const Text('-');
    final (color, icon) = style;
    final label = _label(level!, AppLocalizations.of(context)!);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
