import 'dart:html' as html;

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:mgmt_template/features/simulatore/models/cap_table.dart';
import 'package:mgmt_template/features/simulatore/models/convertible_params.dart';
import 'package:mgmt_template/features/simulatore/models/deal_config.dart';
import 'package:mgmt_template/features/simulatore/models/exit_params.dart';
import 'package:mgmt_template/features/simulatore/models/growth_scenario.dart';
import 'package:mgmt_template/features/simulatore/models/special_options.dart';
import 'package:mgmt_template/features/simulatore/engine/simulator_engine.dart';

class DealPdfExport {
  DealPdfExport._();

  // ── Cached fonts ──
  static pw.Font? _fontRegular;
  static pw.Font? _fontBold;

  static Future<void> _ensureFonts() async {
    if (_fontRegular != null && _fontBold != null) return;
    final regularData = await rootBundle.load('assets/fonts/pdf_regular.ttf');
    final boldData = await rootBundle.load('assets/fonts/pdf_bold.ttf');
    _fontRegular = pw.Font.ttf(regularData);
    _fontBold = pw.Font.ttf(boldData);
  }

  // ── Configurable brand identity ──
  // Override these static fields before calling export() to customize branding.
  static String brandName = 'INVESTOR FUND';
  static String brandWebsite = 'investorfund.com';
  static String companyWebsite = 'company.com';

  // ── Brand palette ──
  static final _navy = PdfColor.fromHex('#0C1B33');
  static final _navyMid = PdfColor.fromHex('#142744');
  static final _navyLight = PdfColor.fromHex('#1A3358');
  static final _gold = PdfColor.fromHex('#D4952A');
  static final _cream = PdfColor.fromHex('#F8F6F1');
  static final _grey = PdfColor.fromHex('#8A8E96');

  static final _eur = NumberFormat.currency(
    locale: 'it_IT',
    symbol: '\u20AC',
    decimalDigits: 0,
  );

  static String _pct(double v) => '${v.toStringAsFixed(1)}%';

  static Future<void> export({
    required String dealName,
    required DealConfig config,
    required ConvertibleParams convParams,
    required GrowthScenario scenario,
    required ExitParams exitParams,
    required SpecialOptions options,
    required CapTableEvolution capTable,
    required List<CapTableStage> capStages,
    required List<ExitValuation> exitValuations,
    required ReturnMetrics metrics,
    required List<YearlyProjection> projections,
  }) async {
    await _ensureFonts();
    final pdf = pw.Document();

    // ── Base text styles ──
    final regular = pw.TextStyle(font: _fontRegular, fontBold: _fontBold);
    final bold = pw.TextStyle(
      font: _fontBold,
      fontBold: _fontBold,
      fontWeight: pw.FontWeight.bold,
    );

    final now = DateTime.now();
    final dateStr = DateFormat('dd MMMM yyyy', 'it_IT').format(now);

    // ════════════════════════════════════════════════
    // PAGE 1 — Deal Overview
    // ════════════════════════════════════════════════
    pdf.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.zero,
      build: (ctx) {
        return pw.Column(children: [
          // ── Navy header band ──
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.fromLTRB(40, 28, 40, 22),
            decoration: pw.BoxDecoration(color: _navy),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(brandName, style: bold.copyWith(
                          fontSize: 24,
                          color: PdfColors.white,
                          letterSpacing: 3,
                        )),
                        pw.SizedBox(height: 2),
                        pw.Row(children: [
                          pw.Text(brandWebsite, style: regular.copyWith(
                            fontSize: 9,
                            color: _gold,
                          )),
                          pw.Text('  |  ', style: regular.copyWith(
                            fontSize: 9,
                            color: PdfColor.fromHex('#667788'),
                          )),
                          pw.Text(companyWebsite, style: bold.copyWith(
                            fontSize: 9,
                            color: _gold,
                          )),
                        ]),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('DEAL REPORT', style: bold.copyWith(
                          fontSize: 10,
                          color: PdfColors.white,
                          letterSpacing: 2,
                        )),
                        pw.SizedBox(height: 4),
                        pw.Text(dateStr, style: regular.copyWith(
                          fontSize: 8,
                          color: PdfColor.fromHex('#8899AA'),
                        )),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 14),
                // Gold accent line
                pw.Container(height: 2, color: _gold),
                pw.SizedBox(height: 14),
                // Deal name
                pw.Text(dealName.toUpperCase(), style: bold.copyWith(
                  fontSize: 20,
                  color: PdfColors.white,
                  letterSpacing: 1.5,
                )),
                pw.SizedBox(height: 4),
                pw.Text('Confidential - For Internal Use Only', style: regular.copyWith(
                  fontSize: 8,
                  color: PdfColor.fromHex('#667788'),
                )),
              ],
            ),
          ),

          // ── Content area ──
          pw.Expanded(
            child: pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.fromLTRB(40, 20, 40, 0),
              color: PdfColors.white,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // ── Key Metrics Row (hero cards) ──
                  pw.Row(children: [
                    _heroMetric('MOIC', '${metrics.moic.toStringAsFixed(1)}x', regular, bold),
                    pw.SizedBox(width: 10),
                    _heroMetric('IRR', _pct(metrics.irr * 100), regular, bold),
                    pw.SizedBox(width: 10),
                    _heroMetric('DPI', '${metrics.dpi.toStringAsFixed(2)}x', regular, bold),
                    pw.SizedBox(width: 10),
                    _heroMetric('PAYBACK', '${metrics.yearsToReturn.toStringAsFixed(1)}y', regular, bold),
                  ]),
                  pw.SizedBox(height: 16),

                  // ── Card row: Deal Structure + Riepilogo ──
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        child: _card(
                          title: 'Struttura Deal',
                          accent: PdfColor.fromHex('#1565C0'),
                          regular: regular,
                          bold: bold,
                          children: [
                            _cardKv('Valutazione Pre-Money', _eur.format(config.preMoneyValuation), regular, bold),
                            _cardKv('Ticket di Investimento', _eur.format(config.ticketEur), regular, bold),
                            _cardKv('Struttura', _structureLabel(config.structureType), regular, bold),
                            if (config.structureType == StructureType.equityPlusConvertible) ...[
                              _cardKv('Split Equity', '${(config.equitySplit * 100).toStringAsFixed(0)}%', regular, bold),
                            ],
                          ],
                        ),
                      ),
                      pw.SizedBox(width: 12),
                      pw.Expanded(
                        child: _card(
                          title: 'Riepilogo',
                          accent: PdfColor.fromHex('#2E7D32'),
                          regular: regular,
                          bold: bold,
                          children: [
                            _cardKv('Post-Money Valuation', _eur.format(config.postMoneyValuation), regular, bold, highlight: true),
                            _cardDivider(),
                            _cardKv('Equity %', '${config.equityPercent.toStringAsFixed(2)}%', regular, bold),
                            _cardKv('Importo Equity', _eur.format(config.equityAmount), regular, bold),
                            if (config.structureType == StructureType.equityPlusConvertible)
                              _cardKv('Importo Convertibile', _eur.format(config.convertibleAmount), regular, bold),
                            _cardDivider(),
                            _cardKv('Ticket Totale', _eur.format(config.ticketEur), regular, bold, highlight: true),
                          ],
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 12),

                  // ── Opzioni Speciali (solo se almeno una attiva) ──
                  ..._buildOptionsCards(options, regular, bold),

                  // ── Card row: Convertible (if any) + Exit ──
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (config.structureType != StructureType.equity) ...[
                        pw.Expanded(
                          child: _card(
                            title: config.structureType == StructureType.safe
                                ? 'Parametri SAFE'
                                : 'Parametri Convertibile',
                            accent: PdfColor.fromHex('#00838F'),
                            regular: regular,
                            bold: bold,
                            children: [
                              _cardKv('Valuation Cap', _eur.format(convParams.valuationCap), regular, bold),
                              _cardKv('Discount', '${(convParams.discountRate * 100).toStringAsFixed(0)}%', regular, bold),
                              if (config.structureType != StructureType.safe) ...[
                                _cardKv('Tasso Interesse', '${(convParams.interestRate * 100).toStringAsFixed(1)}%', regular, bold),
                                _cardKv('Maturita', '${convParams.maturityMonths} mesi', regular, bold),
                              ],
                            ],
                          ),
                        ),
                        pw.SizedBox(width: 12),
                      ],
                      pw.Expanded(
                        child: _card(
                          title: 'Parametri Exit',
                          accent: PdfColor.fromHex('#2E7D32'),
                          regular: regular,
                          bold: bold,
                          children: [
                            _cardKv('Metodo Primario', exitParams.primaryMethod.name.toUpperCase(), regular, bold),
                            _cardKv('ARR Multiple', '${exitParams.arrMultiple.toStringAsFixed(1)}x', regular, bold),
                            _cardKv('EBITDA Multiple', '${exitParams.ebitdaMultiple.toStringAsFixed(1)}x', regular, bold),
                            _cardKv('Revenue Multiple', '${exitParams.revenueMultiple.toStringAsFixed(1)}x', regular, bold),
                            _cardKv('Anno Exit', 'Anno ${exitParams.exitYear}', regular, bold),
                          ],
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 12),

                  // ── Card: Scenario Builder (full width, like the app) ──
                  pw.Expanded(
                    child: _scenarioCard(scenario, projections, regular, bold),
                  ),
                ],
              ),
            ),
          ),

          // ── Footer ──
          pw.SizedBox(height: 12),
          _footer(regular, bold, 1),
        ]);
      },
    ));

    // ════════════════════════════════════════════════
    // PAGE 2 — Projections, Cap Table, Exit
    // ════════════════════════════════════════════════
    pdf.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.zero,
      build: (ctx) {
        return pw.Column(children: [
          // ── Slim navy header ──
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.fromLTRB(40, 16, 40, 14),
            decoration: pw.BoxDecoration(color: _navy),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(brandName, style: bold.copyWith(
                  fontSize: 14,
                  color: PdfColors.white,
                  letterSpacing: 2,
                )),
                pw.Text(dealName.toUpperCase(), style: regular.copyWith(
                  fontSize: 9,
                  color: PdfColor.fromHex('#8899AA'),
                  letterSpacing: 1,
                )),
              ],
            ),
          ),
          pw.Container(height: 2, color: _gold),

          // ── Content ──
          pw.Expanded(
            child: pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.fromLTRB(40, 24, 40, 0),
              color: PdfColors.white,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  _sectionTitle('PROIEZIONI ANNUALI', regular, bold),
                  pw.SizedBox(height: 10),
                  _projectionsTable(projections, regular, bold),
                  pw.SizedBox(height: 24),

                  if (capStages.isNotEmpty) ...[
                    _sectionTitle('CAP TABLE EVOLUTION', regular, bold),
                    pw.SizedBox(height: 10),
                    _capTable(capStages, regular, bold),
                    pw.SizedBox(height: 24),
                  ],

                  if (exitValuations.isNotEmpty) ...[
                    _sectionTitle('EXIT VALUATIONS', regular, bold),
                    pw.SizedBox(height: 10),
                    _exitTable(exitValuations, regular, bold),
                  ],
                ],
              ),
            ),
          ),

          // ── Footer ──
          pw.SizedBox(height: 12),
          _footer(regular, bold, 2),
        ]);
      },
    ));

    // ── Save & download ──
    final bytes = await pdf.save();
    final blob = html.Blob([bytes], 'application/pdf');
    final url = html.Url.createObjectUrlFromBlob(blob);
    final safeName = dealName
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(' ', '_');
    html.AnchorElement(href: url)
      ..setAttribute(
        'download',
        'DealReport_${safeName}_${DateFormat('yyyyMMdd').format(now)}.pdf',
      )
      ..click();
    html.Url.revokeObjectUrl(url);
  }

  // ════════════════════════════════════════════
  // WIDGET HELPERS
  // ════════════════════════════════════════════

  static String _structureLabel(StructureType t) => switch (t) {
    StructureType.equity => 'Equity',
    StructureType.safe => 'SAFE',
    StructureType.equityPlusConvertible => 'Equity + Convertibile',
  };

  /// Section title with gold accent bar
  static pw.Widget _sectionTitle(String text, pw.TextStyle regular, pw.TextStyle bold) {
    return pw.Row(children: [
      pw.Container(width: 3, height: 14, color: _gold),
      pw.SizedBox(width: 8),
      pw.Text(text, style: bold.copyWith(
        fontSize: 10,
        color: _navy,
        letterSpacing: 1.5,
      )),
    ]);
  }

  /// Card container mimicking the app's Card with border + section header
  static pw.Widget _card({
    required String title,
    required PdfColor accent,
    required pw.TextStyle regular,
    required pw.TextStyle bold,
    required List<pw.Widget> children,
    String? badge,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.circular(10),
        border: pw.Border.all(color: accent, width: 0.8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Header row with colored title
          pw.Row(children: [
            pw.Container(width: 3, height: 12, color: accent),
            pw.SizedBox(width: 6),
            pw.Text(title, style: bold.copyWith(
              fontSize: 9.5,
              color: accent,
              letterSpacing: 0.3,
            )),
            if (badge != null) ...[
              pw.SizedBox(width: 8),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: pw.BoxDecoration(
                  color: accent,
                  borderRadius: pw.BorderRadius.circular(3),
                ),
                child: pw.Text(badge, style: bold.copyWith(
                  fontSize: 6.5,
                  color: PdfColors.white,
                  letterSpacing: 0.5,
                )),
              ),
            ],
          ]),
          pw.SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  /// Full-width Scenario Builder card mimicking the app layout
  static pw.Widget _scenarioCard(
    GrowthScenario scenario,
    List<YearlyProjection> projections,
    pw.TextStyle regular,
    pw.TextStyle bold,
  ) {
    final accent = PdfColor.fromHex('#00838F');
    final numFmt = NumberFormat('#,##0');

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.circular(10),
        border: pw.Border.all(color: accent, width: 0.8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Header
          pw.Row(children: [
            pw.Container(width: 3, height: 12, color: accent),
            pw.SizedBox(width: 6),
            pw.Text('Scenario Builder', style: bold.copyWith(
              fontSize: 9.5, color: accent, letterSpacing: 0.3,
            )),
            pw.SizedBox(width: 8),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: pw.BoxDecoration(
                color: accent,
                borderRadius: pw.BorderRadius.circular(3),
              ),
              child: pw.Text(scenario.name.toUpperCase(), style: bold.copyWith(
                fontSize: 6.5, color: PdfColors.white, letterSpacing: 0.5,
              )),
            ),
          ]),
          pw.SizedBox(height: 10),

          // Parameters in 2 columns
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(child: pw.Column(
                children: [
                  _cardKv('Crescita Utenti', '${(scenario.userGrowthRate * 100).toStringAsFixed(0)}%', regular, bold),
                  _cardKv('Churn Mensile', '${(scenario.monthlyChurn * 100).toStringAsFixed(1)}%', regular, bold),
                  _cardKv('Utenti Anno 1', '${scenario.usersYear1}', regular, bold),
                  _cardKv('ARPU D2C', _eur.format(scenario.avgMonthlyPriceD2C), regular, bold),
                  _cardKv('CAC D2C', _eur.format(scenario.cacD2C), regular, bold),
                  _cardKv('Gross Margin D2C', '${(scenario.grossMarginD2C * 100).toStringAsFixed(0)}%', regular, bold),
                ],
              )),
              pw.SizedBox(width: 16),
              pw.Expanded(child: pw.Column(
                children: [
                  _cardKv('Contratti B2B/Anno', '${scenario.corporateContractsPerYear}', regular, bold),
                  _cardKv('Valore Contratto B2B', _eur.format(scenario.avgCorporateContractValue), regular, bold),
                  _cardKv('CAC B2B', _eur.format(scenario.cacB2B), regular, bold),
                  _cardKv('Gross Margin B2B', '${(scenario.grossMarginB2B * 100).toStringAsFixed(0)}%', regular, bold),
                  _cardKv('Costi Fissi/Mese', _eur.format(scenario.monthlyFixedCosts), regular, bold),
                ],
              )),
            ],
          ),

          // P&L Table
          if (projections.isNotEmpty) ...[
            pw.SizedBox(height: 10),
            pw.Container(
              decoration: pw.BoxDecoration(
                borderRadius: pw.BorderRadius.circular(6),
                border: pw.Border.all(color: accent, width: 0.5),
              ),
              child: pw.Column(children: [
                // Table header
                pw.Container(
                  color: accent,
                  padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: pw.Row(children: [
                    pw.SizedBox(width: 24, child: pw.Text('P/L', style: bold.copyWith(fontSize: 7, color: PdfColors.white))),
                    _tCell('Utenti', bold, header: true),
                    _tCell('Rev D2C', bold, header: true),
                    _tCell('Rev B2B', bold, header: true),
                    _tCell('Totale', bold, header: true),
                    _tCell('Costi', bold, header: true),
                    _tCell('EBITDA', bold, header: true),
                  ]),
                ),
                // Table rows
                ...projections.asMap().entries.map((entry) {
                  final i = entry.key;
                  final p = entry.value;
                  final isOdd = i.isOdd;
                  return pw.Container(
                    color: isOdd ? PdfColor.fromHex('#F0FAFA') : PdfColors.white,
                    padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    child: pw.Row(children: [
                      pw.SizedBox(width: 24, child: pw.Text('Y${p.year}', style: bold.copyWith(fontSize: 7, color: accent))),
                      _tCell(numFmt.format(p.endUsers), regular),
                      _tCell(_eur.format(p.revenueD2C), regular),
                      _tCell(_eur.format(p.revenueB2B), regular),
                      _tCell(_eur.format(p.totalRevenue), bold),
                      _tCell(_eur.format(p.opex + p.cogs), regular),
                      _tCell(_eur.format(p.ebitda), bold, negative: p.ebitda < 0),
                    ]),
                  );
                }),
              ]),
            ),
          ],
        ],
      ),
    );
  }

  /// Table cell helper for P&L
  static pw.Widget _tCell(String text, pw.TextStyle base, {bool header = false, bool negative = false}) {
    return pw.Expanded(
      child: pw.Text(
        text,
        style: base.copyWith(
          fontSize: 7,
          color: header ? PdfColors.white : (negative ? PdfColor.fromHex('#D32F2F') : _navy),
        ),
        textAlign: pw.TextAlign.right,
      ),
    );
  }

  /// Builds option cards for the 3 categories (only enabled options shown)
  static List<pw.Widget> _buildOptionsCards(
    SpecialOptions o,
    pw.TextStyle regular,
    pw.TextStyle bold,
  ) {
    final accent = PdfColor.fromHex('#E65100');

    // Collect enabled options per category
    final economiche = <pw.Widget>[];
    if (o.earlyBirdEnabled) economiche.add(_optionPill('Early Bird -${(o.earlyBirdDiscount * 100).toStringAsFixed(0)}%', regular, bold));
    if (o.proRataEnabled) economiche.add(_optionPill('Pro-Rata ${_eur.format(o.proRataTicket)}', regular, bold));
    if (o.revenueKickerEnabled) economiche.add(_optionPill('Revenue Kicker (ARR ${_eur.format(o.revenueKickerArrTarget)})', regular, bold));
    if (o.strategicBonusEnabled) economiche.add(_optionPill('Strategic Bonus ${(o.strategicBonusPercent * 100).toStringAsFixed(2)}%', regular, bold));
    if (o.coInvestmentEnabled) economiche.add(_optionPill('Co-Investment ${_eur.format(o.coInvestmentTicket)}', regular, bold));
    if (o.warrantEnabled) economiche.add(_optionPill('Warrant ${o.warrantPercent.toStringAsFixed(1)}% (${o.warrantWindowMonths}m)', regular, bold));
    if (o.nextRoundDiscountEnabled) economiche.add(_optionPill('Next Round Discount ${o.nextRoundDiscountPercent.toStringAsFixed(0)}%', regular, bold));

    final protezione = <pw.Widget>[];
    if (o.antiDilutionEnabled) protezione.add(_optionPill('Anti-Dilution (${o.antiDilutionType.replaceAll('_', ' ')})', regular, bold));
    if (o.lpParticipating) protezione.add(_optionPill('LP Partecipante', regular, bold));
    if (o.dragAlongEnabled) protezione.add(_optionPill('Drag-Along ${o.dragAlongThreshold.toStringAsFixed(0)}%', regular, bold));
    if (o.tagAlongEnabled) protezione.add(_optionPill('Tag-Along ${o.tagAlongThreshold.toStringAsFixed(0)}%', regular, bold));
    if (o.mfnEnabled) protezione.add(_optionPill('Most Favored Nation', regular, bold));
    if (o.payToPlayEnabled) protezione.add(_optionPill('Pay to Play', regular, bold));
    if (o.redemptionEnabled) protezione.add(_optionPill('Redemption Y${o.redemptionYears} @${(o.redemptionInterest * 100).toStringAsFixed(0)}%', regular, bold));
    if (o.keyManEnabled) protezione.add(_optionPill('Key Man', regular, bold));
    if (o.noShopEnabled) protezione.add(_optionPill('No-Shop ${o.noShopDays}gg', regular, bold));
    if (o.ipAssignmentEnabled) protezione.add(_optionPill('IP Assignment', regular, bold));
    if (o.founderLockUpEnabled) protezione.add(_optionPill('Founder Lock-Up ${o.founderLockUpYears}y', regular, bold));

    final governance = <pw.Widget>[];
    if (o.infoRightsEnabled) governance.add(_optionPill('Info Rights', regular, bold));
    if (o.boardObserverEnabled) governance.add(_optionPill('Board Observer', regular, bold));
    if (o.vestingEnabled) governance.add(_optionPill('Vesting ${o.vestingYears}y cliff ${o.vestingCliffMonths}m', regular, bold));
    if (o.rofrEnabled) governance.add(_optionPill('ROFR', regular, bold));
    if (o.conversionRightsEnabled) governance.add(_optionPill('Conversione ${o.conversionRatio.toStringAsFixed(1)}:1', regular, bold));
    if (o.protectiveProvisionsEnabled) governance.add(_optionPill('Protective Provisions', regular, bold));
    if (o.reservedMattersEnabled) governance.add(_optionPill('Reserved Matters', regular, bold));
    if (o.reportingEnabled) governance.add(_optionPill('Reporting', regular, bold));
    if (o.dnoInsuranceEnabled) governance.add(_optionPill('D&O Insurance', regular, bold));

    // Add custom conditions
    for (final c in o.customEconomiche) {
      economiche.add(_optionPill(c.name, regular, bold));
    }
    for (final c in o.customProtezione) {
      protezione.add(_optionPill(c.name, regular, bold));
    }
    for (final c in o.customGovernance) {
      governance.add(_optionPill(c.name, regular, bold));
    }

    if (economiche.isEmpty && protezione.isEmpty && governance.isEmpty) {
      return [];
    }

    final columns = <pw.Widget>[];
    if (economiche.isNotEmpty) {
      columns.add(pw.Expanded(child: _card(
        title: 'Economiche',
        accent: accent,
        regular: regular,
        bold: bold,
        children: [pw.Wrap(spacing: 4, runSpacing: 4, children: economiche)],
      )));
    }
    if (protezione.isNotEmpty) {
      if (columns.isNotEmpty) columns.add(pw.SizedBox(width: 12));
      columns.add(pw.Expanded(child: _card(
        title: 'Protezione',
        accent: accent,
        regular: regular,
        bold: bold,
        children: [pw.Wrap(spacing: 4, runSpacing: 4, children: protezione)],
      )));
    }
    if (governance.isNotEmpty) {
      if (columns.isNotEmpty) columns.add(pw.SizedBox(width: 12));
      columns.add(pw.Expanded(child: _card(
        title: 'Governance',
        accent: accent,
        regular: regular,
        bold: bold,
        children: [pw.Wrap(spacing: 4, runSpacing: 4, children: governance)],
      )));
    }

    return [
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: columns,
      ),
      pw.SizedBox(height: 12),
    ];
  }

  /// Small pill/chip for an option
  static pw.Widget _optionPill(String text, pw.TextStyle regular, pw.TextStyle bold) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#FFF3E0'),
        borderRadius: pw.BorderRadius.circular(4),
        border: pw.Border.all(color: PdfColor.fromHex('#E65100'), width: 0.5),
      ),
      child: pw.Text(text, style: bold.copyWith(
        fontSize: 7,
        color: PdfColor.fromHex('#E65100'),
      )),
    );
  }

  /// Key-value row inside a card
  static pw.Widget _cardKv(
    String k, String v,
    pw.TextStyle regular, pw.TextStyle bold, {
    bool highlight = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(children: [
        pw.Expanded(
          flex: 3,
          child: pw.Text(k, style: regular.copyWith(fontSize: 8, color: _grey)),
        ),
        pw.Expanded(
          flex: 2,
          child: pw.Text(
            v,
            style: bold.copyWith(
              fontSize: highlight ? 9.5 : 8.5,
              color: highlight ? _navy : _navyMid,
            ),
            textAlign: pw.TextAlign.right,
          ),
        ),
      ]),
    );
  }

  /// Thin divider inside a card
  static pw.Widget _cardDivider() {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Container(height: 0.5, color: PdfColor.fromHex('#E0E0E0')),
    );
  }

  /// Hero metric card (navy bg + gold value)
  static pw.Widget _heroMetric(String label, String val, pw.TextStyle regular, pw.TextStyle bold) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: pw.BoxDecoration(
          color: _navy,
          borderRadius: pw.BorderRadius.circular(6),
        ),
        child: pw.Column(children: [
          pw.Text(label, style: regular.copyWith(
            fontSize: 7,
            color: PdfColor.fromHex('#8899AA'),
            letterSpacing: 1.5,
          )),
          pw.SizedBox(height: 5),
          pw.Text(val, style: bold.copyWith(fontSize: 18, color: _gold)),
        ]),
      ),
    );
  }

  /// Footer bar with configurable branding
  static pw.Widget _footer(pw.TextStyle regular, pw.TextStyle bold, int page) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.fromLTRB(40, 10, 40, 12),
      decoration: pw.BoxDecoration(
        color: _cream,
        border: pw.Border(top: pw.BorderSide(color: _gold, width: 1.5)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Row(children: [
            pw.Text(brandName, style: bold.copyWith(
              fontSize: 7,
              color: _navy,
              letterSpacing: 1,
            )),
            pw.Text('  |  $brandWebsite', style: regular.copyWith(
              fontSize: 7,
              color: _grey,
            )),
          ]),
          pw.Text('$page / 2', style: regular.copyWith(
            fontSize: 7,
            color: _grey,
          )),
          pw.Text('Confidential', style: regular.copyWith(
            fontSize: 7,
            color: _grey,
          )),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════
  // TABLE HELPERS
  // ════════════════════════════════════════════

  static pw.Widget _projectionsTable(
    List<YearlyProjection> projections,
    pw.TextStyle regular,
    pw.TextStyle bold,
  ) {
    if (projections.isEmpty) {
      return pw.Text('Nessuna proiezione disponibile', style: regular.copyWith(
        fontSize: 9,
        color: _grey,
      ));
    }
    return pw.TableHelper.fromTextArray(
      headerStyle: bold.copyWith(fontSize: 8.5, color: PdfColors.white),
      cellStyle: regular.copyWith(fontSize: 8.5, color: _navy),
      headerDecoration: pw.BoxDecoration(color: _navy),
      oddRowDecoration: pw.BoxDecoration(color: _cream),
      headerAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerRight,
        2: pw.Alignment.centerRight,
        3: pw.Alignment.centerRight,
        4: pw.Alignment.centerRight,
      },
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerRight,
        2: pw.Alignment.centerRight,
        3: pw.Alignment.centerRight,
        4: pw.Alignment.centerRight,
      },
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      headers: ['Anno', 'Revenue', 'EBITDA', 'Margine', 'Gross Profit'],
      data: projections.map((p) => [
        'Y${p.year}',
        _eur.format(p.totalRevenue),
        _eur.format(p.ebitda),
        '${(p.totalRevenue > 0 ? p.ebitda / p.totalRevenue * 100 : 0).toStringAsFixed(1)}%',
        _eur.format(p.grossProfit),
      ]).toList(),
    );
  }

  static pw.Widget _capTable(
    List<CapTableStage> stages,
    pw.TextStyle regular,
    pw.TextStyle bold,
  ) {
    return pw.TableHelper.fromTextArray(
      headerStyle: bold.copyWith(fontSize: 8.5, color: PdfColors.white),
      cellStyle: regular.copyWith(fontSize: 8.5, color: _navy),
      headerDecoration: pw.BoxDecoration(color: _navyMid),
      oddRowDecoration: pw.BoxDecoration(color: _cream),
      headerAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerRight,
        2: pw.Alignment.centerRight,
        3: pw.Alignment.centerRight,
      },
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerRight,
        2: pw.Alignment.centerRight,
        3: pw.Alignment.centerRight,
      },
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      headers: ['Stage', 'Holding %', 'Investitori %', 'ESOP %'],
      data: stages.map((s) {
        final holding = s.percentFor('Holding') ?? 0;
        final esop = s.percentFor('ESOP') ?? 0;
        final investors = 100 - holding - esop;
        return [
          s.stageName,
          '${holding.toStringAsFixed(1)}%',
          '${investors.toStringAsFixed(1)}%',
          '${esop.toStringAsFixed(1)}%',
        ];
      }).toList(),
    );
  }

  static pw.Widget _exitTable(
    List<ExitValuation> valuations,
    pw.TextStyle regular,
    pw.TextStyle bold,
  ) {
    return pw.TableHelper.fromTextArray(
      headerStyle: bold.copyWith(fontSize: 8.5, color: PdfColors.white),
      cellStyle: regular.copyWith(fontSize: 8.5, color: _navy),
      headerDecoration: pw.BoxDecoration(color: _navyLight),
      oddRowDecoration: pw.BoxDecoration(color: _cream),
      headerAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerRight,
        2: pw.Alignment.centerRight,
        3: pw.Alignment.centerRight,
      },
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerRight,
        2: pw.Alignment.centerRight,
        3: pw.Alignment.centerRight,
      },
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      headers: ['Metodo', 'Valutazione', 'Multiplo', 'Base Metric'],
      data: valuations.map((v) => [
        v.method,
        _eur.format(v.value),
        '${v.multiple.toStringAsFixed(1)}x',
        _eur.format(v.baseMetric),
      ]).toList(),
    );
  }
}
