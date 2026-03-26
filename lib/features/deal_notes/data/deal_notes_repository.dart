import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:mgmt_template/features/deal_notes/models/deal_note.dart';

class DealNotesRepository {
  DealNotesRepository(this._client);
  final SupabaseClient _client;

  /// Fetch all notes for a deal, ordered newest-first.
  Future<List<DealNote>> fetchNotes(
    String simulationId, {
    String? status,
    String? sectionKey,
  }) async {
    var query = _client
        .from('deal_notes')
        .select()
        .eq('simulation_id', simulationId);
    if (status != null) {
      query = query.eq('status', status);
    }
    if (sectionKey != null) {
      query = query.eq('section_key', sectionKey);
    }
    final rows = await query.order('created_at', ascending: false);
    return rows.map(DealNote.fromRow).toList();
  }

  /// Create a new note.
  Future<DealNote> createNote({
    required String simulationId,
    required String title,
    String? body,
    String? sectionKey,
    String status = 'open',
    String? waitingFor,
    String visibility = 'internal',
    String priority = 'normal',
    List<String> tags = const [],
    String? sourceMessageId,
  }) async {
    final user = _client.auth.currentUser!;
    final row = await _client.from('deal_notes').insert({
      'simulation_id': simulationId,
      'author_id': user.id,
      'author_email': user.email ?? '',
      'title': title,
      if (body != null) 'body': body,
      if (sectionKey != null) 'section_key': sectionKey,
      'status': status,
      if (waitingFor != null) 'waiting_for': waitingFor,
      'visibility': visibility,
      'priority': priority,
      'tags': tags,
      if (sourceMessageId != null) 'source_message_id': sourceMessageId,
    }).select().single();
    return DealNote.fromRow(row);
  }

  /// Update note fields.
  Future<DealNote> updateNote(
    String noteId, {
    String? title,
    String? body,
    String? status,
    String? waitingFor,
    String? visibility,
    String? priority,
    List<String>? tags,
    String? sectionKey,
  }) async {
    final updates = <String, dynamic>{
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    if (title != null) updates['title'] = title;
    if (body != null) updates['body'] = body;
    if (status != null) updates['status'] = status;
    if (waitingFor != null) updates['waiting_for'] = waitingFor;
    if (visibility != null) updates['visibility'] = visibility;
    if (priority != null) updates['priority'] = priority;
    if (tags != null) updates['tags'] = tags;
    if (sectionKey != null) updates['section_key'] = sectionKey;

    final row = await _client
        .from('deal_notes')
        .update(updates)
        .eq('id', noteId)
        .select()
        .single();
    return DealNote.fromRow(row);
  }

  /// Delete a note.
  Future<void> deleteNote(String noteId) async {
    await _client.from('deal_notes').delete().eq('id', noteId);
  }

  /// Get open + blocking counts for a deal.
  Future<({int open, int blocking, int total})> noteCounts(String simulationId) async {
    final result = await _client.rpc<List<dynamic>>('deal_note_counts', params: {
      'p_simulation_id': simulationId,
    });
    if (result.isEmpty) return (open: 0, blocking: 0, total: 0);
    final row = result.first as Map<String, dynamic>;
    return (
      open: (row['open_count'] as num?)?.toInt() ?? 0,
      blocking: (row['blocking_count'] as num?)?.toInt() ?? 0,
      total: (row['total_count'] as num?)?.toInt() ?? 0,
    );
  }

  /// Realtime subscription for note changes on a deal.
  RealtimeChannel subscribeToNotes(
    String simulationId,
    void Function() onChanged,
  ) {
    final channel = _client.channel('deal_notes_$simulationId');
    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'deal_notes',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'simulation_id',
            value: simulationId,
          ),
          callback: (_) => onChanged(),
        )
        .subscribe();
    return channel;
  }

  void unsubscribe(RealtimeChannel channel) {
    _client.removeChannel(channel);
  }
}
