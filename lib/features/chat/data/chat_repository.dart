import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mgmt_template/core/services/app_logger.dart';
import 'package:mgmt_template/features/chat/models/chat_channel.dart';
import 'package:mgmt_template/features/chat/models/chat_message.dart';

class ChatRepository {
  ChatRepository(this._client);
  final SupabaseClient _client;

  String get _userId => _client.auth.currentUser?.id ?? '';
  String get _userEmail => _client.auth.currentUser?.email ?? '';

  /// Ensure default channels exist for a deal, returns all channels.
  Future<List<ChatChannel>> ensureChannels(String simulationId) async {
    try {
      final rows = await _client.rpc<List<dynamic>>(
        'ensure_deal_channels',
        params: {'p_simulation_id': simulationId},
      );
      return rows
          .map((r) => ChatChannel.fromRow(r as Map<String, dynamic>))
          .toList();
    } on Object catch (e, s) {
      AppLogger.error(e, stack: s, tag: 'ChatRepo');
      rethrow;
    }
  }

  /// Fetch messages for a channel, newest first.
  Future<List<ChatMessage>> fetchMessages(
    String channelId, {
    int limit = 50,
  }) async {
    final rows = await _client
        .from('chat_messages')
        .select()
        .eq('channel_id', channelId)
        .order('created_at')
        .limit(limit);
    return rows
        .map((r) => ChatMessage.fromRow(r))
        .toList();
  }

  /// Send a text message to a channel.
  Future<ChatMessage> sendMessage(String channelId, String body) async {
    final row = await _client
        .from('chat_messages')
        .insert({
          'channel_id': channelId,
          'sender_id': _userId,
          'sender_email': _userEmail,
          'body': body,
        })
        .select()
        .single();
    return ChatMessage.fromRow(row);
  }

  /// Mark a channel as read (upsert read receipt).
  Future<void> markRead(String channelId) async {
    await _client.from('chat_read_receipts').upsert({
      'user_id': _userId,
      'channel_id': channelId,
      'last_read_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  /// Get unread counts per channel for a deal.
  Future<Map<String, int>> unreadCounts(String simulationId) async {
    try {
      final rows = await _client.rpc<List<dynamic>>(
        'chat_unread_counts',
        params: {'p_simulation_id': simulationId},
      );
      final map = <String, int>{};
      for (final r in rows) {
        final row = r as Map<String, dynamic>;
        map[row['channel_id'] as String] = (row['unread_count'] as num).toInt();
      }
      return map;
    } on Object catch (e, s) {
      AppLogger.error(e, stack: s, tag: 'ChatRepo');
      return {};
    }
  }

  /// Subscribe to new messages on a channel via Supabase Realtime.
  RealtimeChannel subscribeToChannel(
    String channelId,
    void Function(ChatMessage) onMessage,
  ) {
    final channel = _client
        .channel('chat:$channelId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'chat_messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'channel_id',
            value: channelId,
          ),
          callback: (payload) {
            final row = payload.newRecord;
            if (row.isNotEmpty) {
              onMessage(ChatMessage.fromRow(row));
            }
          },
        )
        .subscribe();
    return channel;
  }

  /// Unsubscribe from a Realtime channel.
  Future<void> unsubscribe(RealtimeChannel channel) async {
    await _client.removeChannel(channel);
  }
}
