import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/l10n/app_localizations.dart';
import 'package:mgmt_template/features/chat/providers/chat_providers.dart';
import 'package:mgmt_template/features/deal_cards/models/deal_card.dart';
import 'package:mgmt_template/features/deal_cards/providers/deal_cards_providers.dart';
import 'package:mgmt_template/features/deal_notes/providers/deal_notes_providers.dart';
import 'package:mgmt_template/features/simulatore/models/saved_scenario.dart';
import 'package:mgmt_template/features/simulatore/providers/simulator_providers.dart';

/// Full-screen expanded view for a single deal, showing its trattative
/// in kanban or list mode.
class DealDetailView extends ConsumerStatefulWidget {
  const DealDetailView({
    required this.sim,
    required this.isMine,
    this.onBack,
    required this.onOpenTrattativa,
    required this.onCreateTrattativa,
    required this.onDeleteTrattativa,
    this.onDeleteDeal,
    this.onInvite,
    super.key,
  });

  final SavedScenario sim;
  final bool isMine;
  final VoidCallback? onBack;
  final void Function(DealCard) onOpenTrattativa;
  final VoidCallback onCreateTrattativa;
  final void Function(DealCard) onDeleteTrattativa;
  final VoidCallback? onDeleteDeal;
  final VoidCallback? onInvite;

  @override
  ConsumerState<DealDetailView> createState() => _DealDetailViewState();
}

class _DealDetailViewState extends ConsumerState<DealDetailView> {
  bool _isKanban = true;
  static const _g = Color(0xFF2D6A4F);

  void _openChat() {
    ref.read(activeSimulationIdProvider.notifier).set(widget.sim.id);
    ref.read(activeSimulationNameProvider.notifier).set(widget.sim.name);
    ref.read(chatPanelOpenProvider.notifier).set(true);
  }

  void _openNotes() {
    ref.read(activeSimulationIdProvider.notifier).set(widget.sim.id);
    ref.read(activeSimulationNameProvider.notifier).set(widget.sim.name);
    ref.read(notesPanelOpenProvider.notifier).set(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardsAsync = ref.watch(dealCardsProvider(widget.sim.id));
    final sim = widget.sim;
    final deal = sim.data['dealConfig'] as Map<String, dynamic>? ?? {};
    final ticket = (deal['ticketEur'] as num?)?.toDouble() ?? 0;
    final preMoney = (deal['preMoneyValuation'] as num?)?.toDouble() ?? 0;
    final isFinal = sim.status == 'final';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: _g.withValues(alpha: 0.1))),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (widget.onBack != null) ...[
                      IconButton(
                        onPressed: widget.onBack,
                        icon: const Icon(Icons.arrow_back_rounded),
                        tooltip: AppLocalizations.of(context)!.backToDeals,
                        style: IconButton.styleFrom(backgroundColor: _g.withValues(alpha: 0.08)),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  sim.name,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF1B4332),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: isFinal
                                      ? Colors.green.withValues(alpha: 0.1)
                                      : Colors.orange.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  isFinal ? AppLocalizations.of(context)!.finalLabel : AppLocalizations.of(context)!.draft,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: isFinal ? Colors.green[700] : Colors.orange[700],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (sim.investorName != null && sim.investorName!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Row(
                                children: [
                                  Icon(Icons.person_outline_rounded, size: 14, color: Colors.amber[700]),
                                  const SizedBox(width: 4),
                                  Text(
                                    sim.investorName!,
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.amber[800]),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    // KPIs in header
                    if (ticket > 0) ...[
                      _HeaderKpi(label: 'Ticket', value: _eur(ticket)),
                      const SizedBox(width: 16),
                    ],
                    if (preMoney > 0) ...[
                      _HeaderKpi(label: 'Pre-Money', value: _eur(preMoney)),
                      const SizedBox(width: 16),
                    ],
                    if (sim.moicSummary != null) ...[
                      _HeaderKpi(label: 'MOIC', value: '${sim.moicSummary!.toStringAsFixed(1)}x'),
                      const SizedBox(width: 16),
                    ],
                    // Action buttons
                    _ActionBtn(icon: Icons.chat_bubble_outline, tooltip: 'Chat', onTap: _openChat),
                    _ActionBtn(icon: Icons.sticky_note_2_outlined, tooltip: 'Note', onTap: _openNotes),
                    if (widget.onInvite != null)
                      _ActionBtn(icon: Icons.person_add_outlined, tooltip: 'Invita', onTap: widget.onInvite!),
                    if (widget.onDeleteDeal != null)
                      _ActionBtn(icon: Icons.delete_outline, tooltip: 'Elimina', onTap: widget.onDeleteDeal!, color: Colors.red),
                  ],
                ),
                const SizedBox(height: 12),
                // Toolbar: view mode + new trattativa
                Row(
                  children: [
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: true, icon: Icon(Icons.view_kanban, size: 16), label: Text('Kanban')),
                        ButtonSegment(value: false, icon: Icon(Icons.list, size: 16), label: Text('Lista')),
                      ],
                      selected: {_isKanban},
                      onSelectionChanged: (v) => setState(() => _isKanban = v.first),
                      style: const ButtonStyle(
                        visualDensity: VisualDensity.compact,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: widget.onCreateTrattativa,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Nuova Trattativa'),
                      style: FilledButton.styleFrom(
                        backgroundColor: _g,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Content ──
          Expanded(
            child: cardsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(AppLocalizations.of(context)!.errorGeneric(e.toString()))),
              data: (cards) {
                if (cards.isEmpty) {
                  return _EmptyTrattative(onCreate: widget.onCreateTrattativa);
                }
                return _isKanban
                    ? _KanbanBoard(cards: cards, onOpen: widget.onOpenTrattativa, onDelete: widget.onDeleteTrattativa)
                    : _TrattativeList(cards: cards, onOpen: widget.onOpenTrattativa, onDelete: widget.onDeleteTrattativa);
              },
            ),
          ),
        ],
      ),
    );
  }

  String _eur(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M\u20AC';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}K\u20AC';
    return '${v.toStringAsFixed(0)}\u20AC';
  }
}

// ══════════════════════════════════════════
//  KANBAN BOARD
// ══════════════════════════════════════════

class _KanbanBoard extends StatelessWidget {
  const _KanbanBoard({required this.cards, required this.onOpen, required this.onDelete});
  final List<DealCard> cards;
  final void Function(DealCard) onOpen;
  final void Function(DealCard) onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final status in CardStatus.kanbanColumns) ...[
              _KanbanColumn(
                status: status,
                cards: cards.where((c) => c.status == status).toList(),
                theme: theme,
                onOpen: onOpen,
                onDelete: onDelete,
              ),
              if (status != CardStatus.kanbanColumns.last) const SizedBox(width: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _KanbanColumn extends StatelessWidget {
  const _KanbanColumn({
    required this.status,
    required this.cards,
    required this.theme,
    required this.onOpen,
    required this.onDelete,
  });
  final String status;
  final List<DealCard> cards;
  final ThemeData theme;
  final void Function(DealCard) onOpen;
  final void Function(DealCard) onDelete;

  @override
  Widget build(BuildContext context) {
    final color = Color(CardStatus.colors[status] ?? 0xFF9E9E9E);
    return SizedBox(
      width: 240,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(CardStatus.labels[status] ?? status, style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                  child: Text('${cards.length}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: cards.isEmpty
                ? Center(child: Text('Nessuna', style: TextStyle(fontSize: 11, color: Colors.grey[400])))
                : ListView(
                    children: cards
                        .map((c) => _TrattativaCard(card: c, onTap: () => onOpen(c), onDelete: () => onDelete(c)))
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//  TRATTATIVA CARD (kanban item)
// ══════════════════════════════════════════

class _TrattativaCard extends StatefulWidget {
  const _TrattativaCard({required this.card, required this.onTap, required this.onDelete});
  final DealCard card;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  State<_TrattativaCard> createState() => _TrattativaCardState();
}

class _TrattativaCardState extends State<_TrattativaCard> {
  bool _hover = false;
  static final _df = DateFormat('dd MMM, HH:mm');

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final sc = Color(CardStatus.colors[card.status] ?? 0xFF9E9E9E);
    final initials = card.authorEmail.split('@').first;
    final letterColor = Color((initials.hashCode & 0x00FFFFFF) | 0xFF2D6A4F);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          transform: Matrix4.identity()..scale(_hover ? 1.02 : 1.0),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _hover ? sc.withValues(alpha: 0.45) : Colors.grey.withValues(alpha: 0.12),
            ),
            boxShadow: [
              BoxShadow(
                color: _hover ? sc.withValues(alpha: 0.15) : Colors.black.withValues(alpha: 0.04),
                blurRadius: _hover ? 12 : 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(12),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    // ── Left color stripe ──
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 4,
                      decoration: BoxDecoration(
                        color: sc,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          bottomLeft: Radius.circular(12),
                        ),
                      ),
                    ),
                    // ── Card body ──
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title + delete
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    card.title,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1B4332),
                                      height: 1.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                AnimatedOpacity(
                                  opacity: _hover ? 1.0 : 0.0,
                                  duration: const Duration(milliseconds: 150),
                                  child: SizedBox(
                                    width: 22, height: 22,
                                    child: IconButton(
                                      onPressed: widget.onDelete,
                                      icon: Icon(Icons.close_rounded, size: 13, color: Colors.red[300]),
                                      padding: EdgeInsets.zero,
                                      style: IconButton.styleFrom(
                                        backgroundColor: Colors.red.withValues(alpha: 0.06),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Metrics
                            Wrap(
                              spacing: 5,
                              runSpacing: 4,
                              children: [
                                if (card.ticketAmount != null)
                                  _KanbanMetric(
                                    icon: Icons.monetization_on_outlined,
                                    label: _eur(card.ticketAmount!),
                                    color: const Color(0xFF2D6A4F),
                                  ),
                                if (card.moicBase != null)
                                  _KanbanMetric(
                                    icon: Icons.trending_up_rounded,
                                    label: '${card.moicBase!.toStringAsFixed(1)}x',
                                    color: const Color(0xFF1565C0),
                                  ),
                                if (card.irrBase != null)
                                  _KanbanMetric(
                                    icon: Icons.percent_rounded,
                                    label: '${card.irrBase!.toStringAsFixed(0)}%',
                                    color: const Color(0xFF6D4C41),
                                  ),
                                if (card.structureType != null)
                                  _KanbanMetric(
                                    icon: Icons.account_tree_outlined,
                                    label: _structureLabel(card.structureType),
                                    color: card.structureType == 'safe'
                                        ? const Color(0xFF00838F)
                                        : card.structureType == 'equityPlusConvertible'
                                            ? const Color(0xFF7B1FA2)
                                            : const Color(0xFF7B1FA2),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Author + date footer
                            Row(
                              children: [
                                Container(
                                  width: 20, height: 20,
                                  decoration: BoxDecoration(
                                    color: letterColor.withValues(alpha: 0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    initials.isNotEmpty ? initials[0].toUpperCase() : '?',
                                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: letterColor),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    initials,
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey[600]),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Icon(Icons.schedule_rounded, size: 11, color: Colors.grey[400]),
                                const SizedBox(width: 3),
                                Text(
                                  _df.format(card.updatedAt.toLocal()),
                                  style: TextStyle(fontSize: 9, color: Colors.grey[400]),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _eur(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M\u20AC';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}K\u20AC';
    return '${v.toStringAsFixed(0)}\u20AC';
  }
}

/// Small metric chip with icon for kanban cards.
class _KanbanMetric extends StatelessWidget {
  const _KanbanMetric({required this.icon, required this.label, required this.color});
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════
//  LIST VIEW
// ══════════════════════════════════════════

String _structureLabel(String? type) {
  if (type == null) return '-';
  switch (type) {
    case 'equity': return 'Equity';
    case 'safe': return 'SAFE';
    case 'equityPlusConvertible': return 'Equity + Conv.';
    default: return type;
  }
}

class _TrattativeList extends StatelessWidget {
  const _TrattativeList({required this.cards, required this.onOpen, required this.onDelete});
  final List<DealCard> cards;
  final void Function(DealCard) onOpen;
  final void Function(DealCard) onDelete;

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
            headingRowColor: WidgetStatePropertyAll(cs.primaryContainer.withValues(alpha: 0.3)),
            columns: const [
              DataColumn(label: Text('Titolo')),
              DataColumn(label: Text('Stato')),
              DataColumn(label: Text('Ticket'), numeric: true),
              DataColumn(label: Text('Pre-Money'), numeric: true),
              DataColumn(label: Text('MOIC'), numeric: true),
              DataColumn(label: Text('Struttura')),
              DataColumn(label: Text('Autore')),
              DataColumn(label: Text('Aggiornato')),
              DataColumn(label: Text('')),
            ],
            rows: sorted.map((c) {
              final statusColor = Color(CardStatus.colors[c.status] ?? 0xFF9E9E9E);
              return DataRow(
                onSelectChanged: (_) => onOpen(c),
                cells: [
                  DataCell(Text(c.title, style: const TextStyle(fontWeight: FontWeight.w600))),
                  DataCell(Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(CardStatus.labels[c.status] ?? c.status,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: statusColor)),
                  )),
                  DataCell(Text(c.ticketAmount != null ? eurFmt.format(c.ticketAmount) : '-')),
                  DataCell(Text(c.preMoney != null ? eurFmt.format(c.preMoney) : '-')),
                  DataCell(Text(c.moicBase != null ? '${c.moicBase!.toStringAsFixed(1)}x' : '-')),
                  DataCell(Text(_structureLabel(c.structureType))),
                  DataCell(Text(c.authorEmail.split('@').first)),
                  DataCell(Text(DateFormat('dd/MM HH:mm').format(c.updatedAt.toLocal()))),
                  DataCell(IconButton(
                    icon: Icon(Icons.close, size: 16, color: Colors.red[300]),
                    onPressed: () => onDelete(c),
                  )),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
//  HELPER WIDGETS
// ══════════════════════════════════════════

class _EmptyTrattative extends StatelessWidget {
  const _EmptyTrattative({required this.onCreate});
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.layers_outlined, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('Nessuna trattativa', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey[500])),
          const SizedBox(height: 8),
          Text('Crea la prima trattativa per questo deal', style: TextStyle(fontSize: 13, color: Colors.grey[400])),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Nuova Trattativa'),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2D6A4F)),
          ),
        ],
      ),
    );
  }
}

class _HeaderKpi extends StatelessWidget {
  const _HeaderKpi({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: Colors.grey[500])),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF1B4332))),
      ],
    );
  }
}

class _ActionBtn extends StatelessWidget {
  const _ActionBtn({required this.icon, required this.tooltip, required this.onTap, this.color});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32, height: 32,
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, size: 18, color: color ?? Colors.grey[600]),
        padding: EdgeInsets.zero,
        tooltip: tooltip,
      ),
    );
  }
}


