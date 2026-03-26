import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:mgmt_template/features/deal_cards/models/deal_card.dart';
import 'package:mgmt_template/features/deal_cards/models/card_comment.dart';
import 'package:mgmt_template/features/deal_cards/models/card_meeting.dart';

class DealCardsRepository {
  DealCardsRepository(this._client);
  final SupabaseClient _client;

  // ── Cards ──────────────────────────────────────────

  /// Fetch all cards for a deal.
  Future<List<DealCard>> fetchCards(String simulationId) async {
    final rows = await _client
        .from('deal_cards')
        .select()
        .eq('simulation_id', simulationId)
        .order('created_at', ascending: false);
    return rows.map(DealCard.fromRow).toList();
  }

  /// Create a new card.
  Future<DealCard> createCard({
    required String simulationId,
    required String title,
    String? description,
    required Map<String, dynamic> configSnapshot,
    double? ticketAmount,
    String? structureType,
    double? preMoney,
    double? moicBase,
    double? irrBase,
    String? parentCardId,
  }) async {
    final user = _client.auth.currentUser!;
    final row = await _client.from('deal_cards').insert({
      'simulation_id': simulationId,
      'title': title,
      if (description != null) 'description': description,
      'author_id': user.id,
      'author_email': user.email ?? '',
      'config_snapshot': configSnapshot,
      'status': 'draft',
      if (ticketAmount != null) 'ticket_amount': ticketAmount,
      if (structureType != null) 'structure_type': structureType,
      if (preMoney != null) 'pre_money': preMoney,
      if (moicBase != null) 'moic_base': moicBase,
      if (irrBase != null) 'irr_base': irrBase,
      if (parentCardId != null) 'parent_card_id': parentCardId,
    }).select().single();
    return DealCard.fromRow(row);
  }

  /// Update card status (and optionally review_type).
  Future<DealCard> updateCardStatus(
    String cardId, {
    required String status,
    String? reviewType,
  }) async {
    final updates = <String, dynamic>{
      'status': status,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    if (reviewType != null) updates['review_type'] = reviewType;
    final row = await _client
        .from('deal_cards')
        .update(updates)
        .eq('id', cardId)
        .select()
        .single();
    return DealCard.fromRow(row);
  }

  /// Delete a card.
  Future<void> deleteCard(String cardId) async {
    await _client.from('deal_cards').delete().eq('id', cardId);
  }

  /// Update card fields.
  Future<DealCard> updateCard(String cardId, Map<String, dynamic> updates) async {
    updates['updated_at'] = DateTime.now().toUtc().toIso8601String();
    final row = await _client
        .from('deal_cards')
        .update(updates)
        .eq('id', cardId)
        .select()
        .single();
    return DealCard.fromRow(row);
  }

  // ── Comments ───────────────────────────────────────

  /// Fetch comments for a card.
  Future<List<CardComment>> fetchComments(String cardId) async {
    final rows = await _client
        .from('deal_card_comments')
        .select()
        .eq('card_id', cardId)
        .order('created_at');
    return rows.map(CardComment.fromRow).toList();
  }

  /// Add a comment.
  Future<CardComment> addComment(String cardId, String body) async {
    final user = _client.auth.currentUser!;
    final row = await _client.from('deal_card_comments').insert({
      'card_id': cardId,
      'author_id': user.id,
      'author_email': user.email ?? '',
      'body': body,
    }).select().single();
    return CardComment.fromRow(row);
  }

  // ── Meetings ───────────────────────────────────────

  /// Get meeting for a card.
  Future<CardMeeting?> fetchMeeting(String cardId) async {
    final row = await _client
        .from('deal_card_meetings')
        .select()
        .eq('card_id', cardId)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    return row != null ? CardMeeting.fromRow(row) : null;
  }

  /// Propose a meeting.
  Future<CardMeeting> proposeMeeting(
    String cardId,
    List<Map<String, dynamic>> slots,
  ) async {
    final user = _client.auth.currentUser!;
    final row = await _client.from('deal_card_meetings').insert({
      'card_id': cardId,
      'proposed_by': user.id,
      'proposed_slots': slots,
      'status': 'proposed',
    }).select().single();
    return CardMeeting.fromRow(row);
  }

  /// Accept a meeting slot.
  Future<CardMeeting> acceptMeeting(
    String meetingId,
    Map<String, dynamic> slot,
  ) async {
    final user = _client.auth.currentUser!;
    final row = await _client.from('deal_card_meetings').update({
      'accepted_slot': slot,
      'accepted_by': user.id,
      'status': 'confirmed',
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', meetingId).select().single();
    return CardMeeting.fromRow(row);
  }

  /// Realtime subscription for card changes on a deal.
  RealtimeChannel subscribeToCards(
    String simulationId,
    void Function() onChanged,
  ) {
    final channel = _client.channel('deal_cards_$simulationId');
    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'deal_cards',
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
