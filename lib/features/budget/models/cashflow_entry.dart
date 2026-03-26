/// A single cash flow line item for one month.
class CashFlowEntry {
  const CashFlowEntry({
    this.id,
    required this.simulationId,
    required this.month,
    required this.section,
    required this.lineItem,
    this.budgetAmount = 0,
    this.actualAmount,
    this.phase = 'post_round',
  });

  factory CashFlowEntry.fromRow(Map<String, dynamic> row) => CashFlowEntry(
    id: row['id'] as String?,
    simulationId: row['simulation_id'] as String,
    month: DateTime.parse(row['month'] as String),
    section: row['section'] as String,
    lineItem: row['line_item'] as String,
    budgetAmount: (row['budget_amount'] as num?)?.toDouble() ?? 0,
    actualAmount: (row['actual_amount'] as num?)?.toDouble(),
    phase: row['phase'] as String? ?? 'post_round',
  );

  final String? id;
  final String simulationId;
  final DateTime month;
  final String section;
  final String lineItem;
  final double budgetAmount;
  final double? actualAmount;
  final String phase;

  bool get hasActual => actualAmount != null;
  double get variance => hasActual ? actualAmount! - budgetAmount : 0;

  Map<String, dynamic> toRow() => {
    'simulation_id': simulationId,
    'month': '${month.year}-${month.month.toString().padLeft(2, '0')}-01',
    'section': section,
    'line_item': lineItem,
    'budget_amount': budgetAmount,
    if (actualAmount != null) 'actual_amount': actualAmount,
    'phase': phase,
  };

  CashFlowEntry copyWith({double? budgetAmount, double? actualAmount}) =>
      CashFlowEntry(
        id: id,
        simulationId: simulationId,
        month: month,
        section: section,
        lineItem: lineItem,
        budgetAmount: budgetAmount ?? this.budgetAmount,
        actualAmount: actualAmount ?? this.actualAmount,
        phase: phase,
      );
}

/// Cash flow sections.
abstract final class CfSection {
  static const operating = 'operating';
  static const investing = 'investing';
  static const financing = 'financing';

  static const labels = {
    operating: 'Flussi da Attivita\u0300 Operativa',
    investing: 'Flussi da Attivita\u0300 di Investimento',
    financing: 'Flussi da Attivita\u0300 di Finanziamento',
  };
}

/// Standard cash flow line items.
abstract final class CfLineItem {
  // Operating
  static const risultatoNetto = 'risultato_netto';
  static const ammortamenti = 'ammortamenti';
  static const accantonamentoTfr = 'accantonamento_tfr';
  static const varCrediti = 'var_crediti';
  static const varDebiti = 'var_debiti';
  static const varRimanenze = 'var_rimanenze';

  // Investing
  static const investSoftware = 'invest_software';
  static const investMarchi = 'invest_marchi';
  static const investAttrezzature = 'invest_attrezzature';

  // Financing
  static const incassoEquity = 'incasso_equity';
  static const incassoConvertibile = 'incasso_convertibile';
  static const incassoSeed = 'incasso_seed';

  static const operatingItems = [
    risultatoNetto,
    ammortamenti,
    accantonamentoTfr,
    varCrediti,
    varDebiti,
    varRimanenze,
  ];

  static const investingItems = [
    investSoftware,
    investMarchi,
    investAttrezzature,
  ];

  static const financingItems = [
    incassoEquity,
    incassoConvertibile,
    incassoSeed,
  ];

  static const labels = {
    risultatoNetto: 'Risultato Netto',
    ammortamenti: '+ Ammortamenti',
    accantonamentoTfr: '+ Accantonamento TFR',
    varCrediti: '\u0394 Crediti Clienti',
    varDebiti: '\u0394 Debiti Fornitori',
    varRimanenze: '\u0394 Rimanenze',
    investSoftware: 'Investimenti Software',
    investMarchi: 'Registrazione Marchi/Brevetti',
    investAttrezzature: 'Acquisto Attrezzature',
    incassoEquity: 'Incasso Equity Pre-Seed',
    incassoConvertibile: 'Incasso Convertibile/SAFE',
    incassoSeed: 'Incasso Seed Round',
  };
}
