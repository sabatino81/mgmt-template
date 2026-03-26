import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mgmt_template/features/deal_cards/presentation/cards_board_page.dart';
import 'package:mgmt_template/features/deal_cards/providers/deal_cards_providers.dart';
import 'package:mgmt_template/features/simulatore/models/saved_scenario.dart';
import 'package:mgmt_template/features/simulatore/providers/simulator_providers.dart';

/// Page that shows the cards board for the active deal,
/// or a deal picker if no deal is active.
class CardsBoardWrapper extends ConsumerWidget {
  const CardsBoardWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final simId = ref.watch(activeSimulationIdProvider);
    final simName = ref.watch(activeSimulationNameProvider);

    if (simId != null) {
      return Column(
        children: [
          _DealSelectorBar(currentName: simName, currentId: simId),
          Expanded(child: CardsBoardPage(simulationId: simId)),
        ],
      );
    }

    return const _DealPicker();
  }
}

class _DealSelectorBar extends ConsumerWidget {
  const _DealSelectorBar({required this.currentName, required this.currentId});
  final String? currentName;
  final String currentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cardsAsync = ref.watch(dealCardsProvider(currentId));
    final cardCount = cardsAsync.whenOrNull(data: (l) => l.length) ?? 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.handshake_rounded, size: 20, color: Color(0xFF2D6A4F)),
          const SizedBox(width: 10),
          Text(
            currentName ?? 'Deal',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF2D6A4F).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$cardCount configurazioni',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF2D6A4F)),
            ),
          ),
          const Spacer(),
          TextButton.icon(
            onPressed: () {
              ref.read(activeSimulationIdProvider.notifier).set(null);
              ref.read(activeSimulationNameProvider.notifier).set(null);
            },
            icon: const Icon(Icons.swap_horiz, size: 16),
            label: const Text('Cambia Deal'),
          ),
        ],
      ),
    );
  }
}

class _DealPicker extends ConsumerWidget {
  const _DealPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final simsAsync = ref.watch(mySimulationsProvider);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.view_kanban_rounded, color: Color(0xFF2D6A4F), size: 28),
              const SizedBox(width: 12),
              Text(
                'Configurazioni Deal',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1B4332),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Seleziona un deal per gestire le configurazioni e le proposte',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: simsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Errore: $e')),
              data: (sims) {
                if (sims.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        Text('Nessun deal disponibile', style: TextStyle(color: Colors.grey[500])),
                      ],
                    ),
                  );
                }
                return _DealGrid(sims: sims);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DealGrid extends ConsumerWidget {
  const _DealGrid({required this.sims});
  final List<SavedScenario> sims;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return LayoutBuilder(builder: (context, box) {
      final cols = (box.maxWidth / 380).floor().clamp(1, 3);
      return GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.5,
        ),
        itemCount: sims.length,
        itemBuilder: (_, i) {
          final sim = sims[i];
          final deal = sim.data['dealConfig'] as Map<String, dynamic>? ?? {};
          final ticket = (deal['ticketEur'] as num?)?.toDouble() ?? 0;
          final preMoney = (deal['preMoneyValuation'] as num?)?.toDouble() ?? 0;
          final isFinal = sim.status == 'final';

          return Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: isFinal
                    ? Colors.green.withValues(alpha: 0.4)
                    : theme.colorScheme.outlineVariant,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                ref.read(activeSimulationIdProvider.notifier).set(sim.id);
                ref.read(activeSimulationNameProvider.notifier).set(sim.name);
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Title + status
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            sim.name,
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isFinal
                                ? Colors.green.withValues(alpha: 0.1)
                                : Colors.orange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            isFinal ? 'Finale' : 'Bozza',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isFinal ? Colors.green[700] : Colors.orange[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Metrics
                    Row(
                      children: [
                        if (ticket > 0) ...[
                          _MiniKpi(label: 'Ticket', value: _eur(ticket)),
                          const SizedBox(width: 12),
                        ],
                        if (preMoney > 0) ...[
                          _MiniKpi(label: 'Pre-Money', value: _eur(preMoney)),
                          const SizedBox(width: 12),
                        ],
                        if (sim.investorName != null && sim.investorName!.isNotEmpty)
                          Expanded(
                            child: Row(
                              children: [
                                Icon(Icons.person_outline, size: 13, color: Colors.amber[700]),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: Text(
                                    sim.investorName!,
                                    style: TextStyle(fontSize: 11, color: Colors.amber[800], fontWeight: FontWeight.w500),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    });
  }

  String _eur(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M\u20AC';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}K\u20AC';
    return '${v.toStringAsFixed(0)}\u20AC';
  }
}

class _MiniKpi extends StatelessWidget {
  const _MiniKpi({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 9, color: Colors.grey[500])),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1B4332))),
      ],
    );
  }
}
