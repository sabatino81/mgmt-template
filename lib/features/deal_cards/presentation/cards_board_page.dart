import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/features/deal_cards/models/deal_card.dart';
import 'package:mgmt_template/features/deal_cards/presentation/card_detail_dialog.dart';
import 'package:mgmt_template/features/deal_cards/presentation/card_tile.dart';
import 'package:mgmt_template/features/deal_cards/providers/deal_cards_providers.dart';

String _structureLabel(String? type) {
  if (type == null) return '-';
  switch (type) {
    case 'equity': return 'Equity';
    case 'safe': return 'SAFE';
    case 'equityPlusConvertible': return 'Equity + Conv.';
    case 'convertible': return 'Conv.';
    default: return type;
  }
}

/// Main kanban board for deal cards.
class CardsBoardPage extends ConsumerWidget {
  const CardsBoardPage({required this.simulationId, super.key});
  final String simulationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardsAsync = ref.watch(dealCardsProvider(simulationId));
    final viewMode = ref.watch(cardsViewModeProvider);

    return Column(
      children: [
        // Toolbar
        _Toolbar(
          simulationId: simulationId,
          viewMode: viewMode,
        ),

        // Content
        Expanded(
          child: cardsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Errore: $e')),
            data: (cards) {
              if (cards.isEmpty) {
                return _EmptyState(simulationId: simulationId);
              }
              switch (viewMode) {
                case CardsViewMode.kanban:
                  return _KanbanBoard(cards: cards, simulationId: simulationId);
                case CardsViewMode.list:
                  return _ListView(cards: cards, simulationId: simulationId);
                case CardsViewMode.compare:
                  return _CompareView(cards: cards);
              }
            },
          ),
        ),
      ],
    );
  }
}

class _Toolbar extends ConsumerWidget {
  const _Toolbar({required this.simulationId, required this.viewMode});
  final String simulationId;
  final CardsViewMode viewMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Icon(Icons.view_kanban_rounded, color: theme.colorScheme.primary, size: 20),
          const SizedBox(width: 8),
          Text(
            'Configurazioni Deal',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const Spacer(),

          // View mode toggle
          SegmentedButton<CardsViewMode>(
            segments: const [
              ButtonSegment(value: CardsViewMode.kanban, icon: Icon(Icons.view_kanban, size: 16)),
              ButtonSegment(value: CardsViewMode.list, icon: Icon(Icons.list, size: 16)),
              ButtonSegment(value: CardsViewMode.compare, icon: Icon(Icons.compare, size: 16)),
            ],
            selected: {viewMode},
            onSelectionChanged: (v) => ref.read(cardsViewModeProvider.notifier).set(v.first),
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: WidgetStatePropertyAll(theme.textTheme.labelSmall),
            ),
          ),
          const SizedBox(width: 8),

          // New card button
          FilledButton.icon(
            onPressed: () => _createCard(context, ref),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Nuova Card'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF2D6A4F),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              textStyle: theme.textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _createCard(BuildContext context, WidgetRef ref) async {
    final titleCtrl = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuova Configurazione'),
        content: TextField(
          controller: titleCtrl,
          decoration: const InputDecoration(
            labelText: 'Titolo',
            hintText: 'es. Scenario Base Equity \u20AC500K',
          ),
          autofocus: true,
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annulla'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, titleCtrl.text),
            child: const Text('Crea'),
          ),
        ],
      ),
    );

    if (result != null && result.trim().isNotEmpty) {
      final repo = ref.read(dealCardsRepositoryProvider);
      await repo.createCard(
        simulationId: simulationId,
        title: result.trim(),
        configSnapshot: {},
      );
      ref.invalidate(dealCardsProvider(simulationId));
    }
    titleCtrl.dispose();
  }
}

class _EmptyState extends ConsumerWidget {
  const _EmptyState({required this.simulationId});
  final String simulationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.dashboard_customize_outlined, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Nessuna configurazione',
            style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey[500]),
          ),
          const SizedBox(height: 8),
          Text(
            'Crea la prima card per esplorare diverse opzioni di deal',
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[400]),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () async {
              final repo = ref.read(dealCardsRepositoryProvider);
              await repo.createCard(
                simulationId: simulationId,
                title: 'Scenario Base',
                configSnapshot: {},
              );
              ref.invalidate(dealCardsProvider(simulationId));
            },
            icon: const Icon(Icons.add),
            label: const Text('Crea Prima Card'),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2D6A4F)),
          ),
        ],
      ),
    );
  }
}

class _KanbanBoard extends StatelessWidget {
  const _KanbanBoard({required this.cards, required this.simulationId});
  final List<DealCard> cards;
  final String simulationId;

  static const _minColWidth = 180.0;
  static const _gap = 10.0;
  static const _hPad = 16.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final columns = CardStatus.kanbanColumns;

    return LayoutBuilder(builder: (context, constraints) {
      final totalGaps = (columns.length - 1) * _gap;
      final availableForCols = constraints.maxWidth - _hPad * 2 - totalGaps;
      final colWidth = availableForCols / columns.length;
      final fitsInView = colWidth >= _minColWidth;

      Widget buildColumn(String status) {
        return _KanbanColumn(
          status: status,
          cards: cards.where((c) => c.status == status).toList(),
          theme: theme,
        );
      }

      if (fitsInView) {
        // Columns fit — fill available width, no horizontal scroll
        return Padding(
          padding: const EdgeInsets.fromLTRB(_hPad, 0, _hPad, _hPad),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final status in columns) ...[
                Expanded(child: buildColumn(status)),
                if (status != columns.last) const SizedBox(width: _gap),
              ],
            ],
          ),
        );
      }

      // Columns don't fit — horizontal scroll with fixed width
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(_hPad, 0, _hPad, _hPad),
        child: SizedBox(
          height: constraints.maxHeight - _hPad,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final status in columns) ...[
                SizedBox(width: _minColWidth, child: buildColumn(status)),
                if (status != columns.last) const SizedBox(width: _gap),
              ],
            ],
          ),
        ),
      );
    });
  }
}

class _KanbanColumn extends StatelessWidget {
  const _KanbanColumn({
    required this.status,
    required this.cards,
    required this.theme,
  });
  final String status;
  final List<DealCard> cards;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final color = Color(CardStatus.colors[status] ?? 0xFF9E9E9E);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Column header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    CardStatus.labels[status] ?? status,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${cards.length}',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // Cards
          Expanded(
            child: cards.isEmpty
                ? Center(
                    child: Text(
                      'Nessuna card',
                      style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                    ),
                  )
                : ListView(
                    children: cards
                        .map((c) => DealCardTile(
                              card: c,
                              onTap: () => showDialog<void>(
                                context: context,
                                builder: (_) => CardDetailDialog(card: c),
                              ),
                            ))
                        .toList(),
                  ),
          ),
        ],
      );
  }
}

class _ListView extends StatelessWidget {
  const _ListView({required this.cards, required this.simulationId});
  final List<DealCard> cards;
  final String simulationId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final eurFmt = NumberFormat.currency(locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);
    final sorted = [...cards]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: cs.outlineVariant),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStatePropertyAll(
              cs.primaryContainer.withValues(alpha: 0.3),
            ),
            columns: const [
              DataColumn(label: Text('Titolo')),
              DataColumn(label: Text('Stato')),
              DataColumn(label: Text('Ticket'), numeric: true),
              DataColumn(label: Text('Struttura')),
              DataColumn(label: Text('Pre-Money'), numeric: true),
              DataColumn(label: Text('MOIC'), numeric: true),
              DataColumn(label: Text('Autore')),
              DataColumn(label: Text('Aggiornato')),
            ],
            rows: sorted
                .map((c) => DataRow(
                      onSelectChanged: (_) => showDialog<void>(
                        context: context,
                        builder: (_) => CardDetailDialog(card: c),
                      ),
                      cells: [
                        DataCell(Text(c.title,
                            style: const TextStyle(fontWeight: FontWeight.w600))),
                        DataCell(_StatusChip(status: c.status)),
                        DataCell(Text(c.ticketAmount != null
                            ? eurFmt.format(c.ticketAmount)
                            : '-')),
                        DataCell(Text(_structureLabel(c.structureType))),
                        DataCell(Text(c.preMoney != null
                            ? eurFmt.format(c.preMoney)
                            : '-')),
                        DataCell(Text(c.moicBase != null
                            ? '${c.moicBase!.toStringAsFixed(1)}x'
                            : '-')),
                        DataCell(Text(c.authorEmail.split('@').first)),
                        DataCell(Text(DateFormat('dd/MM HH:mm')
                            .format(c.updatedAt.toLocal()))),
                      ],
                    ))
                .toList(),
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final color = Color(CardStatus.colors[status] ?? 0xFF9E9E9E);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        CardStatus.labels[status] ?? status,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}

class _CompareView extends StatefulWidget {
  const _CompareView({required this.cards});
  final List<DealCard> cards;

  @override
  State<_CompareView> createState() => _CompareViewState();
}

class _CompareViewState extends State<_CompareView> {
  final _selected = <String>{};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final eurFmt = NumberFormat.currency(locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);
    final activeDraftCards = widget.cards
        .where((c) => c.status != CardStatus.archived && c.status != CardStatus.rejected);

    return Column(
      children: [
        // Selection chips
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Text('Seleziona da confrontare: ', style: theme.textTheme.labelMedium),
                const SizedBox(width: 8),
                for (final c in activeDraftCards)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      label: Text(c.title, style: const TextStyle(fontSize: 11)),
                      selected: _selected.contains(c.id),
                      onSelected: (v) => setState(() {
                        v ? _selected.add(c.id) : _selected.remove(c.id);
                      }),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),

        // Comparison table
        Expanded(
          child: _selected.length < 2
              ? Center(
                  child: Text(
                    'Seleziona almeno 2 card per confrontare',
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _buildComparisonTable(theme, cs, eurFmt),
                ),
        ),
      ],
    );
  }

  Widget _buildComparisonTable(ThemeData theme, ColorScheme cs, NumberFormat eurFmt) {
    final selectedCards =
        widget.cards.where((c) => _selected.contains(c.id)).toList();

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStatePropertyAll(
            cs.primaryContainer.withValues(alpha: 0.3),
          ),
          columns: [
            const DataColumn(label: Text('Parametro')),
            for (final c in selectedCards)
              DataColumn(
                label: SizedBox(
                  width: 120,
                  child: Text(
                    c.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
          ],
          rows: [
            _compareRow('Stato', selectedCards.map((c) => CardStatus.labels[c.status] ?? c.status)),
            _compareRow('Ticket', selectedCards.map((c) =>
                c.ticketAmount != null ? eurFmt.format(c.ticketAmount) : '-')),
            _compareRow('Struttura', selectedCards.map((c) => _structureLabel(c.structureType))),
            _compareRow('Pre-Money', selectedCards.map((c) =>
                c.preMoney != null ? eurFmt.format(c.preMoney) : '-')),
            _compareRow('MOIC', selectedCards.map((c) =>
                c.moicBase != null ? '${c.moicBase!.toStringAsFixed(1)}x' : '-')),
            _compareRow('IRR', selectedCards.map((c) =>
                c.irrBase != null ? '${c.irrBase!.toStringAsFixed(0)}%' : '-')),
          ],
        ),
      ),
    );
  }

  DataRow _compareRow(String label, Iterable<String> values) {
    return DataRow(cells: [
      DataCell(Text(label, style: const TextStyle(fontWeight: FontWeight.w500))),
      for (final v in values) DataCell(Text(v)),
    ]);
  }
}
