class CardComment {
  const CardComment({
    required this.id,
    required this.cardId,
    required this.authorId,
    required this.authorEmail,
    required this.body,
    required this.createdAt,
  });

  factory CardComment.fromRow(Map<String, dynamic> row) => CardComment(
        id: row['id'] as String,
        cardId: row['card_id'] as String,
        authorId: row['author_id'] as String,
        authorEmail: row['author_email'] as String,
        body: row['body'] as String,
        createdAt: DateTime.parse(row['created_at'] as String),
      );

  final String id;
  final String cardId;
  final String authorId;
  final String authorEmail;
  final String body;
  final DateTime createdAt;

  Map<String, dynamic> toInsertRow() => {
        'card_id': cardId,
        'author_id': authorId,
        'author_email': authorEmail,
        'body': body,
      };
}
