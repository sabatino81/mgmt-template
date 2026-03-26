// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:html' as html;

import 'package:excel/excel.dart' as xl;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/features/budget/data/scenario_translations.dart';
import 'package:mgmt_template/features/budget/engine/scenario_engine.dart';
import 'package:mgmt_template/features/budget/models/budget_scenario.dart';
import 'package:mgmt_template/features/budget/providers/budget_providers.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';

/// FAB animato — solo nella pagina Conto Economico.
/// Pulse glow + icona che ruota al hover.
class BudgetWhatIfFab extends StatefulWidget {
  const BudgetWhatIfFab({super.key});

  @override
  State<BudgetWhatIfFab> createState() => _BudgetWhatIfFabState();
}

class _BudgetWhatIfFabState extends State<BudgetWhatIfFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _pulse;
  bool _hovered = false;

  static const _accent = Color(0xFF7C3AED); // viola vivace

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _openDialog() {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => const _WhatIfDialogContent(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final glowOpacity = 0.18 + _pulse.value * 0.22;
        final scale = _hovered ? 1.08 : 1.0;

        return MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutBack,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: _accent.withValues(alpha: glowOpacity),
                    blurRadius: 20 + _pulse.value * 12,
                    spreadRadius: 2 + _pulse.value * 4,
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _openDialog,
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _accent,
                          _accent.withValues(alpha: 0.85),
                          const Color(0xFF4F46E5),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedRotation(
                          turns: _hovered ? 0.15 : 0.0,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutBack,
                          child: const Icon(Icons.tune_rounded,
                              size: 18, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        const Text('What-If',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            )),
                        const SizedBox(width: 6),
                        AnimatedOpacity(
                          opacity: _pulse.value * 0.7 + 0.3,
                          duration: const Duration(milliseconds: 200),
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF34D399),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════
//  Dialog content (stateful, stato locale)
// ══════════════════════════════════════════

class _WhatIfDialogContent extends ConsumerStatefulWidget {
  const _WhatIfDialogContent();

  @override
  ConsumerState<_WhatIfDialogContent> createState() =>
      _WhatIfDialogContentState();
}

class _WhatIfDialogContentState extends ConsumerState<_WhatIfDialogContent> {
  /// Stato locale dei toggle (non modifica il DB)
  final Map<String, bool> _localToggle = {};
  bool _initialized = false;
  double? _localInitialCash;
  final _cashController = TextEditingController();

  @override
  void dispose() {
    _cashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final companyId = ref.watch(companyBudgetIdProvider);
    final scenariosAsync = ref.watch(budgetScenariosProvider(companyId));
    final itemsAsync = ref.watch(scenarioItemsProvider(companyId));

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 1100,
          maxHeight: MediaQuery.of(context).size.height - 12,
        ),
        child: scenariosAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(AppLocalizations.of(context)!.errorGeneric(e.toString()))),
          data: (scenarios) {
            // Init locale dalla selezione ufficiale
            if (!_initialized) {
              for (final s in scenarios) {
                _localToggle[s.id!] = s.isBase || s.isActive;
              }
              _initialized = true;
            }

            final items = itemsAsync.whenOrNull(data: (i) => i) ?? {};

            // Stato locale dei toggle
            final localScenarios = scenarios.map((s) {
              if (s.isBase) return s;
              return s.copyWith(isActive: _localToggle[s.id] ?? false);
            }).toList();

            final configAsync =
                ref.watch(budgetConfigProvider(companyId));
            final dbCash = configAsync.whenOrNull(
                    data: (c) => c?.initialCash) ??
                350000.0;

            // Init controller una sola volta
            if (_localInitialCash == null) {
              _localInitialCash = dbCash;
              _cashController.text =
                  NumberFormat('#,##0', 'it_IT').format(dbCash.round());
            }
            final initialCash = _localInitialCash!;

            // Budget PnL ufficiale (source of truth)
            final pnls = ref.watch(monthlyPnLProvider(companyId));

            // Delta per tipo dai soli scenari D1-D5 attivi
            final activeDiffs = localScenarios
                .where((s) => !s.isBase && s.isActive)
                .toList();
            final diffRevenue = List.filled(18, 0.0);
            final diffCogs = List.filled(18, 0.0);
            final diffFixedCosts = List.filled(18, 0.0);
            for (final s in activeDiffs) {
              for (final item in items[s.id] ?? <ScenarioItem>[]) {
                for (var i = 0; i < 18; i++) {
                  final amt = item.amountForMonth(i + 1);
                  if (amt == 0) continue;
                  switch (item.type) {
                    case ScenarioItemType.revenue:
                      diffRevenue[i] += amt;
                    case ScenarioItemType.cogs:
                      diffCogs[i] += amt;
                    case ScenarioItemType.fixedCost:
                      diffFixedCosts[i] += amt;
                    default:
                      diffFixedCosts[i] += amt;
                  }
                }
              }
            }

            // Proiezione = budget base + differenziali per tipo
            final projectionRows = <ProjectionRow>[];
            for (var i = 0; i < 18; i++) {
              final m = i + 1;
              final pnl = i < pnls.length ? pnls[i] : null;
              final revenue =
                  (pnl?.revenueBudget ?? 0) + diffRevenue[i];
              final cogs =
                  (pnl?.cogsBudget ?? 0) + diffCogs[i];
              final grossProfit = revenue - cogs;
              final baseFix = pnl?.opexBudget ?? 0;
              final fixedCosts = baseFix + diffFixedCosts[i];
              projectionRows.add(ProjectionRow(
                month: m,
                revenue: revenue,
                cogs: cogs,
                grossProfit: grossProfit,
                fixedCosts: fixedCosts,
                ebitda: grossProfit - fixedCosts,
              ));
            }
            final projection = MonthlyProjection(rows: projectionRows);

            // ── Base cash trajectory (no scenario deltas) ──
            final baseCashValues = <double>[];
            var bc = initialCash;
            for (var i = 0; i < 18; i++) {
              final pnl = i < pnls.length ? pnls[i] : null;
              final baseEbitda = (pnl?.revenueBudget ?? 0) -
                  (pnl?.cogsBudget ?? 0) -
                  (pnl?.opexBudget ?? 0);
              bc += baseEbitda;
              baseCashValues.add(bc);
            }

            // ── Per-scenario cumulative cash deltas ──
            const stackColors = [
              Color(0xFF1565C0), // D1 blue
              Color(0xFF7B1FA2), // D2 purple
              Color(0xFFE65100), // D3 orange
              Color(0xFFC2185B), // D4 pink
              Color(0xFF00695C), // D5 teal
            ];
            final scenarioStacks = <_CashStack>[];
            for (var si = 0; si < activeDiffs.length; si++) {
              final s = activeDiffs[si];
              final monthly = List.filled(18, 0.0);
              for (final item in items[s.id] ?? <ScenarioItem>[]) {
                for (var i = 0; i < 18; i++) {
                  final amt = item.amountForMonth(i + 1);
                  if (amt == 0) continue;
                  switch (item.type) {
                    case ScenarioItemType.revenue:
                      monthly[i] += amt;
                    case ScenarioItemType.cogs:
                      monthly[i] -= amt;
                    case ScenarioItemType.fixedCost:
                      monthly[i] -= amt;
                    default:
                      monthly[i] -= amt;
                  }
                }
              }
              final cumDelta = <double>[];
              var cumSum = 0.0;
              for (var i = 0; i < 18; i++) {
                cumSum += monthly[i];
                cumDelta.add(cumSum);
              }
              scenarioStacks.add(_CashStack(
                name: s.name,
                color: stackColors[si % stackColors.length],
                cumulativeDeltas: cumDelta,
              ));
            }

            // Check if any month goes negative (for red warnings)
            final anyNegCash = (() {
              for (var i = 0; i < baseCashValues.length; i++) {
                var total = baseCashValues[i];
                for (final s in scenarioStacks) {
                  if (i < s.cumulativeDeltas.length) {
                    total += s.cumulativeDeltas[i];
                  }
                }
                if (total < 0) return true;
              }
              return false;
            })();

            // Contributi per chip
            final contributions = ScenarioEngine.computeContributions(
              scenarios: localScenarios,
              itemsByScenario: items,
            );

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 16, 16, 12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.06),
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.tune_rounded,
                          color: theme.colorScheme.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.whatIfTitle,
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: theme.colorScheme.primary)),
                            Text(l.whatIfSubtitle,
                                style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[500])),
                          ],
                        ),
                      ),
                      _ExportExcelButton(
                        localScenarios: localScenarios,
                        items: items,
                        projection: projection,
                        baseCashValues: baseCashValues,
                        scenarioStacks: scenarioStacks,
                        initialCash: initialCash,
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),

                // Body
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Capitalizzazione iniziale
                        Row(
                          children: [
                            if (anyNegCash)
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: Icon(Icons.warning_amber_rounded,
                                    size: 16,
                                    color: const Color(0xFFC62828)),
                              ),
                            Text(l.whatIfInitialCapital,
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: anyNegCash
                                        ? const Color(0xFFC62828)
                                        : theme.colorScheme.onSurface
                                            .withValues(alpha: 0.7))),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 160,
                              height: 36,
                              child: TextField(
                                controller: _cashController,
                                keyboardType: TextInputType.number,
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: anyNegCash
                                        ? const Color(0xFFC62828)
                                        : null),
                                decoration: InputDecoration(
                                  prefixText: '\u20AC ',
                                  prefixStyle: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: anyNegCash
                                          ? const Color(0xFFC62828)
                                              .withValues(alpha: 0.7)
                                          : theme.colorScheme.onSurface
                                              .withValues(alpha: 0.5)),
                                  contentPadding:
                                      const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 8),
                                  enabledBorder: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(8),
                                      borderSide: BorderSide(
                                          color: anyNegCash
                                              ? const Color(0xFFC62828)
                                              : theme
                                                  .colorScheme.outline)),
                                  focusedBorder: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(8),
                                      borderSide: BorderSide(
                                          color: anyNegCash
                                              ? const Color(0xFFC62828)
                                              : theme
                                                  .colorScheme.primary,
                                          width: 2)),
                                  border: OutlineInputBorder(
                                      borderRadius:
                                          BorderRadius.circular(8)),
                                  isDense: true,
                                ),
                                onChanged: (val) {
                                  final cleaned =
                                      val.replaceAll(RegExp(r'[^\d]'), '');
                                  final parsed =
                                      double.tryParse(cleaned);
                                  if (parsed != null) {
                                    setState(() {
                                      _localInitialCash = parsed;
                                    });
                                  }
                                },
                              ),
                            ),
                            if (anyNegCash)
                              Padding(
                                padding: const EdgeInsets.only(left: 10),
                                child: Text(
                                  l.whatIfOverflow,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFC62828),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // KPI finanziari (derivati dalla proiezione corrente)
                        _FinancialKpiBar(
                          projection: projection,
                          initialCash: initialCash,
                        ),
                        const SizedBox(height: 20),

                        // Toggle scenari — solo Base + D1 per ora
                        Text(l.whatIfGrowthScenarios,
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        Builder(builder: (_) {
                          final visible = [...scenarios]
                              ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
                          final filtered = visible
                              .where((s) => s.isBase || s.sortOrder <= 3)
                              .toList();
                          return IntrinsicHeight(
                            child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < filtered.length; i++) ...[
                                if (i > 0) const SizedBox(width: 12),
                                Expanded(
                                  child: _ScenarioCard(
                                    scenario: filtered[i],
                                    isActive:
                                        _localToggle[filtered[i].id] ?? false,
                                    contribution: contributions
                                        .cast<ScenarioContribution?>()
                                        .firstWhere(
                                            (c) =>
                                                c?.scenarioId == filtered[i].id,
                                            orElse: () => null),
                                    items: items[filtered[i].id],
                                    onToggle: filtered[i].isBase
                                        ? null
                                        : () => setState(() {
                                              _localToggle[filtered[i].id!] =
                                                  !(_localToggle[
                                                          filtered[i].id] ??
                                                      false);
                                            }),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          );
                        }),
                        const SizedBox(height: 24),

                        // CE Previsionale 18 mesi
                        Text(l.whatIfCeProjection,
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        _MonthlyCeTable(projection: projection),
                        const SizedBox(height: 24),

                        // Posizione di Cassa 18 mesi
                        Text(l.whatIfCashPosition,
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        _MonthlyCashChart(
                          baseCashValues: baseCashValues,
                          scenarioStacks: scenarioStacks,
                        ),
                        const SizedBox(height: 24),

                        // P&L Trend mensile (3 linee)
                        Text(l.whatIfPnlTrend,
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        _PnlTrendChart(projection: projection),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//  Financial KPI bar — reads from budget providers (single source of truth)
// ══════════════════════════════════════════

class _FinancialKpiBar extends StatelessWidget {
  const _FinancialKpiBar({
    required this.projection,
    required this.initialCash,
  });
  final MonthlyProjection projection;
  final double initialCash;

  static final _eur = NumberFormat.currency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final onSurface = theme.colorScheme.onSurface;

    final rows = projection.rows;

    // Burn rate = media mesi in perdita (EBITDA < 0)
    final burningMonths = rows.where((r) => r.ebitda < 0).toList();
    final burnRate = burningMonths.isEmpty
        ? 0.0
        : burningMonths.fold(0.0, (s, r) => s + r.ebitda.abs()) /
            burningMonths.length;

    // Runway = cassa corrente / burn rate medio
    final cashPoints = ScenarioEngine.computeRunway(
      initialCash: initialCash,
      projection: projection,
    );
    final currentCash =
        cashPoints.isNotEmpty ? cashPoints.last.cashBalance : initialCash;
    // Compute runway from last positive cash point
    final runway = burnRate > 0
        ? (currentCash > 0 ? currentCash / burnRate : 0.0)
        : double.infinity;

    // Break-even month (first month where EBITDA >= 0)
    int? beMonth;
    for (final r in rows) {
      if (r.ebitda >= 0) {
        beMonth = r.month;
        break;
      }
    }

    final mrrM18 = rows.isNotEmpty ? rows.last.revenue : 0.0;
    final grossMarginPct = rows.isNotEmpty && rows.last.revenue > 0
        ? rows.last.grossProfit / rows.last.revenue * 100
        : 0.0;

    final kpis = <_Kpi>[
      _Kpi('Burn Rate', '${_eur.format(burnRate)}/m',
          accent: burnRate > 20000
              ? const Color(0xFFE53935)
              : burnRate > 15000
                  ? const Color(0xFFFB8C00)
                  : null),
      if (beMonth != null) _Kpi('Break-Even', 'M$beMonth'),
      _Kpi('Runway', runway.isFinite ? l.whatIfRunwayValue(runway.round()) : '\u221E',
          accent: runway < 12
              ? const Color(0xFFE53935)
              : runway < 18
                  ? const Color(0xFFFB8C00)
                  : null),
      _Kpi('MRR M18', _eur.format(mrrM18)),
      _Kpi('EBITDA M18',
          _eur.format(rows.isNotEmpty ? rows.last.ebitda : 0),
          accent: (rows.isNotEmpty ? rows.last.ebitda : 0) < 0
              ? const Color(0xFFE53935)
              : const Color(0xFF2D6A4F)),
      _Kpi('Run-Rate',
          _eur.format((rows.isNotEmpty ? rows.last.ebitda : 0) * 12),
          accent: (rows.isNotEmpty ? rows.last.ebitda : 0) < 0
              ? const Color(0xFFE53935)
              : const Color(0xFF2D6A4F)),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            for (var i = 0; i < kpis.length; i++) ...[
              if (i > 0)
                VerticalDivider(
                    width: 1,
                    thickness: 1,
                    indent: 6,
                    endIndent: 6,
                    color: onSurface.withValues(alpha: 0.06)),
              Expanded(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(kpis[i].label,
                          style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.2,
                              color: onSurface.withValues(alpha: 0.45))),
                      const SizedBox(height: 4),
                      Text(kpis[i].value,
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: kpis[i].accent ??
                                  onSurface.withValues(alpha: 0.85))),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Kpi {
  const _Kpi(this.label, this.value, {this.accent});
  final String label;
  final String value;
  final Color? accent;
}


// ══════════════════════════════════════════
//  Scenario card — name + description, side by side
// ══════════════════════════════════════════

class _ScenarioCard extends StatelessWidget {
  const _ScenarioCard({
    required this.scenario,
    required this.isActive,
    this.contribution,
    this.items,
    this.onToggle,
  });

  final BudgetScenario scenario;
  final bool isActive;
  final ScenarioContribution? contribution;
  final List<ScenarioItem>? items;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final s = scenario;
    final active = isActive;

    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: active
              ? theme.colorScheme.primary.withValues(alpha: 0.06)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active
                ? theme.colorScheme.primary.withValues(alpha: 0.4)
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
            width: active ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: toggle + name + cost badge
            Row(
              children: [
                if (s.isBase)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('BASE',
                        style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                  )
                else
                  Icon(
                    active
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 20,
                    color: active
                        ? theme.colorScheme.primary
                        : Colors.grey[400],
                  ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(ScenarioTranslations.name(s.name, locale),
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700)),
                ),
              ],
            ),

            // Description
            if (s.description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                ScenarioTranslations.description(s.description, locale),
                style: TextStyle(
                    fontSize: 11,
                    height: 1.5,
                    color: theme.colorScheme.onSurface
                        .withValues(alpha: 0.65)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//  Monthly CE Table (18 months)
// ══════════════════════════════════════════

class _MonthlyCeTable extends StatelessWidget {
  const _MonthlyCeTable({required this.projection});
  final MonthlyProjection projection;

  static String _fmt(double v) {
    final abs = v.abs();
    final sign = v < 0 ? '-' : '';
    if (abs >= 1000000) {
      final m = abs / 1000000;
      return '$sign${m.toStringAsFixed(m >= 10 ? 0 : 1)}M';
    } else if (abs >= 1000) {
      final k = abs / 1000;
      return '$sign${k.toStringAsFixed(k >= 100 ? 0 : (k >= 10 ? 0 : 1))}K';
    }
    return '$sign${abs.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final rows = projection.rows;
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
            0: const FlexColumnWidth(1.1),
            for (var i = 1; i <= rows.length; i++)
              i: const FlexColumnWidth(1),
          },
          defaultColumnWidth: const FlexColumnWidth(1),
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
                _headerCell(l.item),
                for (var i = 0; i < rows.length; i++)
                  _headerCell('M${i + 1}'),
              ],
            ),
            _tableRow(l.whatIfRevenue, rows.map((r) => r.revenue),
                color: const Color(0xFF2D6A4F)),
            _tableRow('COGS', rows.map((r) => r.cogs),
                color: const Color(0xFFC62828)),
            _tableRow(l.whatIfMargin, rows.map((r) => r.grossProfit),
                bold: true),
            _tableRow('OPEX', rows.map((r) => r.fixedCosts),
                color: const Color(0xFFC62828)),
            _tableRow('EBITDA', rows.map((r) => r.ebitda), bold: true),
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
              fontSize: 8,
              fontWeight: extraBold ? FontWeight.w800 : FontWeight.w700)),
    );
  }

  TableRow _tableRow(String label, Iterable<double> values,
      {Color? color, bool bold = false}) {
    final style = TextStyle(
      fontSize: 8,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
      color: color,
    );
    Widget cell(double v) {
      final c = bold
          ? (v >= 0 ? const Color(0xFF2D6A4F) : const Color(0xFFC62828))
          : color;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
        child: Text(_fmt(v),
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

// ══════════════════════════════════════════
//  Monthly Cash Chart (18 months, area chart)
// ══════════════════════════════════════════

// ── Data class for per-scenario cash stacking ──

class _CashStack {
  const _CashStack({
    required this.name,
    required this.color,
    required this.cumulativeDeltas,
  });
  final String name;
  final Color color;
  final List<double> cumulativeDeltas;
}

class _MonthlyCashChart extends StatelessWidget {
  const _MonthlyCashChart({
    required this.baseCashValues,
    required this.scenarioStacks,
  });
  final List<double> baseCashValues;
  final List<_CashStack> scenarioStacks;

  static const _green = Color(0xFF2D6A4F);
  static const _red = Color(0xFFC62828);
  static const _baseColor = Color(0xFF2D6A4F);

  static final _compact = NumberFormat.compactCurrency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final isDark = theme.brightness == Brightness.dark;
    if (baseCashValues.isEmpty) return const SizedBox.shrink();

    final hasStacks = scenarioStacks.isNotEmpty;

    // Total cash = base + all scenario deltas
    final totalCash = <double>[];
    for (var i = 0; i < baseCashValues.length; i++) {
      var total = baseCashValues[i];
      for (final s in scenarioStacks) {
        if (i < s.cumulativeDeltas.length) total += s.cumulativeDeltas[i];
      }
      totalCash.add(total);
    }

    final allValues = [...totalCash, ...baseCashValues];
    final minY = allValues.reduce((a, b) => a < b ? a : b);
    final maxY = allValues.reduce((a, b) => a > b ? a : b);
    final anyNeg = totalCash.any((v) => v < 0);

    final barGroups = <BarChartGroupData>[];
    for (var i = 0; i < baseCashValues.length; i++) {
      final base = baseCashValues[i];
      final total = totalCash[i];

      final isNeg = total < 0;

      if (!hasStacks) {
        // Simple bar — no scenarios
        barGroups.add(BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: total,
              width: 28,
              borderRadius: total >= 0
                  ? const BorderRadius.vertical(top: Radius.circular(5))
                  : const BorderRadius.vertical(bottom: Radius.circular(5)),
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: total >= 0
                    ? [_green.withValues(alpha: 0.5), _green]
                    : [_red, _red.withValues(alpha: 0.5)],
              ),
              borderSide: isNeg
                  ? const BorderSide(color: _red, width: 1.5)
                  : BorderSide.none,
            ),
          ],
        ));
      } else {
        // Stacked bar — base + scenario segments
        final stackItems = <BarChartRodStackItem>[];

        // Base segment
        if (base >= 0) {
          stackItems.add(BarChartRodStackItem(
              0, base, _baseColor.withValues(alpha: 0.65)));
        } else {
          stackItems.add(BarChartRodStackItem(
              base, 0, _red.withValues(alpha: 0.65)));
        }

        // Scenario segments stacked on base
        var cursor = base;
        for (final s in scenarioStacks) {
          final delta = i < s.cumulativeDeltas.length
              ? s.cumulativeDeltas[i]
              : 0.0;
          if (delta.abs() < 0.01) continue;
          final fromY = cursor;
          final toY = cursor + delta;
          stackItems.add(BarChartRodStackItem(
            fromY < toY ? fromY : toY,
            fromY < toY ? toY : fromY,
            s.color.withValues(alpha: 0.85),
          ));
          cursor = toY;
        }

        barGroups.add(BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: total,
              width: 28,
              borderRadius: total >= 0
                  ? const BorderRadius.vertical(top: Radius.circular(5))
                  : const BorderRadius.vertical(bottom: Radius.circular(5)),
              rodStackItems: stackItems,
              color: Colors.transparent,
              borderSide: isNeg
                  ? const BorderSide(color: _red, width: 1.5)
                  : BorderSide.none,
            ),
          ],
        ));
      }
    }

    return Container(
      height: 240,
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
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _legend(l.whatIfBaseLegend, _baseColor),
              for (final s in scenarioStacks)
                _legend(
                    () {
                      final translated = ScenarioTranslations.name(s.name, locale);
                      return translated.length > 22
                          ? '${translated.substring(0, 22)}...'
                          : translated;
                    }(),
                    s.color),
              if (anyNeg) _legend(l.whatIfNegative, _red),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: BarChart(
              BarChartData(
                barGroups: barGroups,
                alignment: BarChartAlignment.spaceAround,
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: 0,
                      color: Colors.grey.withValues(alpha: 0.5),
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                  ],
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 22,
                      getTitlesWidget: (value, _) {
                        final i = value.toInt();
                        if (i < 0 || i >= totalCash.length) {
                          return const SizedBox.shrink();
                        }
                        final isNeg = totalCash[i] < 0;
                        return Text('M${i + 1}',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight:
                                  isNeg ? FontWeight.w800 : FontWeight.w500,
                              color: isNeg ? _red : Colors.grey[500],
                            ));
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 52,
                      getTitlesWidget: (value, _) => Text(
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
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: isDark
                        ? Colors.white10
                        : Colors.grey.withValues(alpha: 0.15),
                    strokeWidth: 0.5,
                  ),
                ),
                borderData: FlBorderData(show: false),
                minY: minY < 0 ? minY * 1.15 : 0,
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
                    maxContentWidth: 240,
                    getTooltipItem: (group, groupIdx, rod, rodIdx) {
                      final idx = group.x;
                      final base = baseCashValues[idx];
                      final total = totalCash[idx];
                      final buf = StringBuffer(
                          'M${idx + 1}: ${_compact.format(total)}');
                      if (hasStacks) {
                        buf.write('\n${l.whatIfBaseLegend}: ${_compact.format(base)}');
                        for (final s in scenarioStacks) {
                          final d = idx < s.cumulativeDeltas.length
                              ? s.cumulativeDeltas[idx]
                              : 0.0;
                          if (d.abs() > 0.5) {
                            final sign = d >= 0 ? '+' : '';
                            final translated = ScenarioTranslations.name(s.name, locale);
                            final short = translated.length > 15
                                ? translated.substring(0, 15)
                                : translated;
                            buf.write(
                                '\n$short: $sign${_compact.format(d)}');
                          }
                        }
                      }
                      return BarTooltipItem(
                        buf.toString(),
                        TextStyle(
                          fontSize: 11,
                          color: total >= 0 ? _green : _red,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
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

// ══════════════════════════════════════════
//  P&L Trend mensile (3 linee: Ricavi, Costi, EBITDA)
// ══════════════════════════════════════════

class _PnlTrendChart extends StatelessWidget {
  const _PnlTrendChart({required this.projection});
  final MonthlyProjection projection;

  static final _compact = NumberFormat.compactCurrency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;
    final rows = projection.rows;
    if (rows.length < 2) return const SizedBox.shrink();

    final revenueSpots = <FlSpot>[];
    final costsSpots = <FlSpot>[];
    final ebitdaSpots = <FlSpot>[];

    for (var i = 0; i < rows.length; i++) {
      final r = rows[i];
      revenueSpots.add(FlSpot(i.toDouble(), r.revenue));
      costsSpots.add(FlSpot(i.toDouble(), r.cogs + r.fixedCosts));
      ebitdaSpots.add(FlSpot(i.toDouble(), r.ebitda));
    }

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _legend(l.whatIfRevenue, const Color(0xFF2D6A4F)),
              const SizedBox(width: 12),
              _legend(l.whatIfCosts, const Color(0xFFC62828)),
              const SizedBox(width: 12),
              _legend('EBITDA', const Color(0xFF1565C0)),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: LineChart(
              LineChartData(
                lineBarsData: [
                  _line(revenueSpots, const Color(0xFF2D6A4F)),
                  _line(costsSpots, const Color(0xFFC62828)),
                  _line(ebitdaSpots, const Color(0xFF1565C0), dashed: true),
                ],
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 3,
                      reservedSize: 22,
                      getTitlesWidget: (value, _) {
                        final i = value.toInt();
                        if (i < 0 || i >= rows.length) {
                          return const SizedBox.shrink();
                        }
                        return Text('M${i + 1}',
                            style: TextStyle(
                                fontSize: 9, color: Colors.grey[500]));
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 52,
                      getTitlesWidget: (value, _) => Text(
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
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: isDark
                        ? Colors.white10
                        : Colors.grey.withValues(alpha: 0.15),
                    strokeWidth: 0.5,
                  ),
                ),
                borderData: FlBorderData(show: false),
                maxY: 400000,
                clipData: const FlClipData.all(),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipColor: (_) => isDark
                        ? const Color(0xF01E1E2E)
                        : const Color(0xF0FFFFFF),
                    tooltipBorder: BorderSide(
                      color: isDark ? Colors.white24 : Colors.grey.shade300,
                    ),
                    tooltipPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    tooltipMargin: 14,
                    maxContentWidth: 220,
                    getTooltipItems: (spots) {
                      final labels = [l.whatIfRevenue, l.whatIfCosts, 'EBITDA'];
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

// ══════════════════════════════════════════
//  Excel Export Button + Logic
// ══════════════════════════════════════════

class _ExportExcelButton extends StatelessWidget {
  const _ExportExcelButton({
    required this.localScenarios,
    required this.items,
    required this.projection,
    required this.baseCashValues,
    required this.scenarioStacks,
    required this.initialCash,
  });

  final List<BudgetScenario> localScenarios;
  final Map<String, List<ScenarioItem>> items;
  final MonthlyProjection projection;
  final List<double> baseCashValues;
  final List<_CashStack> scenarioStacks;
  final double initialCash;

  static final _eur = NumberFormat.currency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  static xl.CellValue _dv(double? v) =>
      v != null && v.isFinite
          ? xl.DoubleCellValue(v.toDouble())
          : xl.DoubleCellValue(0.0);

  static xl.CellStyle _headerStyle() => xl.CellStyle(
        bold: true,
        fontSize: 11,
        fontColorHex: xl.ExcelColor.fromHexString('#FFFFFF'),
        backgroundColorHex: xl.ExcelColor.fromHexString('#1B4332'),
        horizontalAlign: xl.HorizontalAlign.Center,
      );

  static xl.CellStyle _sectionStyle() => xl.CellStyle(
        bold: true,
        fontSize: 10,
        fontColorHex: xl.ExcelColor.fromHexString('#FFFFFF'),
        backgroundColorHex: xl.ExcelColor.fromHexString('#455A64'),
      );

  static xl.CellStyle _totalStyle() => xl.CellStyle(
        bold: true,
        fontSize: 10,
        fontColorHex: xl.ExcelColor.fromHexString('#1B4332'),
        backgroundColorHex: xl.ExcelColor.fromHexString('#E8F5E9'),
      );

  void _export(AppLocalizations l) {
    try {
      final excel = xl.Excel.createExcel();

      print('[Excel] Writing Scenari...');
      _writeScenari(excel, l);
      print('[Excel] Writing CE...');
      _writeCePrevisionale(excel, l);
      print('[Excel] Writing Cassa...');
      _writePosizioneCassa(excel, l);
      print('[Excel] Writing TrendPL...');
      _writeTrendPL(excel, l);

      excel.delete('Sheet1');

      print('[Excel] Encoding...');
      // Verify all cells before encoding — fix any null DoubleCellValues
      for (final sheetName in excel.tables.keys) {
        final sheet = excel.tables[sheetName]!;
        for (final row in sheet.rows) {
          for (final cell in row) {
            if (cell == null) continue;
            final v = cell.value;
            if (v is xl.DoubleCellValue) {
              // Use dynamic to bypass null-safety optimisation
              final raw = (v as dynamic).value;
              if (raw == null) {
                print('[Excel] NULL DoubleCellValue at sheet=$sheetName '
                    'row=${cell.rowIndex} col=${cell.columnIndex}');
                cell.value = xl.DoubleCellValue(0.0);
              }
            } else if (v is xl.TextCellValue) {
              final raw = (v as dynamic).value;
              if (raw == null) {
                print('[Excel] NULL TextCellValue at sheet=$sheetName '
                    'row=${cell.rowIndex} col=${cell.columnIndex}');
                cell.value = xl.TextCellValue('');
              }
            }
          }
        }
      }

      final bytes = excel.encode();
      if (bytes == null) return;

      final blob = html.Blob(
        [bytes],
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute('download', 'WhatIf_Scenarios_Export.xlsx')
        ..click();
      html.Url.revokeObjectUrl(url);
    } catch (e, st) {
      // ignore:avoid_print
      print('[Excel Export Error] $e');
      print(st);
    }
  }

  // ── Sheet 1: Scenari ──

  void _writeScenari(xl.Excel excel, AppLocalizations l) {
    final s = excel['Scenari'];
    var row = 0;

    // Title
    s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = xl.TextCellValue(l.whatIfExcelScenariosTitle)
      ..cellStyle = xl.CellStyle(bold: true, fontSize: 14);
    row += 2;

    // Header
    final headers = [l.bmScenario, l.whatIfExcelStatus, l.whatIfExcelType, l.description];
    for (var c = 0; c < headers.length; c++) {
      s.cell(xl.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: row))
        ..value = xl.TextCellValue(headers[c])
        ..cellStyle = _headerStyle();
    }
    row++;

    // Scenario rows
    final sorted = [...localScenarios]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    for (final sc in sorted.where((x) => x.isBase || x.sortOrder <= 3)) {
      final active = sc.isBase || sc.isActive;
      s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
        .value = xl.TextCellValue(sc.name);
      s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
        .value = xl.TextCellValue(active ? l.whatIfExcelActive : l.whatIfExcelOff);
      s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row))
        .value = xl.TextCellValue(sc.isBase ? l.whatIfExcelBase : l.whatIfExcelDifferential);
      s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row))
        .value = xl.TextCellValue(sc.description);
      row++;

      // Items detail
      final scItems = items[sc.id] ?? [];
      if (scItems.isNotEmpty) {
        row++;
        final itemHeaders = [l.item, l.whatIfExcelType, ...List.generate(18, (i) => 'M${i + 1}')];
        for (var c = 0; c < itemHeaders.length; c++) {
          s.cell(xl.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: row))
            ..value = xl.TextCellValue(itemHeaders[c])
            ..cellStyle = _sectionStyle();
        }
        row++;
        for (final item in scItems) {
          s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
            .value = xl.TextCellValue(item.description);
          s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
            .value = xl.TextCellValue(item.type);
          for (var m = 1; m <= 18; m++) {
            s.cell(xl.CellIndex.indexByColumnRow(columnIndex: m + 1, rowIndex: row))
              .value = _dv(item.amountForMonth(m));
          }
          row++;
        }
        row++;
      }
    }
  }

  // ── Sheet 2: CE Previsionale ──

  void _writeCePrevisionale(xl.Excel excel, AppLocalizations l) {
    final s = excel['CE Previsionale'];
    var row = 0;

    s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = xl.TextCellValue(l.whatIfExcelCeTitle)
      ..cellStyle = xl.CellStyle(bold: true, fontSize: 14);
    row += 2;

    // Header
    s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = xl.TextCellValue(l.item)
      ..cellStyle = _headerStyle();
    for (var m = 1; m <= 18; m++) {
      s.cell(xl.CellIndex.indexByColumnRow(columnIndex: m, rowIndex: row))
        ..value = xl.TextCellValue('M$m')
        ..cellStyle = _headerStyle();
    }
    row++;

    final pRows = projection.rows;
    final labels = [l.whatIfRevenue, 'COGS', l.whatIfGrossMargin, l.whatIfFixedCosts, 'EBITDA'];
    final getters = <double Function(ProjectionRow)>[
      (r) => r.revenue,
      (r) => r.cogs,
      (r) => r.grossProfit,
      (r) => r.fixedCosts,
      (r) => r.ebitda,
    ];

    for (var li = 0; li < labels.length; li++) {
      final isTotal = li == 2 || li == 4;
      final cell0 = s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row));
      cell0.value = xl.TextCellValue(labels[li]);
      if (isTotal) cell0.cellStyle = _totalStyle();
      for (var m = 0; m < pRows.length; m++) {
        final cell = s.cell(xl.CellIndex.indexByColumnRow(columnIndex: m + 1, rowIndex: row));
        cell.value = _dv(getters[li](pRows[m]));
        if (isTotal) cell.cellStyle = _totalStyle();
      }
      row++;
    }
  }

  // ── Sheet 3: Posizione di Cassa ──

  void _writePosizioneCassa(xl.Excel excel, AppLocalizations l) {
    final s = excel['Posizione Cassa'];
    var row = 0;

    s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = xl.TextCellValue(l.whatIfCashPosition)
      ..cellStyle = xl.CellStyle(bold: true, fontSize: 14);
    row++;
    s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      .value = xl.TextCellValue(l.whatIfExcelInitialCash(_eur.format(initialCash)));
    row += 2;

    // Header
    s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = xl.TextCellValue(l.item)
      ..cellStyle = _headerStyle();
    for (var m = 1; m <= 18; m++) {
      s.cell(xl.CellIndex.indexByColumnRow(columnIndex: m, rowIndex: row))
        ..value = xl.TextCellValue('M$m')
        ..cellStyle = _headerStyle();
    }
    row++;

    // Cassa Base
    s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      .value = xl.TextCellValue(l.whatIfExcelBaseCash);
    for (var i = 0; i < baseCashValues.length && i < 18; i++) {
      s.cell(xl.CellIndex.indexByColumnRow(columnIndex: i + 1, rowIndex: row))
        .value = _dv(baseCashValues[i]);
    }
    row++;

    // Per-scenario delta
    for (final stack in scenarioStacks) {
      s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
        .value = xl.TextCellValue(l.whatIfExcelDelta(stack.name));
      for (var i = 0; i < stack.cumulativeDeltas.length && i < 18; i++) {
        s.cell(xl.CellIndex.indexByColumnRow(columnIndex: i + 1, rowIndex: row))
          .value = _dv(stack.cumulativeDeltas[i]);
      }
      row++;
    }

    // Cassa Totale
    row++;
    s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = xl.TextCellValue(l.whatIfExcelTotalCash)
      ..cellStyle = _totalStyle();
    for (var i = 0; i < 18; i++) {
      var total = i < baseCashValues.length ? baseCashValues[i] : 0.0;
      for (final stack in scenarioStacks) {
        if (i < stack.cumulativeDeltas.length) {
          total += stack.cumulativeDeltas[i];
        }
      }
      s.cell(xl.CellIndex.indexByColumnRow(columnIndex: i + 1, rowIndex: row))
        ..value = _dv(total)
        ..cellStyle = _totalStyle();
    }
  }

  // ── Sheet 4: Trend P&L ──

  void _writeTrendPL(xl.Excel excel, AppLocalizations l) {
    final s = excel['Trend P&L'];
    var row = 0;

    s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = xl.TextCellValue(l.whatIfPnlTrend)
      ..cellStyle = xl.CellStyle(bold: true, fontSize: 14);
    row += 2;

    // Header
    final headers = [l.whatIfExcelMonth, l.whatIfRevenue, l.whatIfExcelTotalCosts, 'EBITDA', l.whatIfExcelMarginPct];
    for (var c = 0; c < headers.length; c++) {
      s.cell(xl.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: row))
        ..value = xl.TextCellValue(headers[c])
        ..cellStyle = _headerStyle();
    }
    row++;

    for (final r in projection.rows) {
      s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
        .value = xl.TextCellValue('M${r.month}');
      s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
        .value = _dv(r.revenue);
      s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row))
        .value = _dv(r.cogs + r.fixedCosts);
      s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row))
        .value = _dv(r.ebitda);
      s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: row))
        .value = _dv(
            r.revenue > 0 ? r.grossProfit / r.revenue * 100 : 0);
      row++;
    }

    // Totals
    row++;
    final totRev = projection.rows.fold(0.0, (s, r) => s + r.revenue);
    final totCosts = projection.rows.fold(0.0, (s, r) => s + r.cogs + r.fixedCosts);
    final totEbitda = projection.rows.fold(0.0, (s, r) => s + r.ebitda);
    s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = xl.TextCellValue(l.whatIfExcelTotal)
      ..cellStyle = _totalStyle();
    s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
      ..value = _dv(totRev)
      ..cellStyle = _totalStyle();
    s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row))
      ..value = _dv(totCosts)
      ..cellStyle = _totalStyle();
    s.cell(xl.CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row))
      ..value = _dv(totEbitda)
      ..cellStyle = _totalStyle();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Tooltip(
      message: l.whatIfExportTooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _export(l),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF2D6A4F).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: const Color(0xFF2D6A4F).withValues(alpha: 0.3)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.download_rounded,
                    size: 16, color: Color(0xFF2D6A4F)),
                SizedBox(width: 6),
                Text('Excel',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2D6A4F))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
