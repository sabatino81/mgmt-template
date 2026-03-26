import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:mgmt_template/features/deal_cards/data/deal_cards_repository.dart';
import 'package:mgmt_template/features/deal_cards/models/deal_card.dart';
import 'package:mgmt_template/features/deal_cards/models/card_comment.dart';
import 'package:mgmt_template/features/deal_cards/models/card_meeting.dart';
import 'package:mgmt_template/features/simulatore/providers/simulator_providers.dart';

/// Repository singleton.
final dealCardsRepositoryProvider = Provider<DealCardsRepository>((ref) {
  return DealCardsRepository(Supabase.instance.client);
});

/// All cards for a deal.
final dealCardsProvider =
    FutureProvider.family<List<DealCard>, String>((ref, simulationId) async {
  final repo = ref.read(dealCardsRepositoryProvider);
  return repo.fetchCards(simulationId);
});

/// Comments for a card.
final cardCommentsProvider =
    FutureProvider.family<List<CardComment>, String>((ref, cardId) async {
  final repo = ref.read(dealCardsRepositoryProvider);
  return repo.fetchComments(cardId);
});

/// Meeting for a card.
final cardMeetingProvider =
    FutureProvider.family<CardMeeting?, String>((ref, cardId) async {
  final repo = ref.read(dealCardsRepositoryProvider);
  return repo.fetchMeeting(cardId);
});

/// Count of cards with active review status for badge display.
final cardsReviewBadgeProvider = Provider<int>((ref) {
  final simId = ref.watch(activeSimulationIdProvider);
  if (simId == null) return 0;
  final cards = ref.watch(dealCardsProvider(simId));
  return cards.whenOrNull(
        data: (list) => list
            .where((c) =>
                c.status == CardStatus.reviewRequested ||
                c.status == CardStatus.inReview)
            .length,
      ) ??
      0;
});

/// Cards view mode.
class CardsViewModeNotifier extends Notifier<CardsViewMode> {
  @override
  CardsViewMode build() => CardsViewMode.kanban;
  // ignore: use_setters_to_change_properties
  void set(CardsViewMode mode) => state = mode;
}

final cardsViewModeProvider =
    NotifierProvider<CardsViewModeNotifier, CardsViewMode>(
  CardsViewModeNotifier.new,
);

enum CardsViewMode { kanban, list, compare }
