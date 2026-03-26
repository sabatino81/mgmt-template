class CardMeeting {
  const CardMeeting({
    required this.id,
    required this.cardId,
    required this.proposedBy,
    required this.proposedSlots,
    this.acceptedSlot,
    this.acceptedBy,
    this.meetingLink,
    this.preNotes,
    this.postNotes,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CardMeeting.fromRow(Map<String, dynamic> row) => CardMeeting(
        id: row['id'] as String,
        cardId: row['card_id'] as String,
        proposedBy: row['proposed_by'] as String,
        proposedSlots: (row['proposed_slots'] as List<dynamic>?)
                ?.cast<Map<String, dynamic>>() ??
            const [],
        acceptedSlot: row['accepted_slot'] as Map<String, dynamic>?,
        acceptedBy: row['accepted_by'] as String?,
        meetingLink: row['meeting_link'] as String?,
        preNotes: row['pre_notes'] as String?,
        postNotes: row['post_notes'] as String?,
        status: row['status'] as String,
        createdAt: DateTime.parse(row['created_at'] as String),
        updatedAt: DateTime.parse(row['updated_at'] as String),
      );

  final String id;
  final String cardId;
  final String proposedBy;
  final List<Map<String, dynamic>> proposedSlots;
  final Map<String, dynamic>? acceptedSlot;
  final String? acceptedBy;
  final String? meetingLink;
  final String? preNotes;
  final String? postNotes;
  final String status; // proposed, confirmed, completed, cancelled
  final DateTime createdAt;
  final DateTime updatedAt;
}
