class ChatChannel {
  const ChatChannel({
    required this.id,
    required this.simulationId,
    required this.sectionKey,
    required this.displayName,
    required this.createdAt,
  });

  factory ChatChannel.fromRow(Map<String, dynamic> row) => ChatChannel(
        id: row['id'] as String,
        simulationId: row['simulation_id'] as String,
        sectionKey: row['section_key'] as String,
        displayName: row['display_name'] as String,
        createdAt: DateTime.parse(row['created_at'] as String),
      );

  final String id;
  final String simulationId;
  final String sectionKey;
  final String displayName;
  final DateTime createdAt;
}
