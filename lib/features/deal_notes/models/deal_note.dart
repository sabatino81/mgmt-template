class DealNote {
  const DealNote({
    required this.id,
    required this.simulationId,
    required this.authorId,
    required this.authorEmail,
    this.authorName,
    required this.title,
    this.body,
    this.sectionKey,
    required this.status,
    this.waitingFor,
    required this.visibility,
    required this.priority,
    required this.tags,
    this.sourceMessageId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DealNote.fromRow(Map<String, dynamic> row) => DealNote(
        id: row['id'] as String,
        simulationId: row['simulation_id'] as String,
        authorId: row['author_id'] as String,
        authorEmail: row['author_email'] as String,
        authorName: row['author_name'] as String?,
        title: row['title'] as String,
        body: row['body'] as String?,
        sectionKey: row['section_key'] as String?,
        status: row['status'] as String,
        waitingFor: row['waiting_for'] as String?,
        visibility: row['visibility'] as String,
        priority: row['priority'] as String,
        tags: (row['tags'] as List<dynamic>?)?.cast<String>() ?? const [],
        sourceMessageId: row['source_message_id'] as String?,
        createdAt: DateTime.parse(row['created_at'] as String),
        updatedAt: DateTime.parse(row['updated_at'] as String),
      );

  final String id;
  final String simulationId;
  final String authorId;
  final String authorEmail;
  final String? authorName;
  final String title;
  final String? body;
  final String? sectionKey;
  final String status; // open, in_progress, waiting, resolved, archived, blocking
  final String? waitingFor; // 'us' or 'them'
  final String visibility; // internal, shared_investor, shared_advisor, all
  final String priority; // urgent, important, normal, low
  final List<String> tags;
  final String? sourceMessageId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toInsertRow() => {
        'simulation_id': simulationId,
        'author_id': authorId,
        'author_email': authorEmail,
        if (authorName != null) 'author_name': authorName,
        'title': title,
        if (body != null) 'body': body,
        if (sectionKey != null) 'section_key': sectionKey,
        'status': status,
        if (waitingFor != null) 'waiting_for': waitingFor,
        'visibility': visibility,
        'priority': priority,
        'tags': tags,
        if (sourceMessageId != null) 'source_message_id': sourceMessageId,
      };

  DealNote copyWith({
    String? title,
    String? body,
    String? sectionKey,
    String? status,
    String? waitingFor,
    String? visibility,
    String? priority,
    List<String>? tags,
  }) =>
      DealNote(
        id: id,
        simulationId: simulationId,
        authorId: authorId,
        authorEmail: authorEmail,
        authorName: authorName,
        title: title ?? this.title,
        body: body ?? this.body,
        sectionKey: sectionKey ?? this.sectionKey,
        status: status ?? this.status,
        waitingFor: waitingFor ?? this.waitingFor,
        visibility: visibility ?? this.visibility,
        priority: priority ?? this.priority,
        tags: tags ?? this.tags,
        sourceMessageId: sourceMessageId,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}

/// Pre-defined tag categories.
abstract final class NoteTags {
  static const category = [
    'Legale',
    'Finanziario',
    'Operativo',
    'Tecnico',
    'Commerciale',
    'ESG',
    'Governance',
  ];

  static const priority = ['Urgente', 'Importante', 'Normale', 'Bassa'];

  static const type = [
    'Domanda',
    'Richiesta Documento',
    'Decisione da Prendere',
    'Feedback',
    'Proposta di Modifica',
    'Informazione',
    'Todo Interno',
  ];

  static const dealPhase = [
    'Due Diligence',
    'Negoziazione',
    'Term Sheet',
    'Closing',
    'Post-Closing',
  ];

  static const all = [...category, ...type, ...dealPhase];
}

/// Note statuses with display info.
abstract final class NoteStatus {
  static const open = 'open';
  static const inProgress = 'in_progress';
  static const waiting = 'waiting';
  static const resolved = 'resolved';
  static const archived = 'archived';
  static const blocking = 'blocking';

  static const ordered = [open, inProgress, waiting, blocking, resolved, archived];

  static const labels = {
    open: 'Aperta',
    inProgress: 'In Lavorazione',
    waiting: 'In Attesa',
    resolved: 'Risolta',
    archived: 'Archiviata',
    blocking: 'Bloccante',
  };
}

abstract final class NoteVisibility {
  static const internal = 'internal';
  static const sharedInvestor = 'shared_investor';
  static const sharedAdvisor = 'shared_advisor';
  static const all = 'all';

  static const labels = {
    internal: 'Interna (Solo Team)',
    sharedInvestor: 'Condivisa con Investitore',
    sharedAdvisor: 'Condivisa con Advisor',
    all: 'Visibile a Tutti',
  };
}
