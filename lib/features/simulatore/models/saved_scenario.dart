import 'package:flutter/widgets.dart';

class SavedScenario {
  SavedScenario({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    required this.data,
    this.moicSummary,
    this.irrSummary,
    this.status = 'draft',
    this.collaborators = const [],
    this.invitedEmails = const [],
    this.investorName,
  });

  factory SavedScenario.fromRow(Map<String, dynamic> row) => SavedScenario(
    id: row['id'] as String,
    userId: row['user_id'] as String,
    userEmail: row['user_email'] as String? ?? '',
    name: row['name'] as String,
    createdAt: DateTime.parse(row['created_at'] as String),
    updatedAt: DateTime.parse(row['updated_at'] as String),
    data: row['data'] as Map<String, dynamic>,
    moicSummary: (row['moic_summary'] as num?)?.toDouble(),
    irrSummary: (row['irr_summary'] as num?)?.toDouble(),
    status: row['status'] as String? ?? 'draft',
    collaborators: _parseList(row['collaborators']),
    invitedEmails: _parseList(row['invited_emails']),
    investorName: row['investor_name'] as String?,
  );

  static List<String> _parseList(dynamic v) {
    if (v == null) return [];
    if (v is List) return v.map((e) => e.toString()).toList();
    return [];
  }

  final String id;
  final String userId;
  final String userEmail;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic> data;
  final double? moicSummary;
  final double? irrSummary;
  final String status;
  final List<String> collaborators;
  final List<String> invitedEmails;

  /// Investor name associated with this deal (optional).
  final String? investorName;

  /// Total people working on this deal (excluding owner).
  int get teamCount => collaborators.length + invitedEmails.length;
}

/// Status constants for trattativa lifecycle.
abstract class TrattativaStatus {
  static const draft = 'draft';
  static const proposed = 'proposed';
  static const evaluating = 'evaluating';
  static const revision = 'revision';
  static const accepted = 'accepted';
  static const rejected = 'rejected';

  static const all = [draft, proposed, evaluating, revision];

  static String label(String status) => switch (status) {
    draft => 'Bozza',
    proposed => 'Proposta',
    evaluating => 'In Valutazione',
    revision => 'In Revisione',
    accepted => 'Accettata',
    rejected => 'Rifiutata',
    _ => status,
  };

  static IconData icon(String status) => switch (status) {
    draft => const IconData(0xe3c9, fontFamily: 'MaterialIcons'),       // edit_note
    proposed => const IconData(0xe571, fontFamily: 'MaterialIcons'),     // send
    evaluating => const IconData(0xe8b5, fontFamily: 'MaterialIcons'),   // search
    revision => const IconData(0xe8d2, fontFamily: 'MaterialIcons'),     // rate_review
    accepted => const IconData(0xe86c, fontFamily: 'MaterialIcons'),     // check_circle
    rejected => const IconData(0xe14c, fontFamily: 'MaterialIcons'),     // cancel
    _ => const IconData(0xe88e, fontFamily: 'MaterialIcons'),            // help
  };

  static Color color(String status) => switch (status) {
    draft => const Color(0xFF9E9E9E),
    proposed => const Color(0xFFFF9800),
    evaluating => const Color(0xFF2196F3),
    revision => const Color(0xFF9C27B0),
    accepted => const Color(0xFF4CAF50),
    rejected => const Color(0xFFF44336),
    _ => const Color(0xFF9E9E9E),
  };
}
