import 'package:flutter/material.dart';
import 'package:mgmt_template/core/widgets/form/form_section_header.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';

/// Business Model & Business Lines overview page.
/// Shows the Model B (modular) structure, revenue streams,
/// cost breakdown, unit economics, and pricing.
class BusinessModelPage extends StatelessWidget {
  const BusinessModelPage({super.key});


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),

            // ── Section 1: Il Modello ──
            _ModelOverviewSection(theme: theme, isDark: isDark),
            const SizedBox(height: 24),

            // ── Section 2: Revenue Streams ──
            _RevenueStreamsSection(theme: theme, isDark: isDark),
            const SizedBox(height: 24),

            // ── Section 3: Struttura Costi ──
            _CostStructureSection(theme: theme, isDark: isDark),
            const SizedBox(height: 24),

            // ── Section 4: Unit Economics per segmento ──
            _UnitEconomicsSection(theme: theme, isDark: isDark),
            const SizedBox(height: 24),

            // ── Section 5: P&L Stato Stazionario ──
            _SteadyStatePnlSection(theme: theme, isDark: isDark),
            const SizedBox(height: 24),

            // ── Section 6: Marketing Mix ──
            _MarketingMixSection(theme: theme, isDark: isDark),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  SECTION 1 — IL MODELLO
// ═══════════════════════════════════════════════════════════

class _ModelOverviewSection extends StatelessWidget {
  const _ModelOverviewSection({required this.theme, required this.isDark});
  final ThemeData theme;
  final bool isDark;

  // ── Pricing engine (domain-specific, customize for your product) ──

  static const _lottiDefault = 4;

  static const _costiEsclusivo = <(double costoPerLotto, bool fisso, double incr)>[
    (3, false, 0),
    (4, false, 0),
    (15, true, 0.20),
    (20, true, 0.30),
  ];

  static const _costiCondiviso = <double>[9, 4, 7, 9];

  static List<(String label, double costoPerLotto, bool fisso, double incr)> _vociEsclusivo(AppLocalizations l) => [
    (l.bmLandAdoption, 3, false, 0),
    (l.bmSeedlings, 4, false, 0),
    (l.bmCustomCultivation, 15, true, 0.20),
    (l.bmPreservesPrep, 20, true, 0.30),
  ];

  static List<(String label, double costo)> _vociCondiviso(AppLocalizations l) => [
    (l.bmLandAdoption, 9),
    (l.bmSeedlings, 4),
    (l.bmSharedCultivation, 7),
    (l.bmPreservesPrep, 9),
  ];

  static double _calcVoce(double costoPerLotto, bool fissoSottoDefault, double incr, int lotti) {
    if (fissoSottoDefault && lotti < _lottiDefault) {
      return costoPerLotto * _lottiDefault;
    }
    if (incr > 0 && lotti > _lottiDefault) {
      final base = costoPerLotto * _lottiDefault;
      final extra = lotti - _lottiDefault;
      return base * (1 + incr * extra);
    }
    return costoPerLotto * lotti;
  }

  static double _totaleMeseEsclusivo(int lotti) {
    double t = 0;
    for (final v in _costiEsclusivo) {
      t += _calcVoce(v.$1, v.$2, v.$3, lotti);
    }
    return t;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    const accentE = Color(0xFF2E7D32);
    const accentC = Color(0xFF2E7D32);
    const lottiOptions = [1, 4, 10];
    final condivisoTotale = _costiCondiviso.fold(0.0, (s, v) => s + v);

    return _SectionCard(
      accent: accentE,
      icon: Icons.hub_rounded,
      title: l.theModels,
      child: Column(
        children: [
        IntrinsicHeight(
        child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ════════════════════════════════════
          //  ESCLUSIVO
          // ════════════════════════════════════
          Expanded(
            child: _PlanCard(
              theme: theme,
              isDark: isDark,
              accent: accentE,
              icon: Icons.spa_rounded,
              name: l.bmExclusiveGarden,
              price: l.bmFromPerMonth(_totaleMeseEsclusivo(1).toStringAsFixed(0)),
              features: [
                l.bmFeatDedicatedPlot,
                l.bmFeatFullCatalog,
                l.bmFeatFreshOrPreserves,
                l.bmFeatShippingCustomer,
                l.bmFeatDirectContact,
                l.bmFeatFullControl,
              ],
              breakdown: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.bmCostBreakdown,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: accentE)),
                  const SizedBox(height: 4),
                  Text(l.bmMinOperational,
                      style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: DataTable(
                      headingRowColor: WidgetStatePropertyAll(accentE.withAlpha(isDark ? 30 : 15)),
                      headingTextStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: accentE),
                      dataTextStyle: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface),
                      columnSpacing: 20,
                      columns: [
                        DataColumn(label: Text(l.bmCostItem)),
                        for (final nLot in lottiOptions) DataColumn(label: Text(nLot == 1 ? l.bmPlotSingular(nLot) : l.bmPlotsPlural(nLot)), numeric: true),
                      ],
                      rows: [
                        for (final v in _vociEsclusivo(l))
                          DataRow(cells: [
                            DataCell(Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(v.$1),
                                if (v.$3)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 4),
                                    child: Tooltip(
                                      message: l.bmFixedTooltip(_lottiDefault, (v.$4 * 100).toInt()),
                                      child: Icon(Icons.info_outline, size: 13, color: Colors.grey[400]),
                                    ),
                                  ),
                              ],
                            )),
                            for (final nLot in lottiOptions)
                              DataCell(Text('\u20AC${_calcVoce(v.$2, v.$3, v.$4, nLot).toStringAsFixed(0)}')),
                          ]),
                        DataRow(
                          color: WidgetStatePropertyAll(accentE.withAlpha(isDark ? 20 : 10)),
                          cells: [
                            DataCell(Text(l.bmTotalMonth, style: TextStyle(fontWeight: FontWeight.w800, color: accentE))),
                            for (final nLot in lottiOptions)
                              DataCell(Text('\u20AC${_totaleMeseEsclusivo(nLot).toStringAsFixed(0)}',
                                  style: TextStyle(fontWeight: FontWeight.w800, color: accentE))),
                          ],
                        ),
                        DataRow(cells: [
                          DataCell(Text(l.bmTotalYear, style: TextStyle(fontWeight: FontWeight.w700, color: Colors.grey[600]))),
                          for (final nLot in lottiOptions)
                            DataCell(Text('\u20AC${(_totaleMeseEsclusivo(nLot) * 12).toStringAsFixed(0)}',
                                style: TextStyle(fontWeight: FontWeight.w700, color: Colors.grey[600]))),
                        ]),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 16),

          // ════════════════════════════════════
          //  CONDIVISO
          // ════════════════════════════════════
          Expanded(
            child: _PlanCard(
              theme: theme,
              isDark: isDark,
              accent: accentC,
              icon: Icons.groups_rounded,
              name: l.bmSharedGarden,
              price: l.bmFromPerMonth(condivisoTotale.toStringAsFixed(0)),
              features: [
                l.bmFeatVirtualSlots,
                l.bmFeatSeasonalCatalog,
                l.bmFeatFreshOrPreserves,
                l.bmFeatShippingCustomer,
                l.bmFeatGamification,
                l.bmFeatPartialControl,
              ],
              breakdown: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.bmCostBreakdown,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: accentC)),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: DataTable(
                      headingRowColor: WidgetStatePropertyAll(accentC.withAlpha(isDark ? 30 : 15)),
                      headingTextStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: accentC),
                      dataTextStyle: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface),
                      columnSpacing: 20,
                      columns: [
                        DataColumn(label: Text(l.bmCostItem)),
                        for (final nLot in lottiOptions) DataColumn(label: Text(nLot == 1 ? l.bmPlotSingular(nLot) : l.bmPlotsPlural(nLot)), numeric: true),
                      ],
                      rows: [
                        for (final v in _vociCondiviso(l))
                          DataRow(cells: [
                            DataCell(Text(v.$1)),
                            for (final nLot in lottiOptions)
                              DataCell(Text('\u20AC${(v.$2 * nLot).toStringAsFixed(0)}')),
                          ]),
                        DataRow(
                          color: WidgetStatePropertyAll(accentC.withAlpha(isDark ? 20 : 10)),
                          cells: [
                            DataCell(Text(l.bmTotalMonth, style: TextStyle(fontWeight: FontWeight.w800, color: accentC))),
                            for (final nLot in lottiOptions)
                              DataCell(Text('\u20AC${(condivisoTotale * nLot).toStringAsFixed(0)}',
                                  style: TextStyle(fontWeight: FontWeight.w800, color: accentC))),
                          ],
                        ),
                        DataRow(cells: [
                          DataCell(Text(l.bmTotalYear, style: TextStyle(fontWeight: FontWeight.w700, color: Colors.grey[600]))),
                          for (final nLot in lottiOptions)
                            DataCell(Text('\u20AC${(condivisoTotale * nLot * 12).toStringAsFixed(0)}',
                                style: TextStyle(fontWeight: FontWeight.w700, color: Colors.grey[600]))),
                        ]),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      ),

        const SizedBox(height: 16),

        IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Produzione attesa ──
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32).withAlpha(isDark ? 20 : 10),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF2E7D32).withAlpha(50)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('🌽 ${l.bmExpectedProduction}',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurface)),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: DataTable(
                        headingRowColor: WidgetStatePropertyAll(
                            const Color(0xFF2E7D32).withAlpha(isDark ? 30 : 15)),
                        headingTextStyle: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF2E7D32)),
                        dataTextStyle: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface),
                        columnSpacing: 24,
                        columns: [
                          DataColumn(label: Text(l.bmProductLabel)),
                          DataColumn(label: Text(l.bmOnePlot), numeric: true),
                          DataColumn(label: Text(l.bmFourPlots), numeric: true),
                          DataColumn(label: Text(l.bmTenPlots), numeric: true),
                        ],
                        rows: [
                          _prodRow(l.bmAllFresh, 45, 'kg'),
                          DataRow(cells: [
                            DataCell(Text(l.bmAllProcessed)),
                            DataCell(Text('~35\u201346 vasetti')),
                            DataCell(Text('~140\u2013184 vasetti')),
                            DataCell(Text('~350\u2013460 vasetti')),
                          ]),
                          DataRow(
                            color: WidgetStatePropertyAll(
                                const Color(0xFF2E7D32).withAlpha(isDark ? 20 : 10)),
                            cells: [
                              DataCell(Text(l.bmNeedsCoverage,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF2E7D32)))),
                              DataCell(Text(l.bmOnePerson)),
                              DataCell(Text(l.bmThreeFourPersons)),
                              DataCell(Text(l.bmEightTenPersons)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(width: 16),

            // ── Note informative ──
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.colorScheme.outlineVariant.withAlpha(60)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.notes,
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurface)),
                    const SizedBox(height: 12),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _noteItem(Icons.receipt_long_rounded, l.bmNotePricesVat, theme),
                            const SizedBox(height: 10),
                            _noteItem(Icons.calendar_month_rounded, l.bmNoteAnnualBasis, theme),
                            const SizedBox(height: 10),
                            _noteItem(Icons.local_shipping_rounded, l.bmNoteShippingExcl, theme),
                            const SizedBox(height: 10),
                            _noteItem(Icons.grass_rounded, l.bmNoteYieldVariation, theme),
                            const SizedBox(height: 10),
                            _noteItem(Icons.scale_rounded, l.bmNotePlotSize, theme),
                            const SizedBox(height: 10),
                            _noteItem(Icons.people_rounded, l.bmNoteAvgConsumption, theme),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        ),
      ],
      ),
    );
  }

  static DataRow _prodRow(String label, int perLotto, String unit) {
    return DataRow(cells: [
      DataCell(Text(label)),
      DataCell(Text('~$perLotto $unit')),
      DataCell(Text('~${perLotto * 4} $unit')),
      DataCell(Text('~${perLotto * 10} $unit')),
    ]);
  }

  static Widget _noteItem(IconData icon, String text, ThemeData theme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.grey[500]),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
              style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: theme.colorScheme.onSurface.withAlpha(160))),
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.theme,
    required this.isDark,
    required this.accent,
    required this.icon,
    required this.name,
    required this.price,
    required this.features,
    this.breakdown,
  });
  final ThemeData theme;
  final bool isDark;
  final Color accent;
  final IconData icon;
  final String name;
  final String price;
  final List<String> features;
  final Widget? breakdown;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent.withAlpha(isDark ? 20 : 10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: accent, size: 22),
                  const SizedBox(width: 8),
                  Text(name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: accent)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withAlpha(30),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(price, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: accent)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final f in features)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle_rounded, size: 14, color: accent),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(f, style: TextStyle(fontSize: 12, height: 1.4, color: theme.colorScheme.onSurface.withAlpha(180))),
                  ),
                ],
              ),
            ),
          if (breakdown != null) ...[
            const SizedBox(height: 16),
            Divider(color: accent.withAlpha(40)),
            const SizedBox(height: 8),
            breakdown!,
          ],
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  SECTION 2 — REVENUE STREAMS
// ═══════════════════════════════════════════════════════════

class _RevenueStreamsSection extends StatelessWidget {
  const _RevenueStreamsSection({required this.theme, required this.isDark});
  final ThemeData theme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return _SectionCard(
      accent: const Color(0xFF1565C0),
      icon: Icons.account_balance_wallet_rounded,
      title: l.revenueStreams,
      child: Column(
        children: [
          LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth > 800;
            final cards = [
              _RevenueLineCard(
                theme: theme,
                isDark: isDark,
                icon: Icons.spa_rounded,
                accent: const Color(0xFF2E7D32),
                label: l.bmD2cExclusiveFee,
                amount: l.bmD2cExclusiveAmount,
                detail: l.bmD2cExclusiveDetail,
                tag: l.bmTagRecurring,
                tagColor: const Color(0xFF2E7D32),
              ),
              _RevenueLineCard(
                theme: theme,
                isDark: isDark,
                icon: Icons.groups_rounded,
                accent: const Color(0xFF2E7D32),
                label: l.bmD2cSharedFee,
                amount: l.bmD2cSharedAmount,
                detail: l.bmD2cSharedDetail,
                tag: l.bmTagRecurring,
                tagColor: const Color(0xFF2E7D32),
              ),
              _RevenueLineCard(
                theme: theme,
                isDark: isDark,
                icon: Icons.business_rounded,
                accent: const Color(0xFF1565C0),
                label: l.bmB2bWelfareFee,
                amount: l.bmB2bWelfareAmount,
                detail: l.bmB2bWelfareDetail,
                tag: l.bmTagRecurring,
                tagColor: const Color(0xFF2E7D32),
              ),
              _RevenueLineCard(
                theme: theme,
                isDark: isDark,
                icon: Icons.local_shipping_rounded,
                accent: const Color(0xFF6A1B9A),
                label: l.bmShippingLabel,
                amount: l.bmShippingAmount,
                detail: l.bmShippingDetail,
                tag: l.bmTagVariable,
                tagColor: const Color(0xFFE65100),
              ),
            ];
            if (wide) {
              return Column(
                children: [
                  IntrinsicHeight(
                    child: Row(children: [
                      Expanded(child: cards[0]),
                      const SizedBox(width: 12),
                      Expanded(child: cards[1]),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(children: [
                      Expanded(child: cards[2]),
                      const SizedBox(width: 12),
                      Expanded(child: cards[3]),
                    ]),
                  ),
                ],
              );
            }
            return Column(
              children: [
                for (int i = 0; i < cards.length; i++) ...[
                  cards[i],
                  if (i < cards.length - 1) const SizedBox(height: 10),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _RevenueLineCard extends StatelessWidget {
  const _RevenueLineCard({
    required this.theme,
    required this.isDark,
    required this.icon,
    required this.accent,
    required this.label,
    required this.amount,
    required this.detail,
    required this.tag,
    required this.tagColor,
  });
  final ThemeData theme;
  final bool isDark;
  final IconData icon;
  final Color accent;
  final String label;
  final String amount;
  final String detail;
  final String tag;
  final Color tagColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accent, accent.withAlpha(180)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: Colors.white, size: 17),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(label,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                      color: theme.colorScheme.onSurface,
                    )),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: tagColor.withAlpha(isDark ? 40 : 20),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: tagColor.withAlpha(60)),
                ),
                child: Text(tag,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                      color: tagColor,
                    )),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(amount,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 17,
                color: accent,
              )),
          const SizedBox(height: 6),
          Text(detail,
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: theme.colorScheme.onSurface.withAlpha(160),
              )),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  SECTION 3 — STRUTTURA COSTI
// ═══════════════════════════════════════════════════════════

class _CostStructureSection extends StatelessWidget {
  const _CostStructureSection({required this.theme, required this.isDark});
  final ThemeData theme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    const accent = Color(0xFFC62828);
    const green = Color(0xFF2E7D32);
    return _SectionCard(
      accent: accent,
      icon: Icons.pie_chart_rounded,
      title: l.costStructure,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── ROW 1: Base costi + Spedizioni ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Base costi operativi
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.bmBaseCosts,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: theme.colorScheme.onSurface)),
                    const SizedBox(height: 4),
                    Text(l.bmHectareCalc,
                        style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                    const SizedBox(height: 10),
                    _costTable(
                      headerColor: accent,
                      headers: [l.item, l.bmPerHaYear, l.bmPerPlotMonth],
                      colWidths: {0: const FlexColumnWidth(3), 1: const FlexColumnWidth(1.5), 2: const FlexColumnWidth(1.5)},
                      rows: [
                        [l.bmCultivations, '\u20AC70.000', '\u20AC5,83'],
                        [l.bmPreparations, '\u20AC40.000', '\u20AC3,33'],
                      ],
                      totals: [
                        ([l.bmTotShared, '\u20AC110.000', '\u20AC9,16'], accent, false),
                        ([l.bmTotExclusive, '\u20AC165.000', '\u20AC13,74'], accent, true),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Spedizioni
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.bmShippingLabel,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF6A1B9A))),
                    const SizedBox(height: 4),
                    Text(l.bmShippingAmount,
                        style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                    const SizedBox(height: 10),
                    _costTable(
                      headerColor: const Color(0xFF6A1B9A),
                      headers: [l.bmType, l.bmCostLabel],
                      colWidths: {0: const FlexColumnWidth(2.5), 1: const FlexColumnWidth(2)},
                      rows: [
                        [l.bmJarsStandard, '\u20AC6,50'],
                        [l.bmFreshRefrigerated, '\u20AC14,00'],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ── ROW 2: Margini Condiviso + Esclusivo ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.bmMarginsShared,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: green)),
                    Text(l.bmSharedNetPerPlot,
                        style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                    const SizedBox(height: 10),
                    _costTable(
                      headerColor: green,
                      headers: ['', l.bmRevenueLabel, l.bmCostLabel, l.bmMarginLabel, '%'],
                      colWidths: {0: const FlexColumnWidth(2), 1: const FlexColumnWidth(1.2), 2: const FlexColumnWidth(1.2), 3: const FlexColumnWidth(1.2), 4: const FlexColumnWidth(0.8)},
                      rows: [
                        [l.bmFreshPct, '\u20AC16,39', '\u20AC5,83', '\u20AC10,56', '64%'],
                        [l.bmProcessedPct, '\u20AC7,38', '\u20AC3,33', '\u20AC4,05', '55%'],
                      ],
                      totals: [
                        ([l.bmTotalLabel, '\u20AC23,77', '\u20AC9,16', '\u20AC14,61', '61%'], green, false),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.bmMarginsExclusive,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFFE65100))),
                    Text(l.bmExclusiveCostPlus,
                        style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                    const SizedBox(height: 10),
                    _costTable(
                      headerColor: const Color(0xFFE65100),
                      headers: ['', l.bmRevenueLabel, l.bmCostLabel, l.bmMarginLabel, '%'],
                      colWidths: {0: const FlexColumnWidth(1.5), 1: const FlexColumnWidth(1.2), 2: const FlexColumnWidth(1.2), 3: const FlexColumnWidth(1.2), 4: const FlexColumnWidth(0.8)},
                      rows: [
                        ['1 lotto', '\u20AC120,49', '\u20AC13,74', '\u20AC106,75', '89%'],
                        ['4 lotti', '\u20AC137,70', '\u20AC54,96', '\u20AC82,74', '60%'],
                        ['10 lotti', '\u20AC349,18', '\u20AC137,40', '\u20AC211,78', '61%'],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ── ROW 3: B2B Welfare (compact) ──
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.bmMarginsB2b,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF1565C0))),
                    Text(l.bmB2bDiscounted,
                        style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                    const SizedBox(height: 10),
                    _costTable(
                      headerColor: const Color(0xFF1565C0),
                      headers: ['', l.bmRevenueLabel, l.bmCostLabel, l.bmMarginLabel, '%'],
                      colWidths: {0: const FlexColumnWidth(2), 1: const FlexColumnWidth(1.2), 2: const FlexColumnWidth(1.2), 3: const FlexColumnWidth(1.2), 4: const FlexColumnWidth(0.8)},
                      rows: [
                        [l.bmPerEmployee, '\u20AC20', '\u20AC9,16', '\u20AC10,84', '54%'],
                      ],
                    ),
                  ],
                ),
              ),
              const Expanded(child: SizedBox()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _costTable({
    required Color headerColor,
    required List<String> headers,
    required Map<int, TableColumnWidth> colWidths,
    required List<List<String>> rows,
    List<(List<String> cells, Color color, bool darker)> totals = const [],
  }) {
    final textColor = theme.colorScheme.onSurface;
    return SizedBox(
      width: double.infinity,
      child: Table(
        columnWidths: colWidths,
        children: [
          // Header
          TableRow(
            decoration: BoxDecoration(
              color: headerColor.withAlpha(isDark ? 30 : 15),
            ),
            children: [
              for (int i = 0; i < headers.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                  child: Text(headers[i],
                      textAlign: i == 0 ? TextAlign.left : TextAlign.right,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: headerColor,
                      )),
                ),
            ],
          ),
          // Data rows
          for (final row in rows)
            TableRow(
              children: [
                for (int i = 0; i < row.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                    child: Text(row[i],
                        textAlign: i == 0 ? TextAlign.left : TextAlign.right,
                        style: TextStyle(fontSize: 11, color: textColor)),
                  ),
              ],
            ),
          // Total rows
          for (final t in totals)
            TableRow(
              decoration: BoxDecoration(
                color: t.$2.withAlpha(t.$3 ? (isDark ? 30 : 15) : (isDark ? 20 : 10)),
              ),
              children: [
                for (int i = 0; i < t.$1.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                    child: Text(t.$1[i],
                        textAlign: i == 0 ? TextAlign.left : TextAlign.right,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: t.$1[i].isEmpty ? Colors.transparent : t.$2,
                        )),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  SECTION 4 — UNIT ECONOMICS PER SEGMENTO
// ═══════════════════════════════════════════════════════════

class _UnitEconomicsSection extends StatelessWidget {
  const _UnitEconomicsSection({required this.theme, required this.isDark});
  final ThemeData theme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    const accent = Color(0xFF00897B);
    final green = const Color(0xFF2E7D32);
    final orange = const Color(0xFFE65100);
    final blue = const Color(0xFF1565C0);

    return _SectionCard(
      accent: accent,
      icon: Icons.person_pin_rounded,
      title: l.unitEconomicsPerSegment,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Esclusivo full-width on top ──
          _UESegmentCard(
            theme: theme,
            isDark: isDark,
            accent: orange,
            icon: Icons.star_rounded,
            title: l.d2cExclusive,
            subtitle: l.d2cExclusiveDesc,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Table(
                    columnWidths: const {
                      0: FlexColumnWidth(2),
                      1: FlexColumnWidth(1.2),
                      2: FlexColumnWidth(1.2),
                      3: FlexColumnWidth(1.2),
                      4: FlexColumnWidth(0.8),
                    },
                    children: [
                      TableRow(
                        decoration: BoxDecoration(
                          color: orange.withAlpha(isDark ? 30 : 15),
                        ),
                        children: [
                          for (final (idx, h) in [l.bmScenario, l.bmRevenueLabel, l.bmCostLabel, l.bmMarginLabel, '%'].indexed)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 6),
                              child: Text(h,
                                  textAlign: idx == 0
                                      ? TextAlign.left
                                      : TextAlign.right,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: orange,
                                  )),
                            ),
                        ],
                      ),
                      for (final r in [
                        (l.bmPlotSingular(1), '\u20AC120,49', '\u20AC13,74', '\u20AC106,75', '89%'),
                        (l.bmPlotsPlural(4), '\u20AC137,70', '\u20AC54,96', '\u20AC82,74', '60%'),
                        (l.bmPlotsPlural(10), '\u20AC349,18', '\u20AC137,40', '\u20AC211,78', '61%'),
                      ])
                        TableRow(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 5),
                              child: Text(r.$1,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: theme.colorScheme.onSurface,
                                  )),
                            ),
                            for (final v in [r.$2, r.$3, r.$4, r.$5])
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 5),
                                child: Text(v,
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: theme.colorScheme.onSurface,
                                    )),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // ── Condiviso + B2B side by side ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _UESegmentCard(
                    theme: theme,
                    isDark: isDark,
                    accent: green,
                    icon: Icons.groups_rounded,
                    title: l.d2cShared,
                    subtitle: '\u20AC29/lotto/mese',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ueDetailRow(l.bmNetFee, '\u20AC23,77/mese'),
                        _ueDetailRow('  ${l.bmFreshPct}', '\u20AC16,39'),
                        _ueDetailRow('  ${l.bmProcessedPct}', '\u20AC7,38'),
                        _ueDetailRow(l.bmShippingLabel, l.bmShippingAtCustomer),
                        const SizedBox(height: 8),
                        const Divider(height: 1),
                        const SizedBox(height: 8),
                        _ueDetailRow(l.bmArpu, '\u20AC285/anno'),
                        _ueDetailRow(l.bmOurCost, '\u20AC9,16/mese'),
                        _ueHighlightRow(
                            l.bmMarginLabel, '\u20AC14,61 (61%)', green),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _UESegmentCard(
                    theme: theme,
                    isDark: isDark,
                    accent: blue,
                    icon: Icons.business_rounded,
                    title: l.b2bWelfare,
                    subtitle: '\u20AC20/mese (sconto da \u20AC29)',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ueDetailRow(l.bmFullFee, '\u20AC29/mese'),
                        _ueDetailRow(l.bmWelfareDiscount, '-\u20AC9'),
                        _ueDetailRow(l.bmDiscountedFee, '\u20AC20/mese'),
                        _ueDetailRow(l.bmShippingLabel, l.bmShippingAtCompany),
                        const SizedBox(height: 8),
                        const Divider(height: 1),
                        const SizedBox(height: 8),
                        _ueDetailRow(l.bmArpu, '\u20AC240/anno'),
                        _ueDetailRow(l.bmOurCost, '\u20AC9,16/mese'),
                        _ueHighlightRow(
                            l.bmMarginLabel, '\u20AC10,84 (54%)', blue),
                      ],
                    ),
                  ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ── Riepilogo margini ──
          Text(l.bmMarginSummary,
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w800, color: accent)),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: Table(
              columnWidths: const {
                0: FlexColumnWidth(2.5),
                1: FlexColumnWidth(1.2),
                2: FlexColumnWidth(1.2),
                3: FlexColumnWidth(1.2),
                4: FlexColumnWidth(0.8),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(
                    color: accent.withAlpha(isDark ? 30 : 15),
                  ),
                  children: [
                    for (final (idx, h) in [l.bmSegment, l.bmRevenuePerMonth, l.bmCostPerMonth, l.bmMarginLabel, '%'].indexed)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 7),
                        child: Text(h,
                            textAlign:
                                idx == 0 ? TextAlign.left : TextAlign.right,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: accent,
                            )),
                      ),
                  ],
                ),
                for (final r in [
                  ('${l.bmExclusive} ${l.bmPlotSingular(1)}', '\u20AC120,49', '\u20AC13,74', '\u20AC106,75', '89%', orange),
                  ('${l.bmExclusive} ${l.bmPlotsPlural(4)}', '\u20AC137,70', '\u20AC54,96', '\u20AC82,74', '60%', orange),
                  ('${l.bmExclusive} ${l.bmPlotsPlural(10)}', '\u20AC349,18', '\u20AC137,40', '\u20AC211,78', '61%', orange),
                  ('${l.bmShared} ${l.bmPlotSingular(1)}', '\u20AC23,77', '\u20AC9,16', '\u20AC14,61', '61%', green),
                  (l.b2bWelfare, '\u20AC20,00', '\u20AC9,16', '\u20AC10,84', '54%', blue),
                ])
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        child: Text(r.$1,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: r.$6,
                            )),
                      ),
                      for (final v in [r.$2, r.$3, r.$4, r.$5])
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 6),
                          child: Text(v,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.colorScheme.onSurface,
                              )),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ueDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(label,
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurface.withAlpha(160),
              )),
          const Spacer(),
          Text(value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              )),
        ],
      ),
    );
  }

  Widget _ueHighlightRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
        decoration: BoxDecoration(
          color: color.withAlpha(isDark ? 25 : 12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Text(label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: color,
                )),
            const Spacer(),
            Text(value,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: color,
                )),
          ],
        ),
      ),
    );
  }
}

class _UESegmentCard extends StatelessWidget {
  const _UESegmentCard({
    required this.theme,
    required this.isDark,
    required this.accent,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });
  final ThemeData theme;
  final bool isDark;
  final Color accent;
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withAlpha(60)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accent, accent.withAlpha(180)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: Colors.white, size: 17),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: theme.colorScheme.onSurface,
                        )),
                    Text(subtitle,
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.colorScheme.onSurface.withAlpha(140),
                        )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  SECTION 6 — P&L STATO STAZIONARIO (1 ettaro, 1000 slot)
// ═══════════════════════════════════════════════════════════

class _SteadyStatePnlSection extends StatelessWidget {
  const _SteadyStatePnlSection({required this.theme, required this.isDark});
  final ThemeData theme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    const accent = Color(0xFF2E7D32);
    const orange = Color(0xFFE65100);
    const blue = Color(0xFF1565C0);
    const red = Color(0xFFC62828);
    final textColor = theme.colorScheme.onSurface;

    return _SectionCard(
      accent: accent,
      icon: Icons.analytics_rounded,
      title: l.plSteadyState,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Mix ipotesi
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: accent.withAlpha(50)),
            ),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(Icons.tune_rounded, color: accent, size: 18),
                Text('${l.bmMix}: ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: accent)),
                _mixChip(l.bmSharedPct, accent),
                _mixChip(l.bmExclusivePct, orange),
                _mixChip(l.bmB2bPct, blue),
                Text(l.bmExclusiveAvgPlots,
                    style: TextStyle(fontSize: 11, color: textColor.withAlpha(140))),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // P&L Table
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Ricavi + COGS + Margine
              Expanded(
                flex: 3,
                child: SizedBox(
                  width: double.infinity,
                  child: Table(
                    columnWidths: const {
                      0: FlexColumnWidth(3.5),
                      1: FlexColumnWidth(1),
                      2: FlexColumnWidth(1.5),
                      3: FlexColumnWidth(1.5),
                    },
                    children: [
                      // Header
                      TableRow(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest.withAlpha(120),
                        ),
                        children: [
                          for (final (idx, h) in [l.item, l.bmLots, l.bmPerPlotMonth, l.bmPerYear].indexed)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                              child: Text(h,
                                  textAlign: idx == 0 ? TextAlign.left : TextAlign.right,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                    color: textColor.withAlpha(180),
                                  )),
                            ),
                        ],
                      ),
                      // Ricavi
                      _pnlDataRow(l.bmShared, '600', '\u20AC23,77', '\u20AC171.144', accent),
                      _pnlDataRow(l.bmExclusiveFourLotsDesc, '250', '\u20AC34,43', '\u20AC103.280', orange),
                      _pnlDataRow(l.b2bWelfare, '150', '\u20AC20', '\u20AC36.000', blue),
                      _pnlTotalRow(l.bmTotalRevenue, '', '', '\u20AC310.424', accent),
                      // Separator
                      TableRow(children: [
                        for (int i = 0; i < 4; i++)
                          const SizedBox(height: 4),
                      ]),
                      // COGS
                      _pnlDataRow(l.bmShared, '600', '\u20AC9,16', '-\u20AC65.952', red),
                      _pnlDataRow('${l.bmExclusive} (+50%)', '250', '\u20AC13,74', '-\u20AC41.220', red),
                      _pnlDataRow(l.b2bWelfare, '150', '\u20AC9,16', '-\u20AC16.488', red),
                      _pnlTotalRow(l.bmTotalCogs, '', '', '-\u20AC123.660', red),
                      // Separator
                      TableRow(children: [
                        for (int i = 0; i < 4; i++)
                          const SizedBox(height: 4),
                      ]),
                      // Margine lordo
                      _pnlHighlightRow(l.bmGrossMargin, '\u20AC186.764', '60,2%'),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Right: Margine per segmento
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.bmMarginBySegment,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: textColor)),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: Table(
                        columnWidths: const {
                          0: FlexColumnWidth(2),
                          1: FlexColumnWidth(1.5),
                          2: FlexColumnWidth(0.8),
                        },
                        children: [
                          TableRow(
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest.withAlpha(120),
                            ),
                            children: [
                              for (final (idx, h) in [l.bmSegment, l.bmMarginLabel, '%'].indexed)
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                                  child: Text(h,
                                      textAlign: idx == 0 ? TextAlign.left : TextAlign.right,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11,
                                        color: textColor.withAlpha(180),
                                      )),
                                ),
                            ],
                          ),
                          for (final r in [
                            (l.bmShared, '\u20AC105.192', '61%', accent),
                            (l.bmExclusive, '\u20AC62.060', '60%', orange),
                            (l.b2bWelfare, '\u20AC19.512', '54%', blue),
                          ])
                            TableRow(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                                  child: Text(r.$1,
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: r.$4)),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                                  child: Text(r.$2, textAlign: TextAlign.right,
                                      style: TextStyle(fontSize: 12, color: textColor)),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                                  child: Text(r.$3, textAlign: TextAlign.right,
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: r.$4)),
                                ),
                              ],
                            ),
                          TableRow(
                            decoration: BoxDecoration(
                              color: accent.withAlpha(isDark ? 25 : 12),
                            ),
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                                child: Text(l.bmTotalLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: accent)),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                                child: Text('\u20AC186.764', textAlign: TextAlign.right,
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: accent)),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                                child: Text('60%', textAlign: TextAlign.right,
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: accent)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Nota
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: accent.withAlpha(isDark ? 25 : 12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: accent.withAlpha(40)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.bmNotesColon, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: accent)),
                          const SizedBox(height: 4),
                          Text(
                            '\u2022 ${l.bmPnlNoteAllVat}\n'
                            '\u2022 ${l.bmPnlNoteShipping}\n'
                            '\u2022 ${l.bmPnlNoteOpex}\n'
                            '\u2022 ${l.bmPnlNoteExclusive}',
                            style: TextStyle(fontSize: 11, height: 1.5, color: textColor.withAlpha(160)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _mixChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 40 : 20),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
    );
  }

  TableRow _pnlDataRow(String label, String lotti, String perLotto, String anno, Color color) {
    final textColor = theme.colorScheme.onSurface;
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          child: Text(label, style: TextStyle(fontSize: 12, color: textColor.withAlpha(180))),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          child: Text(lotti, textAlign: TextAlign.right,
              style: TextStyle(fontSize: 12, color: textColor.withAlpha(140))),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          child: Text(perLotto, textAlign: TextAlign.right,
              style: TextStyle(fontSize: 12, color: textColor.withAlpha(160))),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          child: Text(anno, textAlign: TextAlign.right,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
        ),
      ],
    );
  }

  TableRow _pnlTotalRow(String label, String c2, String c3, String anno, Color color) {
    return TableRow(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withAlpha(60),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
          child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: theme.colorScheme.onSurface)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
          child: Text(c2, textAlign: TextAlign.right, style: const TextStyle(fontSize: 12)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
          child: Text(c3, textAlign: TextAlign.right, style: const TextStyle(fontSize: 12)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
          child: Text(anno, textAlign: TextAlign.right,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color)),
        ),
      ],
    );
  }

  TableRow _pnlHighlightRow(String label, String amount, String pct) {
    const accent = Color(0xFF2E7D32);
    return TableRow(
      decoration: BoxDecoration(
        color: accent.withAlpha(isDark ? 30 : 15),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
          child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: accent)),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: SizedBox.shrink(),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: SizedBox.shrink(),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
          child: Text('$amount ($pct)', textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: accent)),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  SECTION 6 — MARKETING MIX
// ═══════════════════════════════════════════════════════════

class _MarketingMixSection extends StatelessWidget {
  const _MarketingMixSection({required this.theme, required this.isDark});
  final ThemeData theme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    const accent = Color(0xFF6A1B9A);
    const orange = Color(0xFFE65100);
    const green = Color(0xFF2E7D32);
    const blue = Color(0xFF1565C0);
    final textColor = theme.colorScheme.onSurface;

    return _SectionCard(
      accent: accent,
      icon: Icons.campaign_rounded,
      title: l.marketingMix,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── 3 business line cards ──
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // D2C Esclusivo
              Expanded(
                child: _MktChannel(
                  theme: theme,
                  isDark: isDark,
                  accent: orange,
                  icon: Icons.star_rounded,
                  title: l.d2cExclusive,
                  target: l.bmD2cExclusiveTarget,
                  channels: [
                    l.bmMktExclusiveCh1,
                    l.bmMktExclusiveCh2,
                    l.bmMktExclusiveCh3,
                    l.bmMktExclusiveCh4,
                    l.bmMktExclusiveCh5,
                  ],
                  conversion: l.bmMktExclusiveConv,
                  cac: '~\u20AC60',
                  cacColor: orange,
                ),
              ),
              const SizedBox(width: 12),
              // D2C Condiviso
              Expanded(
                child: _MktChannel(
                  theme: theme,
                  isDark: isDark,
                  accent: green,
                  icon: Icons.groups_rounded,
                  title: l.d2cShared,
                  target: l.bmD2cSharedTarget,
                  channels: [
                    l.bmMktSharedCh1,
                    l.bmMktSharedCh2,
                    l.bmMktSharedCh3,
                    l.bmMktSharedCh4,
                    l.bmMktSharedCh5,
                    l.bmMktSharedCh6,
                  ],
                  conversion: l.bmMktSharedConv,
                  cac: '\u20AC9-10',
                  cacColor: green,
                  highlight: l.bmMktSharedHighlight,
                ),
              ),
              const SizedBox(width: 12),
              // B2B Welfare
              Expanded(
                child: _MktChannel(
                  theme: theme,
                  isDark: isDark,
                  accent: blue,
                  icon: Icons.business_rounded,
                  title: l.b2bWelfare,
                  target: l.bmB2bWelfareTarget,
                  channels: [
                    l.bmMktB2bCh1,
                    l.bmMktB2bCh2,
                    l.bmMktB2bCh3,
                    l.bmMktB2bCh4,
                    l.bmMktB2bCh5,
                  ],
                  conversion: l.bmMktB2bConv,
                  cac: '~\u20AC20/dip',
                  cacColor: blue,
                  highlight: l.bmMktB2bHighlight,
                ),
              ),
            ],
          ),
          ),

          const SizedBox(height: 20),

          // ── Pricing per canale ──
          Text(l.bmPricingByChannel,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: accent)),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: Table(
              columnWidths: const {
                0: FlexColumnWidth(3),
                1: FlexColumnWidth(1.5),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1.5),
                4: FlexColumnWidth(0.8),
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(
                    color: accent.withAlpha(isDark ? 30 : 15),
                  ),
                  children: [
                    for (final (idx, h) in [l.bmChannel, l.bmNetRevenue, l.bmDiscountLabel, l.bmMarginLabel, '%'].indexed)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                        child: Text(h,
                            textAlign: idx == 0 ? TextAlign.left : TextAlign.right,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: accent,
                            )),
                      ),
                  ],
                ),
                for (final r in [
                  (l.bmExclusiveOnePlot, '\u20AC120,49', '—', '\u20AC106,75', '89%', orange),
                  (l.bmExclusiveFourPlots, '\u20AC137,70', '—', '\u20AC82,74', '60%', orange),
                  (l.bmSharedDirect, '\u20AC23,77', '—', '\u20AC14,61', '61%', green),
                  (l.bmSharedCoBranding, '\u20AC16,39', '-\u20AC7,38', '\u20AC7,23', '44%', green),
                  (l.b2bWelfare, '\u20AC20,00', '-\u20AC3,77', '\u20AC10,84', '54%', blue),
                ])
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                        child: Text(r.$1,
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: r.$6)),
                      ),
                      for (final v in [r.$2, r.$3, r.$4, r.$5])
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                          child: Text(v,
                              textAlign: TextAlign.right,
                              style: TextStyle(fontSize: 12, color: textColor)),
                        ),
                    ],
                  ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ── CAC / LTV ──
          Text(l.bmCacVsLtv,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: accent)),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: SizedBox(
                  width: double.infinity,
                  child: Table(
                    columnWidths: const {
                      0: FlexColumnWidth(2.5),
                      1: FlexColumnWidth(1),
                      2: FlexColumnWidth(1.5),
                      3: FlexColumnWidth(1),
                    },
                    children: [
                      TableRow(
                        decoration: BoxDecoration(
                          color: accent.withAlpha(isDark ? 30 : 15),
                        ),
                        children: [
                          for (final (idx, h) in [l.bmSegment, 'CAC', 'LTV (12m)', 'LTV:CAC'].indexed)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                              child: Text(h,
                                  textAlign: idx == 0 ? TextAlign.left : TextAlign.right,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: accent,
                                  )),
                            ),
                        ],
                      ),
                      for (final r in [
                        (l.bmExclusive, '\u20AC60', '\u20AC993', '17x', orange),
                        (l.bmSharedDirect, '\u20AC10', '\u20AC175', '18x', green),
                        (l.bmSharedCoBranding, '\u20AC7,38', '\u20AC87', '12x', green),
                        (l.b2bWelfare, '\u20AC20/dip', '\u20AC130', '6,5x', blue),
                      ])
                        TableRow(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                              child: Text(r.$1,
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: r.$5)),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                              child: Text(r.$2, textAlign: TextAlign.right,
                                  style: TextStyle(fontSize: 12, color: textColor)),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                              child: Text(r.$3, textAlign: TextAlign.right,
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textColor)),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                              child: Text(r.$4, textAlign: TextAlign.right,
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: r.$5)),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: accent.withAlpha(isDark ? 25 : 12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: accent.withAlpha(40)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.bmCacNotes, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: accent)),
                      const SizedBox(height: 6),
                      Text(
                        '\u2022 ${l.bmCacNoteCoBranding}\n'
                        '\u2022 ${l.bmCacNoteB2b}\n'
                        '\u2022 ${l.bmCacNoteLtv}\n'
                        '\u2022 ${l.bmCacNoteSustainable}',
                        style: TextStyle(fontSize: 11, height: 1.5, color: textColor.withAlpha(160)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MktChannel extends StatelessWidget {
  const _MktChannel({
    required this.theme,
    required this.isDark,
    required this.accent,
    required this.icon,
    required this.title,
    required this.target,
    required this.channels,
    required this.conversion,
    required this.cac,
    required this.cacColor,
    this.highlight,
  });
  final ThemeData theme;
  final bool isDark;
  final Color accent;
  final IconData icon;
  final String title;
  final String target;
  final List<String> channels;
  final String conversion;
  final String cac;
  final Color cacColor;
  final String? highlight;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final textColor = theme.colorScheme.onSurface;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withAlpha(60)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [accent, accent.withAlpha(180)]),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: Colors.white, size: 17),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: textColor)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: cacColor.withAlpha(isDark ? 40 : 20),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('CAC $cac',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: cacColor)),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Target
          Text(l.bmTarget, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: textColor.withAlpha(140))),
          const SizedBox(height: 2),
          Text(target, style: TextStyle(fontSize: 11, height: 1.4, color: textColor.withAlpha(180))),
          const SizedBox(height: 10),

          // Canali
          Text(l.bmChannelsLabel, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: textColor.withAlpha(140))),
          const SizedBox(height: 4),
          for (final c in channels)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('\u2022 ', style: TextStyle(fontSize: 11, color: accent)),
                  Expanded(
                    child: Text(c, style: TextStyle(fontSize: 11, height: 1.3, color: textColor.withAlpha(180))),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 8),

          // Conversione
          Text(l.bmConversionLabel, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: textColor.withAlpha(140))),
          const SizedBox(height: 2),
          Text(conversion, style: TextStyle(fontSize: 11, height: 1.4, color: textColor.withAlpha(180))),

          // Highlight box
          if (highlight != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accent.withAlpha(isDark ? 25 : 12),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: accent.withAlpha(40)),
              ),
              child: Text(highlight!,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, height: 1.4, color: accent)),
            ),
          ],
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
//  SHARED — Section Card Container
// ═══════════════════════════════════════════════════════════

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.accent,
    required this.icon,
    required this.title,
    required this.child,
  });
  final Color accent;
  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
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
              title: title,
              icon: icon,
              gradientColors: [accent, accent],
              titleColor: accent,
            ),
            child,
          ],
        ),
      ),
    );
  }
}
