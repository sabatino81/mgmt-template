// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:html' as html;

import 'package:excel/excel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/features/budget/engine/budget_engine.dart';
import 'package:mgmt_template/features/budget/models/balance_sheet.dart';
import 'package:mgmt_template/features/budget/providers/budget_providers.dart';

/// Exports the Business Model page data as a multi-sheet Excel file.
///
/// This is a template class. Override the sheet-writing methods with your own
/// domain-specific pricing, revenue streams, cost structure, and unit economics.
class BusinessModelExcelExport {
  BusinessModelExcelExport._();

  // ── Style helpers ──

  static CellStyle _headerStyle(String hexColor) => CellStyle(
        bold: true,
        fontSize: 11,
        fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
        backgroundColorHex: ExcelColor.fromHexString(hexColor),
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
      );

  static CellStyle _titleStyle() => CellStyle(
        bold: true,
        fontSize: 14,
        fontColorHex: ExcelColor.fromHexString('#1B4332'),
      );

  // ── Public API ──

  static void export() {
    final excel = Excel.createExcel();

    _writeSummary(excel);

    // Remove default Sheet1
    excel.delete('Sheet1');

    // Trigger download
    final bytes = excel.encode();
    if (bytes == null) return;

    final blob = html.Blob(
      [bytes],
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );
    final url = html.Url.createObjectUrlFromBlob(blob);
    html.AnchorElement(href: url)
      ..setAttribute('download', 'BusinessModel_Export.xlsx')
      ..click();
    html.Url.revokeObjectUrl(url);
  }

  // ── Sheet: Summary ──
  // Override this method with your own domain-specific business model sheets.

  static void _writeSummary(Excel excel) {
    final s = excel['Summary'];
    var row = 0;

    // Title
    s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = TextCellValue('Business Model — Summary')
      ..cellStyle = _titleStyle();
    row += 2;

    // Instructions
    final hdr = _headerStyle('#2E7D32');
    _setRow(s, row, ['Section', 'Description'], hdr);
    row++;
    _setRow(s, row, ['Pricing', 'Add your product/service pricing tiers here']);
    row++;
    _setRow(s, row, ['Revenue Streams', 'Add your revenue stream breakdown here']);
    row++;
    _setRow(s, row, ['Cost Structure', 'Add your cost structure (COGS, OPEX) here']);
    row++;
    _setRow(s, row, ['Unit Economics', 'Add your unit economics (LTV, CAC, margins) here']);
    row++;
    _setRow(s, row, ['P&L Summary', 'Add your P&L summary here']);
    row++;
    _setRow(s, row, ['Marketing Mix', 'Add your marketing channels and CAC by channel here']);

    s.setColumnWidth(0, 25);
    s.setColumnWidth(1, 55);
  }

  // ── Utility ──

  static void _setRow(Sheet s, int row, List<String> values, [CellStyle? style]) {
    for (var c = 0; c < values.length; c++) {
      final cell = s.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: row));
      cell.value = TextCellValue(values[c]);
      if (style != null) cell.cellStyle = style;
    }
  }
}

/// Exports the Conto Economico (P&L) 18-month budget as Excel.
/// 1 file, 2 sheets: "CE Gestionale" and "CE Civilistico".
class CeExcelExport {
  CeExcelExport._();

  static final _eur = NumberFormat.currency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  static CellStyle _hdr([String bg = '#1565C0']) => CellStyle(
        bold: true,
        fontSize: 10,
        fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
        backgroundColorHex: ExcelColor.fromHexString(bg),
        horizontalAlign: HorizontalAlign.Center,
      );

  static CellStyle _label({bool bold = false}) => CellStyle(
        bold: bold,
        fontSize: 10,
        fontColorHex: ExcelColor.fromHexString('#333333'),
      );

  static CellStyle _num({String color = '#333333', bool bold = false}) =>
      CellStyle(
        bold: bold,
        fontSize: 10,
        fontColorHex: ExcelColor.fromHexString(color),
        horizontalAlign: HorizontalAlign.Right,
      );

  static CellStyle _section() => CellStyle(
        bold: true,
        fontSize: 10,
        fontColorHex: ExcelColor.fromHexString('#333333'),
        backgroundColorHex: ExcelColor.fromHexString('#E8E8E8'),
      );

  static CellStyle _totCol({String color = '#333333'}) => CellStyle(
        bold: true,
        fontSize: 10,
        fontColorHex: ExcelColor.fromHexString(color),
        backgroundColorHex: ExcelColor.fromHexString('#F0F0F0'),
        horizontalAlign: HorizontalAlign.Right,
      );

  // ── Helpers ──

  static List<DateTime> _months(List<_BE> entries) {
    final set = <DateTime>{};
    for (final e in entries) {
      set.add(DateTime(e.month.year, e.month.month));
    }
    return set.toList()..sort();
  }

  static double _sum(List<_BE> entries, String category, DateTime m) {
    return entries
        .where((e) =>
            e.category == category &&
            e.month.year == m.year &&
            e.month.month == m.month)
        .fold(0.0, (s, e) => s + e.budgetAmount);
  }

  static double _sumCats(List<_BE> entries, List<String> cats, DateTime m) {
    var t = 0.0;
    for (final c in cats) {
      t += _sum(entries, c, m);
    }
    return t;
  }

  static double _sumByCode(List<_BE> entries, String ceCode, DateTime m) {
    return entries
        .where((e) =>
            _ceCodes[e.category] == ceCode &&
            e.month.year == m.year &&
            e.month.month == m.month)
        .fold(0.0, (s, e) => s + e.budgetAmount);
  }

  static double _sumByCodes(List<_BE> entries, List<String> codes, DateTime m) {
    var t = 0.0;
    for (final c in codes) {
      t += _sumByCode(entries, c, m);
    }
    return t;
  }

  static void _writeHeader(Sheet s, int n) {
    final h = _hdr();
    s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0))
      ..value = TextCellValue('Voce')
      ..cellStyle = h;
    for (var i = 0; i < n; i++) {
      s.cell(CellIndex.indexByColumnRow(columnIndex: i + 1, rowIndex: 0))
        ..value = TextCellValue('M${i + 1}')
        ..cellStyle = h;
    }
    s.cell(CellIndex.indexByColumnRow(columnIndex: n + 1, rowIndex: 0))
      ..value = TextCellValue('Totale')
      ..cellStyle = h;
  }

  static int _writeDataRow(Sheet s, int row, String lbl, List<double> vals,
      {String color = '#333333', bool bold = false, bool isSection = false}) {
    if (isSection) {
      s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
        ..value = TextCellValue(lbl)
        ..cellStyle = _section();
      for (var i = 1; i <= vals.length + 1; i++) {
        s.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: row))
          ..value = TextCellValue('')
          ..cellStyle = _section();
      }
      return row + 1;
    }

    s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = TextCellValue(lbl)
      ..cellStyle = _label(bold: bold);

    var total = 0.0;
    for (var i = 0; i < vals.length; i++) {
      total += vals[i];
      final c = bold ? (vals[i] >= 0 ? '#2D6A4F' : '#C62828') : color;
      s.cell(CellIndex.indexByColumnRow(columnIndex: i + 1, rowIndex: row))
        ..value = TextCellValue(_eur.format(vals[i]))
        ..cellStyle = _num(color: c, bold: bold);
    }
    final tc = bold ? (total >= 0 ? '#2D6A4F' : '#C62828') : color;
    s.cell(
        CellIndex.indexByColumnRow(columnIndex: vals.length + 1, rowIndex: row))
      ..value = TextCellValue(_eur.format(total))
      ..cellStyle = _totCol(color: tc);
    return row + 1;
  }

  static void _setWidths(Sheet s, int n) {
    s.setColumnWidth(0, 42);
    for (var i = 1; i <= n + 1; i++) {
      s.setColumnWidth(i, 12);
    }
  }

  // ── Category constants (mirrored from BudgetCategory) ──

  static const _revCats = ['ricavi_d2c', 'ricavi_b2b', 'altri_ricavi'];
  static const _varCostCats = ['costo_prodotto', 'logistica_spedizioni'];
  static const _fixCostCats = [
    'sviluppo_tech',
    'marketing_acquisizione',
    'team_personale',
    'advisory_partnership',
    'legale_admin',
    'ammortamenti',
    'accantonamenti',
    'spese_generali',
  ];
  static const _allCostCats = [..._varCostCats, ..._fixCostCats];

  static const _catLabels = {
    'ricavi_d2c': 'Ricavi D2C',
    'ricavi_b2b': 'Ricavi B2B',
    'altri_ricavi': 'Altri Ricavi',
    'costo_prodotto': 'Costo del Prodotto (COGS)',
    'logistica_spedizioni': 'Logistica & Spedizioni',
    'sviluppo_tech': 'Sviluppo & Tech',
    'marketing_acquisizione': 'Marketing & Acquisizione',
    'team_personale': 'Team & Personale',
    'advisory_partnership': 'Advisory & Partnership',
    'legale_admin': 'Legale & Admin',
    'ammortamenti': 'Ammortamenti',
    'accantonamenti': 'Accantonamenti',
    'spese_generali': 'Spese Generali',
    'proventi_finanziari': 'Proventi Finanziari',
    'oneri_finanziari': 'Oneri Finanziari',
    'imposte': 'Imposte',
  };

  static const _ceCodes = {
    'ricavi_d2c': 'A1',
    'ricavi_b2b': 'A1',
    'altri_ricavi': 'A5',
    'costo_prodotto': 'B6',
    'logistica_spedizioni': 'B7',
    'sviluppo_tech': 'B7',
    'marketing_acquisizione': 'B7',
    'team_personale': 'B9',
    'advisory_partnership': 'B7',
    'legale_admin': 'B14',
    'ammortamenti': 'B10',
    'accantonamenti': 'B12',
    'spese_generali': 'B14',
    'proventi_finanziari': 'C15',
    'oneri_finanziari': 'C17',
    'imposte': '22',
  };

  static const _ceCodeLabels = {
    'A1': 'A.1) Ricavi delle vendite e delle prestazioni',
    'A5': 'A.5) Altri ricavi e proventi',
    'B6': 'B.6) Per materie prime, sussidiarie, di consumo e di merci',
    'B7': 'B.7) Per servizi',
    'B9': 'B.9) Per il personale',
    'B10': 'B.10) Ammortamenti e svalutazioni',
    'B12': 'B.12) Accantonamenti per rischi',
    'B14': 'B.14) Oneri diversi di gestione',
    'C15': 'C.15) Proventi da partecipazioni',
    'C17': 'C.17) Interessi e altri oneri finanziari',
    '22': '22) Imposte sul reddito',
  };

  // ── Public API ──

  static void export(List<_BE> entries) {
    if (entries.isEmpty) return;

    final excel = Excel.createExcel();
    final months = _months(entries);
    final n = months.length;

    _writeGestionale(excel, entries, months, n);
    _writeCivilistico(excel, entries, months, n);

    excel.delete('Sheet1');

    final bytes = excel.encode();
    if (bytes == null) return;

    final blob = html.Blob(
      [bytes],
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );
    final url = html.Url.createObjectUrlFromBlob(blob);
    html.AnchorElement(href: url)
      ..setAttribute('download', 'CE_Budget_Export.xlsx')
      ..click();
    html.Url.revokeObjectUrl(url);
  }

  // ── Sheet 1: Gestionale ──

  static void _writeGestionale(
      Excel excel, List<_BE> entries, List<DateTime> months, int n) {
    final s = excel['CE Gestionale'];
    _writeHeader(s, n);
    var row = 1;

    List<double> catVals(String cat) =>
        months.map((m) => _sum(entries, cat, m)).toList();
    List<double> catsVals(List<String> cats) =>
        months.map((m) => _sumCats(entries, cats, m)).toList();

    for (final cat in _revCats) {
      row = _writeDataRow(s, row, _catLabels[cat] ?? cat, catVals(cat),
          color: '#2D6A4F');
    }
    row = _writeDataRow(s, row, 'Totale Ricavi', catsVals(_revCats),
        color: '#2D6A4F', bold: true);

    for (final cat in _varCostCats) {
      row = _writeDataRow(s, row, _catLabels[cat] ?? cat, catVals(cat),
          color: '#C62828');
    }

    final gpVals = months
        .map((m) =>
            _sumCats(entries, _revCats, m) -
            _sumCats(entries, _varCostCats, m))
        .toList();
    row = _writeDataRow(s, row, 'Gross Profit', gpVals, bold: true);

    final gmVals = months.map((m) {
      final rev = _sumCats(entries, _revCats, m);
      final cogs = _sumCats(entries, _varCostCats, m);
      return rev > 0 ? (rev - cogs) / rev * 100 : 0.0;
    }).toList();
    row = _writeMarginRow(s, row, 'Margine Lordo %', gmVals, n);

    for (final cat in _fixCostCats) {
      row = _writeDataRow(s, row, _catLabels[cat] ?? cat, catVals(cat),
          color: '#C62828');
    }
    row = _writeDataRow(
        s, row, 'Totale Costi Op.', catsVals(_allCostCats),
        color: '#C62828', bold: true);

    final ebitdaVals = months
        .map((m) =>
            _sumCats(entries, _revCats, m) -
            _sumCats(entries, _allCostCats, m))
        .toList();
    row = _writeDataRow(s, row, 'EBITDA', ebitdaVals, bold: true);

    final emVals = months.map((m) {
      final rev = _sumCats(entries, _revCats, m);
      final costs = _sumCats(entries, _allCostCats, m);
      return rev > 0 ? (rev - costs) / rev * 100 : 0.0;
    }).toList();
    row = _writeMarginRow(s, row, 'EBITDA Margin %', emVals, n);

    row = _writeDataRow(s, row, 'Proventi Finanziari',
        catVals('proventi_finanziari'),
        color: '#2D6A4F');
    row = _writeDataRow(
        s, row, 'Oneri Finanziari', catVals('oneri_finanziari'),
        color: '#C62828');
    row = _writeDataRow(s, row, 'Imposte', catVals('imposte'),
        color: '#C62828');

    final niVals = months.map((m) {
      final rev = _sumCats(entries, _revCats, m);
      final costs = _sumCats(entries, _allCostCats, m);
      final fin = _sum(entries, 'proventi_finanziari', m) -
          _sum(entries, 'oneri_finanziari', m);
      final tax = _sum(entries, 'imposte', m);
      return rev - costs + fin - tax;
    }).toList();
    row = _writeDataRow(s, row, 'Risultato Netto', niVals, bold: true);

    final nmVals = months.map((m) {
      final rev = _sumCats(entries, _revCats, m);
      final costs = _sumCats(entries, _allCostCats, m);
      final fin = _sum(entries, 'proventi_finanziari', m) -
          _sum(entries, 'oneri_finanziari', m);
      final tax = _sum(entries, 'imposte', m);
      return rev > 0 ? (rev - costs + fin - tax) / rev * 100 : 0.0;
    }).toList();
    row = _writeMarginRow(s, row, 'Net Margin %', nmVals, n);

    _setWidths(s, n);
  }

  // ── Sheet 2: Civilistico ──

  static void _writeCivilistico(
      Excel excel, List<_BE> entries, List<DateTime> months, int n) {
    final s = excel['CE Civilistico'];
    _writeHeader(s, n);
    var row = 1;

    List<double> codeVals(String code) =>
        months.map((m) => _sumByCode(entries, code, m)).toList();
    List<double> codesVals(List<String> codes) =>
        months.map((m) => _sumByCodes(entries, codes, m)).toList();

    row = _writeDataRow(
        s, row, 'A) Valore della Produzione', [], isSection: true);
    for (final code in ['A1', 'A5']) {
      row = _writeDataRow(
          s, row, '  ${_ceCodeLabels[code] ?? code}', codeVals(code));
    }
    row = _writeDataRow(s, row, 'Totale A)', codesVals(['A1', 'A5']),
        color: '#2D6A4F', bold: true);

    row = _writeDataRow(
        s, row, 'B) Costi della Produzione', [], isSection: true);
    for (final code in ['B6', 'B7', 'B9', 'B10', 'B12', 'B14']) {
      row = _writeDataRow(
          s, row, '  ${_ceCodeLabels[code] ?? code}', codeVals(code),
          color: '#C62828');
    }
    final bCodes = ['B6', 'B7', 'B9', 'B10', 'B12', 'B14'];
    row = _writeDataRow(s, row, 'Totale B)', codesVals(bCodes),
        color: '#C62828', bold: true);

    final diffAbVals = months
        .map((m) =>
            _sumByCodes(entries, ['A1', 'A5'], m) -
            _sumByCodes(entries, bCodes, m))
        .toList();
    row = _writeDataRow(s, row, 'Differenza A - B', diffAbVals, bold: true);

    row = _writeDataRow(
        s, row, 'C) Proventi e Oneri Finanziari', [], isSection: true);
    for (final code in ['C15', 'C17']) {
      row = _writeDataRow(
          s, row, '  ${_ceCodeLabels[code] ?? code}', codeVals(code));
    }

    final raiVals = months.map((m) {
      final a = _sumByCodes(entries, ['A1', 'A5'], m);
      final b = _sumByCodes(entries, bCodes, m);
      final c = _sumByCode(entries, 'C15', m) -
          _sumByCode(entries, 'C17', m);
      return a - b + c;
    }).toList();
    row = _writeDataRow(s, row, 'Risultato Ante Imposte', raiVals,
        bold: true);

    row = _writeDataRow(
        s, row, '  ${_ceCodeLabels['22'] ?? '22'}', codeVals('22'),
        color: '#C62828');

    final rnVals = months.map((m) {
      final a = _sumByCodes(entries, ['A1', 'A5'], m);
      final b = _sumByCodes(entries, bCodes, m);
      final c = _sumByCode(entries, 'C15', m) -
          _sumByCode(entries, 'C17', m);
      final tax = _sumByCode(entries, '22', m);
      return a - b + c - tax;
    }).toList();
    row = _writeDataRow(s, row, '23) Risultato Netto', rnVals, bold: true);

    _setWidths(s, n);
  }

  // ── Margin % row ──

  static int _writeMarginRow(
      Sheet s, int row, String lbl, List<double> vals, int n) {
    s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = TextCellValue(lbl)
      ..cellStyle = CellStyle(
        italic: true,
        fontSize: 9,
        fontColorHex: ExcelColor.fromHexString('#888888'),
      );
    for (var i = 0; i < vals.length; i++) {
      final isGood = vals[i] > 0;
      s.cell(CellIndex.indexByColumnRow(columnIndex: i + 1, rowIndex: row))
        ..value = TextCellValue('${vals[i].toStringAsFixed(1)}%')
        ..cellStyle = CellStyle(
          italic: true,
          fontSize: 9,
          fontColorHex: ExcelColor.fromHexString(
              isGood ? '#2D6A4F' : '#C62828'),
          horizontalAlign: HorizontalAlign.Right,
        );
    }
    final avg = vals.isEmpty
        ? 0.0
        : vals.reduce((a, b) => a + b) / vals.length;
    s.cell(CellIndex.indexByColumnRow(columnIndex: n + 1, rowIndex: row))
      ..value = TextCellValue('${avg.toStringAsFixed(1)}%')
      ..cellStyle = CellStyle(
        italic: true,
        bold: true,
        fontSize: 9,
        fontColorHex: ExcelColor.fromHexString(
            avg > 0 ? '#2D6A4F' : '#C62828'),
        backgroundColorHex: ExcelColor.fromHexString('#F0F0F0'),
        horizontalAlign: HorizontalAlign.Right,
      );
    return row + 1;
  }
}

/// Exports the Cash Flow dashboard (Cash Flow + CE sheets) as Excel.
class CashFlowExcelExport {
  CashFlowExcelExport._();

  static final _eur = NumberFormat.currency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  static CellValue _dv(double? v) => v != null && v.isFinite
      ? DoubleCellValue(v.toDouble())
      : DoubleCellValue(0.0);

  static CellStyle _headerStyle() => CellStyle(
        bold: true,
        fontSize: 11,
        fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
        backgroundColorHex: ExcelColor.fromHexString('#1B4332'),
        horizontalAlign: HorizontalAlign.Center,
      );

  static CellStyle _totalStyle() => CellStyle(
        bold: true,
        fontSize: 10,
        fontColorHex: ExcelColor.fromHexString('#1B4332'),
        backgroundColorHex: ExcelColor.fromHexString('#E8F5E9'),
      );

  static void export(WidgetRef ref) {
    try {
      final companyId = ref.read(companyBudgetIdProvider);
      final pnls = ref.read(monthlyPnLProvider(companyId));
      final trajectory = ref.read(cashTrajectoryProvider(companyId));
      final configAsync = ref.read(budgetConfigProvider(companyId));
      final cashOverride = ref.read(initialCashOverrideProvider);
      final cashM0 = cashOverride ??
          configAsync.whenOrNull(data: (c) => c?.initialCash) ??
          400000.0;

      if (pnls.isEmpty && trajectory.isEmpty) return;

      final excel = Excel.createExcel();

      _writeCashFlow(excel, trajectory, cashM0);
      _writeCE(excel, pnls);

      excel.delete('Sheet1');

      for (final sheetName in excel.tables.keys) {
        final sheet = excel.tables[sheetName]!;
        for (final row in sheet.rows) {
          for (final cell in row) {
            if (cell == null) continue;
            final v = cell.value;
            if (v is DoubleCellValue) {
              final raw = (v as dynamic).value;
              if (raw == null) cell.value = DoubleCellValue(0.0);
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
        ..setAttribute('download', 'CashFlow_Export.xlsx')
        ..click();
      html.Url.revokeObjectUrl(url);
    } catch (e, st) {
      // ignore: avoid_print
      print('[CashFlow Excel Export Error] $e');
      print(st);
    }
  }

  static void _writeCashFlow(
      Excel excel, List<MonthlyCash> trajectory, double cashM0) {
    final s = excel['Cash Flow'];
    var row = 0;

    s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = TextCellValue('Cash Flow (18 Mesi)')
      ..cellStyle = CellStyle(bold: true, fontSize: 14);
    row++;
    s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row)).value =
        TextCellValue('Cassa Iniziale (M0): ${_eur.format(cashM0)}');
    row += 2;

    final headers = [
      'Voce',
      'M0',
      ...List.generate(trajectory.length, (i) => 'M${i + 1}'),
    ];
    for (var c = 0; c < headers.length; c++) {
      s.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: row))
        ..value = TextCellValue(headers[c])
        ..cellStyle = _headerStyle();
    }
    row++;

    _writeDataRow(
        s, row, 'Saldo Cassa', trajectory, (i) => trajectory[i].cashEnd,
        m0: cashM0);
    row++;
    _writeDataRow(s, row, 'Flusso Operativo', trajectory,
        (i) => trajectory[i].operatingBudget);
    row++;
    _writeDataRow(s, row, 'Investimenti', trajectory,
        (i) => trajectory[i].investingBudget);
    row++;
    _writeDataRow(s, row, 'Flusso Finanziario', trajectory,
        (i) => trajectory[i].financingBudget);
    row++;
    _writeDataRow(s, row, 'Variazione Netta', trajectory,
        (i) => trajectory[i].netChangeBudget);
    row++;

    row++;
    final cell0 =
        s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row));
    cell0.value = TextCellValue('CASSA FINALE');
    cell0.cellStyle = _totalStyle();
    s.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
      ..value = _dv(cashM0)
      ..cellStyle = _totalStyle();
    for (var i = 0; i < trajectory.length; i++) {
      s.cell(CellIndex.indexByColumnRow(columnIndex: i + 2, rowIndex: row))
        ..value = _dv(trajectory[i].cashEnd)
        ..cellStyle = _totalStyle();
    }

    s.setColumnWidth(0, 22);
  }

  static void _writeCE(Excel excel, List<MonthlyPnL> pnls) {
    if (pnls.isEmpty) return;
    final s = excel['Conto Economico'];
    var row = 0;

    s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = TextCellValue('Conto Economico Previsionale (18 Mesi)')
      ..cellStyle = CellStyle(bold: true, fontSize: 14);
    row += 2;

    s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = TextCellValue('Voce')
      ..cellStyle = _headerStyle();
    for (var m = 0; m < pnls.length; m++) {
      s.cell(CellIndex.indexByColumnRow(columnIndex: m + 1, rowIndex: row))
        ..value = TextCellValue('M${m + 1}')
        ..cellStyle = _headerStyle();
    }
    row++;

    final labels = ['Ricavi', 'COGS', 'Margine Lordo', 'OPEX', 'EBITDA'];
    final getters = <double Function(MonthlyPnL)>[
      (p) => p.revenueBudget,
      (p) => p.cogsBudget,
      (p) => p.grossProfitBudget,
      (p) => p.opexBudget,
      (p) => p.ebitdaBudget,
    ];

    for (var li = 0; li < labels.length; li++) {
      final isTotal = li == 2 || li == 4;
      final c0 =
          s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row));
      c0.value = TextCellValue(labels[li]);
      if (isTotal) c0.cellStyle = _totalStyle();
      for (var m = 0; m < pnls.length; m++) {
        final cell = s.cell(
            CellIndex.indexByColumnRow(columnIndex: m + 1, rowIndex: row));
        cell.value = _dv(getters[li](pnls[m]));
        if (isTotal) cell.cellStyle = _totalStyle();
      }
      row++;
    }

    s.setColumnWidth(0, 22);
  }

  static void _writeDataRow(Sheet s, int row, String label,
      List<MonthlyCash> trajectory, double Function(int) getter,
      {double? m0}) {
    s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row)).value =
        TextCellValue(label);
    if (m0 != null) {
      s.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row)).value =
          _dv(m0);
    }
    for (var i = 0; i < trajectory.length; i++) {
      s.cell(
              CellIndex.indexByColumnRow(columnIndex: i + 2, rowIndex: row))
          .value = _dv(getter(i));
    }
  }
}

/// Exports the Stato Patrimoniale (Balance Sheet) as Excel.
class SpExcelExport {
  SpExcelExport._();

  static final _eur = NumberFormat.currency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  static CellValue _dv(double? v) => v != null && v.isFinite
      ? DoubleCellValue(v.toDouble())
      : DoubleCellValue(0.0);

  static CellStyle _headerStyle() => CellStyle(
        bold: true,
        fontSize: 11,
        fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
        backgroundColorHex: ExcelColor.fromHexString('#1B4332'),
        horizontalAlign: HorizontalAlign.Center,
      );

  static CellStyle _sectionStyle() => CellStyle(
        bold: true,
        fontSize: 10,
        fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
        backgroundColorHex: ExcelColor.fromHexString('#455A64'),
      );

  static CellStyle _subSectionStyle() => CellStyle(
        bold: true,
        fontSize: 10,
        fontColorHex: ExcelColor.fromHexString('#333333'),
        backgroundColorHex: ExcelColor.fromHexString('#F5F5F5'),
      );

  static CellStyle _totalStyle([String color = '#1B4332']) => CellStyle(
        bold: true,
        fontSize: 10,
        fontColorHex: ExcelColor.fromHexString(color),
        backgroundColorHex: ExcelColor.fromHexString('#E8F5E9'),
      );

  static CellStyle _indicatorGood() => CellStyle(
        bold: true,
        fontSize: 10,
        fontColorHex: ExcelColor.fromHexString('#2D6A4F'),
      );

  static CellStyle _indicatorBad() => CellStyle(
        bold: true,
        fontSize: 10,
        fontColorHex: ExcelColor.fromHexString('#C62828'),
      );

  static void export(WidgetRef ref) {
    try {
      final companyId = ref.read(companyBudgetIdProvider);
      final bsAsync = ref.read(balanceSheetsProvider(companyId));
      final snapshots = bsAsync.whenOrNull(data: (d) => d);
      if (snapshots == null || snapshots.isEmpty) return;

      final excel = Excel.createExcel();

      _writeBalanceSheet(excel, snapshots);
      _writeIndicators(excel, snapshots);

      excel.delete('Sheet1');

      for (final sheetName in excel.tables.keys) {
        final sheet = excel.tables[sheetName]!;
        for (final row in sheet.rows) {
          for (final cell in row) {
            if (cell == null) continue;
            final v = cell.value;
            if (v is DoubleCellValue) {
              final raw = (v as dynamic).value;
              if (raw == null) cell.value = DoubleCellValue(0.0);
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
        ..setAttribute('download', 'BalanceSheet_Export.xlsx')
        ..click();
      html.Url.revokeObjectUrl(url);
    } catch (e, st) {
      // ignore: avoid_print
      print('[SP Excel Export Error] $e');
      print(st);
    }
  }

  static void _writeBalanceSheet(
      Excel excel, List<BalanceSheetSnapshot> snapshots) {
    final s = excel['Stato Patrimoniale'];
    var row = 0;

    s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = TextCellValue('Stato Patrimoniale')
      ..cellStyle = CellStyle(bold: true, fontSize: 14);
    row += 2;

    final hdr = _headerStyle();
    s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = TextCellValue('Voce')
      ..cellStyle = hdr;
    for (var i = 0; i < snapshots.length; i++) {
      s.cell(CellIndex.indexByColumnRow(columnIndex: i + 1, rowIndex: row))
        ..value = TextCellValue('Q${i + 1}')
        ..cellStyle = hdr;
    }
    row++;

    row = _writeSectionLabel(s, row, 'ATTIVO', snapshots.length);
    row = _writeSubLabel(s, row, 'Immobilizzazioni', snapshots.length);
    row = _writeRow(s, row, 'Software capitalizzato (netto)', snapshots,
        (bs) => bs.immaterialiNette);
    row = _writeRow(s, row, 'Immobilizzazioni materiali', snapshots,
        (bs) => bs.materialiNette);
    row = _writeTotalRow(s, row, 'Totale Immobilizzazioni', snapshots,
        (bs) => bs.totaleImmobilizzazioni);

    row = _writeSubLabel(s, row, 'Attivo Circolante', snapshots.length);
    row = _writeRow(s, row, 'Crediti clienti D2C', snapshots,
        (bs) => bs.creditiClientiD2C);
    row = _writeRow(s, row, 'Crediti clienti B2B', snapshots,
        (bs) => bs.creditiClientiB2B);
    row = _writeRow(s, row, 'Rimanenze', snapshots, (bs) => bs.rimanenze);
    row = _writeRow(s, row, 'Crediti IVA', snapshots, (bs) => bs.creditiIva);
    row = _writeRow(
        s, row, 'Altri Crediti', snapshots, (bs) => bs.altriCrediti);
    row = _writeRow(s, row, 'Ratei e Risconti Attivi', snapshots,
        (bs) => bs.rateiRiscontiAttivi);
    row = _writeRow(s, row, 'Disponibilit\u00E0 Liquide', snapshots,
        (bs) => bs.disponibilitaLiquide);
    row = _writeTotalRow(s, row, 'Totale Circolante', snapshots,
        (bs) => bs.totaleCircolante);
    row = _writeTotalRow(s, row, 'TOTALE ATTIVO', snapshots,
        (bs) => bs.totaleAttivo,
        color: '#1B5E20');

    row++;
    row = _writeSectionLabel(s, row, 'PASSIVO', snapshots.length);
    row = _writeSubLabel(s, row, 'Patrimonio Netto', snapshots.length);
    row = _writeRow(s, row, 'Capitale Sociale', snapshots,
        (bs) => bs.capitaleSociale);
    row = _writeRow(s, row, 'Riserva Sovrapprezzo', snapshots,
        (bs) => bs.riservaSovrapprezzo);
    row = _writeRow(s, row, 'Utile/Perdita Precedenti', snapshots,
        (bs) => bs.utilePerditaPrecedenti);
    row = _writeRow(s, row, 'Utile/Perdita Esercizio', snapshots,
        (bs) => bs.utilePerditaEsercizio);
    row = _writeTotalRow(s, row, 'Totale PN', snapshots,
        (bs) => bs.totalePatrimonioNetto);

    row = _writeSubLabel(s, row, 'Fondi', snapshots.length);
    row = _writeRow(s, row, 'Fondo Rischi', snapshots, (bs) => bs.fondoRischi);
    row = _writeRow(s, row, 'Fondo TFR', snapshots, (bs) => bs.fondoTfr);
    row = _writeTotalRow(
        s, row, 'Totale Fondi', snapshots, (bs) => bs.totaleFondi);

    row = _writeSubLabel(s, row, 'Debiti', snapshots.length);
    row = _writeRow(s, row, 'Debiti Fornitori', snapshots,
        (bs) => bs.debitiFornitori);
    row = _writeRow(
        s, row, 'Debiti Erario', snapshots, (bs) => bs.debitiErario);
    row = _writeRow(s, row, 'Convertibile/SAFE', snapshots,
        (bs) => bs.debitoConvertibile);
    row = _writeRow(
        s, row, 'Altri Debiti', snapshots, (bs) => bs.altriDebiti);
    row = _writeTotalRow(s, row, 'Totale Debiti', snapshots,
        (bs) => bs.totaleDebiti,
        color: '#C62828');

    row = _writeRow(s, row, 'Ratei e Risconti Passivi', snapshots,
        (bs) => bs.rateiRiscontiPassivi);
    row = _writeTotalRow(s, row, 'TOTALE PASSIVO', snapshots,
        (bs) => bs.totalePassivo,
        color: '#1B5E20');

    row++;
    s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row)).value =
        TextCellValue('Quadratura (A - P)');
    for (var i = 0; i < snapshots.length; i++) {
      final diff = snapshots[i].totaleAttivo - snapshots[i].totalePassivo;
      final cell = s.cell(
          CellIndex.indexByColumnRow(columnIndex: i + 1, rowIndex: row));
      cell.value = snapshots[i].isBalanced
          ? TextCellValue('OK')
          : TextCellValue(_eur.format(diff));
      cell.cellStyle = snapshots[i].isBalanced
          ? _indicatorGood()
          : _indicatorBad();
    }

    s.setColumnWidth(0, 32);
    for (var i = 1; i <= snapshots.length; i++) {
      s.setColumnWidth(i, 16);
    }
  }

  static void _writeIndicators(
      Excel excel, List<BalanceSheetSnapshot> snapshots) {
    final s = excel['Indicatori'];
    var row = 0;

    s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = TextCellValue('Indicatori Patrimoniali')
      ..cellStyle = CellStyle(bold: true, fontSize: 14);
    row += 2;

    final hdr = _headerStyle();
    s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = TextCellValue('Indicatore')
      ..cellStyle = hdr;
    s.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
      ..value = TextCellValue('Target')
      ..cellStyle = hdr;
    for (var i = 0; i < snapshots.length; i++) {
      s.cell(CellIndex.indexByColumnRow(columnIndex: i + 2, rowIndex: row))
        ..value = TextCellValue('Q${i + 1}')
        ..cellStyle = hdr;
    }
    row++;

    final indicators = <(String, String, double Function(BalanceSheetSnapshot), bool Function(double))>[
      ('Current Ratio', '> 1.0', (bs) => bs.currentRatio, (v) => v >= 1.0),
      ('Quick Ratio', '> 0.8', (bs) => bs.quickRatio, (v) => v >= 0.8),
      ('Debt / Equity', '< 2.0', (bs) => bs.debtToEquity, (v) => v <= 2.0),
      ('Capitale Circolante Netto', '> 0', (bs) => bs.capitaleCircolanteNetto, (v) => v > 0),
    ];

    for (final ind in indicators) {
      s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
        .value = TextCellValue(ind.$1);
      s.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
        .value = TextCellValue(ind.$2);
      for (var i = 0; i < snapshots.length; i++) {
        final val = ind.$3(snapshots[i]);
        final good = ind.$4(val);
        final cell = s.cell(
            CellIndex.indexByColumnRow(columnIndex: i + 2, rowIndex: row));
        cell.value = ind.$1.contains('Capitale')
            ? TextCellValue(_eur.format(val))
            : TextCellValue(val.toStringAsFixed(2));
        cell.cellStyle = good ? _indicatorGood() : _indicatorBad();
      }
      row++;
    }

    s.setColumnWidth(0, 30);
    s.setColumnWidth(1, 10);
    for (var i = 2; i <= snapshots.length + 1; i++) {
      s.setColumnWidth(i, 16);
    }
  }

  static int _writeSectionLabel(Sheet s, int row, String label, int cols) {
    final style = _sectionStyle();
    s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = TextCellValue(label)
      ..cellStyle = style;
    for (var i = 1; i <= cols; i++) {
      s.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: row))
        ..value = TextCellValue('')
        ..cellStyle = style;
    }
    return row + 1;
  }

  static int _writeSubLabel(Sheet s, int row, String label, int cols) {
    final style = _subSectionStyle();
    s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = TextCellValue('  $label')
      ..cellStyle = style;
    for (var i = 1; i <= cols; i++) {
      s.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: row))
        ..value = TextCellValue('')
        ..cellStyle = style;
    }
    return row + 1;
  }

  static int _writeRow(Sheet s, int row, String label,
      List<BalanceSheetSnapshot> snapshots,
      double Function(BalanceSheetSnapshot) getter) {
    s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row)).value =
        TextCellValue('    $label');
    for (var i = 0; i < snapshots.length; i++) {
      s.cell(CellIndex.indexByColumnRow(columnIndex: i + 1, rowIndex: row))
          .value = _dv(getter(snapshots[i]));
    }
    return row + 1;
  }

  static int _writeTotalRow(Sheet s, int row, String label,
      List<BalanceSheetSnapshot> snapshots,
      double Function(BalanceSheetSnapshot) getter,
      {String color = '#1B4332'}) {
    final style = _totalStyle(color);
    s.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
      ..value = TextCellValue(label)
      ..cellStyle = style;
    for (var i = 0; i < snapshots.length; i++) {
      s.cell(CellIndex.indexByColumnRow(columnIndex: i + 1, rowIndex: row))
        ..value = _dv(getter(snapshots[i]))
        ..cellStyle = style;
    }
    return row + 1;
  }
}

/// Alias to avoid importing budget_entry.dart into this service file.
typedef _BE = ({
  DateTime month,
  String category,
  String? subcategory,
  double budgetAmount,
});
