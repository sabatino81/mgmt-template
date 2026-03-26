class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.channelId,
    required this.senderId,
    required this.senderEmail,
    required this.body,
    required this.createdAt,
  });

  factory ChatMessage.fromRow(Map<String, dynamic> row) => ChatMessage(
        id: row['id'] as String,
        channelId: row['channel_id'] as String,
        senderId: row['sender_id'] as String,
        senderEmail: row['sender_email'] as String,
        body: row['body'] as String,
        createdAt: DateTime.parse(row['created_at'] as String),
      );

  final String id;
  final String channelId;
  final String senderId;
  final String senderEmail;
  final String body;
  final DateTime createdAt;
}
