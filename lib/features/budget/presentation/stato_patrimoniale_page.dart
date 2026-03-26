import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/features/budget/models/balance_sheet.dart';
import 'package:mgmt_template/features/budget/presentation/widgets/frozen_table.dart';
import 'package:mgmt_template/features/budget/providers/budget_providers.dart';
import 'package:mgmt_template/features/budget/presentation/widgets/phase_selector.dart';
import 'package:mgmt_template/features/budget/presentation/widgets/sp_charts.dart';
import 'package:mgmt_template/features/budget/presentation/widgets/sparkline_widget.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';

class StatoPatrimonialePage extends ConsumerWidget {
  const StatoPatrimonialePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final companyId = ref.watch(companyBudgetIdProvider);

    final bsAsync = ref.watch(balanceSheetsProvider(companyId));

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Expanded(
            child: bsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(l.errorGeneric(e.toString()))),
              data: (snapshots) {
                if (snapshots.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.balance_outlined,
                            size: 48, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        Text(l.bgSpEmpty,
                            style: TextStyle(
                                fontSize: 14, color: Colors.grey[500])),
                        const SizedBox(height: 6),
                        Text(l.bgSpEmptyHint,
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[400])),
                      ],
                    ),
                  );
                }
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // KPI Strip
                      _SpKpiStrip(snapshots: snapshots),
                      const SizedBox(height: 16),
                      // Composition Charts
                      SpCompositionRow(snapshots: snapshots),
                      const SizedBox(height: 20),
                      // Balance Sheet Table
                      _BalanceSheetTable(snapshots: snapshots),
                      const SizedBox(height: 24),
                      // Financial Indicators
                      _IndicatorsPanel(snapshots: snapshots),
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
//  Balance Sheet Table
// ══════════════════════════════════════════

class _BalanceSheetTable extends StatelessWidget {
  const _BalanceSheetTable({required this.snapshots});
  final List<BalanceSheetSnapshot> snapshots;

  static final _eur = NumberFormat.currency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);
  // Quarter labels: Q1, Q2, ... based on index position

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;

    final allRows = <FrozenRow>[
      // Header
      FrozenRow(
        frozenCell: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(l.item,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
        ),
        cells: [
          for (int i = 0; i < snapshots.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Text('Q${i + 1}',
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w700),
                  textAlign: TextAlign.right),
            ),
        ],
        decoration: BoxDecoration(
          border: Border(
              bottom:
                  BorderSide(color: Colors.grey.withValues(alpha: 0.2))),
        ),
        height: 36,
      ),
      // ATTIVO
      _sectionRow(l.bgAssets),
      _subRow(l.bgFixedAssets),
      _dataRow(l.bgCapitalizedSoftware, (s) => s.immaterialiNette),
      _dataRow(l.bgTangibleAssets, (s) => s.materialiNette),
      _totalRow(l.bgTotalFixedAssets,
          (s) => s.totaleImmobilizzazioni, const Color(0xFF455A64)),
      _subRow(l.bgCurrentAssets),
      _dataRow(l.bgReceivablesD2C, (s) => s.creditiClientiD2C),
      _dataRow(l.bgReceivablesB2B, (s) => s.creditiClientiB2B),
      _dataRow(l.bgInventory, (s) => s.rimanenze),
      _dataRow(l.bgVatReceivables, (s) => s.creditiIva),
      _dataRow(l.bgAccruedIncome, (s) => s.rateiRiscontiAttivi),
      _dataRow(l.bgCashEquivalents, (s) => s.disponibilitaLiquide,
          bold: true, color: const Color(0xFF1565C0)),
      _totalRow(l.bgTotalCurrentAssets, (s) => s.totaleCircolante,
          const Color(0xFF455A64)),
      _totalRow(l.bgTotalAssets, (s) => s.totaleAttivo,
          const Color(0xFF1B5E20),
          bold: true),
      // PASSIVO
      _sectionRow(l.bgLiabilities),
      _subRow(l.bgEquity),
      _dataRow(l.bgShareCapital, (s) => s.capitaleSociale),
      _dataRow(l.bgSharePremium, (s) => s.riservaSovrapprezzo),
      _dataRow(l.bgRetainedEarnings, (s) => s.utilePerditaPrecedenti),
      _dataRow(l.bgPnlForYear, (s) => s.utilePerditaEsercizio,
          color: const Color(0xFF1565C0)),
      _totalRow(l.bgTotalEquity, (s) => s.totalePatrimonioNetto,
          const Color(0xFF455A64)),
      _subRow(l.bgProvisions),
      _dataRow(l.bgRiskProvision, (s) => s.fondoRischi),
      _dataRow(l.bgEmployeeSeverance, (s) => s.fondoTfr),
      _totalRow(
          l.bgTotalProvisions, (s) => s.totaleFondi, const Color(0xFF455A64)),
      _subRow(l.bgDebts),
      _dataRow(l.bgAccountsPayable, (s) => s.debitiFornitori),
      _dataRow(l.bgTaxLiabilities, (s) => s.debitiErario),
      _dataRow(l.bgConvertibleSafe, (s) => s.debitoConvertibile),
      _dataRow(l.bgOtherDebts, (s) => s.altriDebiti),
      _totalRow(
          l.bgTotalDebts, (s) => s.totaleDebiti, const Color(0xFFC62828)),
      _dataRow(l.bgDeferredIncome, (s) => s.rateiRiscontiPassivi),
      _totalRow(l.bgTotalLiabilities, (s) => s.totalePassivo,
          const Color(0xFF1B5E20),
          bold: true),
      _balanceRow(l),
    ];

    return Container(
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
        rows: allRows,
        frozenColumnWidth: 220,
        dataColumnWidth: 100,
      ),
    );
  }

  FrozenRow _sectionRow(String label) {
    return FrozenRow(
      frozenCell: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(label,
            style:
                const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
      ),
      cells: [for (final _ in snapshots) const SizedBox.shrink()],
      decoration:
          BoxDecoration(color: Colors.grey.withValues(alpha: 0.08)),
    );
  }

  FrozenRow _subRow(String label) {
    return FrozenRow(
      frozenCell: Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 4, 6),
        child: Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 11,
                fontStyle: FontStyle.italic)),
      ),
      cells: [for (final _ in snapshots) const SizedBox.shrink()],
      decoration:
          BoxDecoration(color: Colors.grey.withValues(alpha: 0.03)),
    );
  }

  FrozenRow _dataRow(
      String label, double Function(BalanceSheetSnapshot) getter,
      {bool bold = false, Color? color}) {
    return FrozenRow(
      frozenCell: Padding(
        padding: const EdgeInsets.fromLTRB(28, 6, 4, 6),
        child: Text(label,
            style: TextStyle(
                fontSize: 11,
                fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
                color: color),
            overflow: TextOverflow.ellipsis),
      ),
      cells: [
        for (final s in snapshots)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Text(_eur.format(getter(s)),
                textAlign: TextAlign.right,
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
                    color: color)),
          ),
      ],
    );
  }

  FrozenRow _totalRow(
      String label, double Function(BalanceSheetSnapshot) getter, Color color,
      {bool bold = false}) {
    return FrozenRow(
      frozenCell: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
        child: Text(label,
            style: TextStyle(
                fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
                fontSize: 12,
                color: color)),
      ),
      cells: [
        for (final s in snapshots)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Text(_eur.format(getter(s)),
                textAlign: TextAlign.right,
                style: TextStyle(
                    fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
                    fontSize: 12,
                    color: color)),
          ),
      ],
      decoration: BoxDecoration(color: color.withValues(alpha: 0.04)),
    );
  }

  FrozenRow _balanceRow(AppLocalizations l) {
    return FrozenRow(
      frozenCell: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
        child: Text(l.bgBalanceCheck,
            style: const TextStyle(fontSize: 10, fontStyle: FontStyle.italic)),
      ),
      cells: [
        for (final s in snapshots)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: s.isBalanced
                    ? const Color(0xFF2D6A4F).withValues(alpha: 0.1)
                    : const Color(0xFFC62828).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                s.isBalanced
                    ? l.bgOk
                    : _eur.format(s.totaleAttivo - s.totalePassivo),
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: s.isBalanced
                      ? const Color(0xFF2D6A4F)
                      : const Color(0xFFC62828),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ══════════════════════════════════════════
//  Financial Indicators Panel
// ══════════════════════════════════════════

class _IndicatorsPanel extends StatelessWidget {
  const _IndicatorsPanel({required this.snapshots});
  final List<BalanceSheetSnapshot> snapshots;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00897B), Color(0xFF4DB6AC)],
                  ),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Icon(Icons.analytics_rounded,
                    size: 13, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Text(l.bgFinancialIndicators,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(builder: (context, constraints) {
            final cols = constraints.maxWidth > 800 ? 4 : 2;
            return GridView.count(
              crossAxisCount: cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.0,
              children: [
                _IndicatorCard(
                  title: l.currentRatio,
                  subtitle: l.currentRatioDesc,
                  snapshots: snapshots,
                  getValue: (s) => s.currentRatio,
                  format: (v) => v.toStringAsFixed(2),
                  isGood: (v) => v >= 1.0,
                  target: '> 1.0',
                ),
                _IndicatorCard(
                  title: l.quickRatio,
                  subtitle: l.quickRatioDesc,
                  snapshots: snapshots,
                  getValue: (s) => s.quickRatio,
                  format: (v) => v.toStringAsFixed(2),
                  isGood: (v) => v >= 0.8,
                  target: '> 0.8',
                ),
                _IndicatorCard(
                  title: l.debtEquity,
                  subtitle: l.debtEquityDesc,
                  snapshots: snapshots,
                  getValue: (s) => s.debtToEquity,
                  format: (v) => v.toStringAsFixed(2),
                  isGood: (v) => v <= 2.0,
                  target: '< 2.0',
                ),
                _IndicatorCard(
                  title: l.workingCapital,
                  subtitle: l.workingCapitalDesc,
                  snapshots: snapshots,
                  getValue: (s) => s.capitaleCircolanteNetto,
                  format: (v) => NumberFormat.compactCurrency(
                          locale: 'it_IT', symbol: '\u20AC')
                      .format(v),
                  isGood: (v) => v > 0,
                  target: '> 0',
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _IndicatorCard extends StatelessWidget {
  const _IndicatorCard({
    required this.title,
    required this.subtitle,
    required this.snapshots,
    required this.getValue,
    required this.format,
    required this.isGood,
    required this.target,
  });

  final String title;
  final String subtitle;
  final List<BalanceSheetSnapshot> snapshots;
  final double Function(BalanceSheetSnapshot) getValue;
  final String Function(double) format;
  final bool Function(double) isGood;
  final String target;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final latest = snapshots.isNotEmpty ? getValue(snapshots.last) : 0.0;
    final good = isGood(latest);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w700)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: good
                      ? const Color(0xFF2D6A4F).withValues(alpha: 0.1)
                      : const Color(0xFFC62828).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(target,
                    style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: good
                            ? const Color(0xFF2D6A4F)
                            : const Color(0xFFC62828))),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(subtitle,
              style: TextStyle(fontSize: 9, color: Colors.grey[500])),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(format(latest),
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: good
                          ? const Color(0xFF2D6A4F)
                          : const Color(0xFFC62828))),
              const Spacer(),
              // Mini trend
              if (snapshots.length >= 2)
                SparklineWidget(
                  values: [
                    for (final s in snapshots) getValue(s),
                  ],
                  color: good
                      ? const Color(0xFF2D6A4F)
                      : const Color(0xFFC62828),
                  width: 80,
                  height: 24,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//  SP KPI Strip
// ══════════════════════════════════════════

class _SpKpiStrip extends StatelessWidget {
  const _SpKpiStrip({required this.snapshots});
  final List<BalanceSheetSnapshot> snapshots;

  static final _eur = NumberFormat.currency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    if (snapshots.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final latest = snapshots.last;
    final prev = snapshots.length > 1 ? snapshots[snapshots.length - 2] : null;

    final nfp = latest.totaleDebiti - latest.disponibilitaLiquide;
    final wc = latest.capitaleCircolanteNetto;

    return Row(
      children: [
        Expanded(child: _SpMiniKpi(
          icon: Icons.account_balance_rounded,
          label: l.bgEquityLabel,
          value: _eur.format(latest.totalePatrimonioNetto),
          color: const Color(0xFF2D6A4F),
          delta: prev != null && prev.totalePatrimonioNetto != 0
              ? ((latest.totalePatrimonioNetto - prev.totalePatrimonioNetto) /
                      prev.totalePatrimonioNetto.abs() * 100)
              : null,
          theme: theme,
        )),
        const SizedBox(width: 10),
        Expanded(child: _SpMiniKpi(
          icon: Icons.swap_horiz_rounded,
          label: l.bgNFP,
          value: _eur.format(nfp),
          color: nfp <= 0 ? const Color(0xFF2D6A4F) : const Color(0xFFC62828),
          theme: theme,
        )),
        const SizedBox(width: 10),
        Expanded(child: _SpMiniKpi(
          icon: Icons.sync_alt_rounded,
          label: l.bgWorkingCapitalKpi,
          value: _eur.format(wc),
          color: wc >= 0 ? const Color(0xFF2D6A4F) : const Color(0xFFC62828),
          theme: theme,
        )),
        const SizedBox(width: 10),
        Expanded(child: _SpMiniKpi(
          icon: Icons.speed_rounded,
          label: l.bgCurrentRatioKpi,
          value: latest.currentRatio.toStringAsFixed(2),
          color: latest.currentRatio >= 1.0
              ? const Color(0xFF2D6A4F)
              : const Color(0xFFC62828),
          target: '> 1.0',
          theme: theme,
        )),
        const SizedBox(width: 10),
        Expanded(child: _SpMiniKpi(
          icon: Icons.balance_rounded,
          label: l.bgDebtEquityKpi,
          value: latest.debtToEquity.toStringAsFixed(2),
          color: latest.debtToEquity <= 2.0
              ? const Color(0xFF2D6A4F)
              : const Color(0xFFC62828),
          target: '< 2.0',
          theme: theme,
        )),
      ],
    );
  }
}

class _SpMiniKpi extends StatelessWidget {
  const _SpMiniKpi({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.theme,
    this.delta,
    this.target,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final ThemeData theme;
  final double? delta;
  final String? target;

  @override
  Widget build(BuildContext context) {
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
              if (target != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(target!,
                      style: TextStyle(
                          fontSize: 7,
                          fontWeight: FontWeight.w600,
                          color: color)),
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
                  '${delta!.abs().toStringAsFixed(1)}%',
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
