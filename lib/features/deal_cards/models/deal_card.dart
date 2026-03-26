class DealCard {
  const DealCard({
    required this.id,
    required this.simulationId,
    required this.title,
    this.description,
    required this.authorId,
    required this.authorEmail,
    required this.configSnapshot,
    required this.status,
    this.reviewType,
    this.ticketAmount,
    this.structureType,
    this.preMoney,
    this.moicBase,
    this.irrBase,
    this.parentCardId,
    this.originMeetingDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DealCard.fromRow(Map<String, dynamic> row) => DealCard(
        id: row['id'] as String,
        simulationId: row['simulation_id'] as String,
        title: row['title'] as String,
        description: row['description'] as String?,
        authorId: row['author_id'] as String,
        authorEmail: row['author_email'] as String,
        configSnapshot: row['config_snapshot'] as Map<String, dynamic>? ?? const {},
        status: row['status'] as String,
        reviewType: row['review_type'] as String?,
        ticketAmount: (row['ticket_amount'] as num?)?.toDouble(),
        structureType: row['structure_type'] as String?,
        preMoney: (row['pre_money'] as num?)?.toDouble(),
        moicBase: (row['moic_base'] as num?)?.toDouble(),
        irrBase: (row['irr_base'] as num?)?.toDouble(),
        parentCardId: row['parent_card_id'] as String?,
        originMeetingDate: row['origin_meeting_date'] != null
            ? DateTime.parse(row['origin_meeting_date'] as String)
            : null,
        createdAt: DateTime.parse(row['created_at'] as String),
        updatedAt: DateTime.parse(row['updated_at'] as String),
      );

  final String id;
  final String simulationId;
  final String title;
  final String? description;
  final String authorId;
  final String authorEmail;
  final Map<String, dynamic> configSnapshot;
  final String status;
  final String? reviewType; // 'async' or 'with_meeting'
  final double? ticketAmount;
  final String? structureType;
  final double? preMoney;
  final double? moicBase;
  final double? irrBase;
  final String? parentCardId;
  final DateTime? originMeetingDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toInsertRow() => {
        'simulation_id': simulationId,
        'title': title,
        if (description != null) 'description': description,
        'author_id': authorId,
        'author_email': authorEmail,
        'config_snapshot': configSnapshot,
        'status': status,
        if (reviewType != null) 'review_type': reviewType,
        if (ticketAmount != null) 'ticket_amount': ticketAmount,
        if (structureType != null) 'structure_type': structureType,
        if (preMoney != null) 'pre_money': preMoney,
        if (moicBase != null) 'moic_base': moicBase,
        if (irrBase != null) 'irr_base': irrBase,
        if (parentCardId != null) 'parent_card_id': parentCardId,
      };
}

abstract final class CardStatus {
  static const draft = 'draft';
  static const reviewRequested = 'review_requested';
  static const inReview = 'in_review';
  static const feedbackSent = 'feedback_sent';
  static const accepted = 'accepted';
  static const rejected = 'rejected';
  static const archived = 'archived';

  static const ordered = [
    draft,
    reviewRequested,
    inReview,
    feedbackSent,
    accepted,
    rejected,
    archived,
  ];

  static const kanbanColumns = [
    draft,
    reviewRequested,
    inReview,
    feedbackSent,
  ];

  static const labels = {
    draft: 'Draft',
    reviewRequested: 'Revisione Richiesta',
    inReview: 'In Revisione',
    feedbackSent: 'Feedback Inviato',
    accepted: 'Confermata',
    rejected: 'Rifiutata',
    archived: 'Archiviata',
  };

  static const colors = {
    draft: 0xFF9E9E9E, // grey
    reviewRequested: 0xFFFF9800, // orange
    inReview: 0xFF2196F3, // blue
    feedbackSent: 0xFF9C27B0, // purple
    accepted: 0xFF4CAF50, // green
    rejected: 0xFFEF9A9A, // light red
    archived: 0xFF616161, // dark grey
  };
}
