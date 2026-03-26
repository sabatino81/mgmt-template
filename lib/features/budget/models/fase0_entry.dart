/// A single founder expense from Fase 0 (pre-investment).
class Fase0Entry {
  const Fase0Entry({
    this.id,
    required this.simulationId,
    required this.category,
    required this.description,
    required this.amount,
    this.sortOrder = 0,
  });

  factory Fase0Entry.fromRow(Map<String, dynamic> row) => Fase0Entry(
        id: row['id'] as String?,
        simulationId: row['simulation_id'] as String,
        category: row['category'] as String,
        description: row['description'] as String,
        amount: (row['amount'] as num).toDouble(),
        sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
      );

  final String? id;
  final String simulationId;
  final String category;
  final String description;
  final double amount;
  final int sortOrder;

  Map<String, dynamic> toRow() => {
        'simulation_id': simulationId,
        'category': category,
        'description': description,
        'amount': amount,
        'sort_order': sortOrder,
      };
}

abstract final class Fase0Category {
  static const sviluppo = 'sviluppo';
  static const design = 'design';
  static const legale = 'legale';
  static const contenuti = 'contenuti';
  static const test = 'test';
  static const infra = 'infra';

  static const labels = {
    sviluppo: 'Sviluppo & Tech',
    design: 'Design & Branding',
    legale: 'Legale & Societario',
    contenuti: 'Contenuti & Comunicazione',
    test: 'Test & Prototipi',
    infra: 'Infrastruttura',
  };
}
