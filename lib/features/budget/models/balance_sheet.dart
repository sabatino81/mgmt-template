/// Quarterly balance sheet snapshot.
class BalanceSheetSnapshot {
  const BalanceSheetSnapshot({
    this.id,
    required this.simulationId,
    required this.quarterEnd,
    required this.data,
    this.phase = 'post_round',
  });

  factory BalanceSheetSnapshot.fromRow(Map<String, dynamic> row) =>
      BalanceSheetSnapshot(
        id: row['id'] as String?,
        simulationId: row['simulation_id'] as String,
        quarterEnd: DateTime.parse(row['quarter_end'] as String),
        data: (row['data'] as Map<String, dynamic>?) ??
            const <String, dynamic>{},
        phase: row['phase'] as String? ?? 'post_round',
      );

  final String? id;
  final String simulationId;
  final DateTime quarterEnd;
  final Map<String, dynamic> data;
  final String phase;

  // --- Attivo ---
  double get immaterialiNette => _d('immateriali_nette');
  double get materialiNette => _d('materiali_nette');
  double get creditiClientiD2C => _d('crediti_clienti_d2c');
  double get creditiClientiB2B => _d('crediti_clienti_b2b');
  double get rimanenze => _d('rimanenze');
  double get creditiIva => _d('crediti_iva');
  double get rateiRiscontiAttivi => _d('ratei_risconti_attivi');
  double get disponibilitaLiquide => _d('disponibilita_liquide');
  double get altriCrediti => _d('altri_crediti');

  double get totaleImmobilizzazioni => immaterialiNette + materialiNette;
  double get totaleCircolante =>
      creditiClientiD2C +
      creditiClientiB2B +
      rimanenze +
      creditiIva +
      altriCrediti +
      rateiRiscontiAttivi +
      disponibilitaLiquide;
  double get totaleAttivo => totaleImmobilizzazioni + totaleCircolante;

  // --- Passivo ---
  double get capitaleSociale => _d('capitale_sociale');
  double get riservaSovrapprezzo => _d('riserva_sovrapprezzo');
  double get utilePerditaPrecedenti => _d('utile_perdita_precedenti');
  double get utilePerditaEsercizio => _d('utile_perdita_esercizio');
  double get fondoRischi => _d('fondo_rischi');
  double get fondoTfr => _d('fondo_tfr');
  double get debitiFornitori => _d('debiti_fornitori');
  double get debitiErario => _d('debiti_erario');
  double get debitoConvertibile => _d('debito_convertibile');
  double get altriDebiti => _d('altri_debiti');
  double get rateiRiscontiPassivi => _d('ratei_risconti_passivi');

  double get totalePatrimonioNetto =>
      capitaleSociale +
      riservaSovrapprezzo +
      utilePerditaPrecedenti +
      utilePerditaEsercizio;
  double get totaleFondi => fondoRischi + fondoTfr;
  double get totaleDebiti =>
      debitiFornitori +
      debitiErario +
      debitoConvertibile +
      altriDebiti;
  double get totalePassivo =>
      totalePatrimonioNetto +
      totaleFondi +
      totaleDebiti +
      rateiRiscontiPassivi;

  // --- Indicatori ---
  double get currentRatio =>
      totaleDebiti > 0 ? totaleCircolante / totaleDebiti : 0;
  double get quickRatio =>
      totaleDebiti > 0 ? (totaleCircolante - rimanenze) / totaleDebiti : 0;
  double get debtToEquity => totalePatrimonioNetto != 0
      ? totaleDebiti / totalePatrimonioNetto
      : 0;
  double get capitaleCircolanteNetto => totaleCircolante - totaleDebiti;
  bool get isBalanced => (totaleAttivo - totalePassivo).abs() < 0.01;

  double _d(String key) => (data[key] as num?)?.toDouble() ?? 0;

  Map<String, dynamic> toRow() => {
    'simulation_id': simulationId,
    'quarter_end': quarterEnd.toIso8601String().split('T').first,
    'data': data,
    'phase': phase,
  };
}
