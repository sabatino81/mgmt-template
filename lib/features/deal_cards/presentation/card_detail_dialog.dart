import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/features/deal_cards/models/deal_card.dart';
import 'package:mgmt_template/features/deal_cards/models/card_comment.dart';
import 'package:mgmt_template/features/deal_cards/providers/deal_cards_providers.dart';

class CardDetailDialog extends ConsumerStatefulWidget {
  const CardDetailDialog({required this.card, super.key});
  final DealCard card;

  @override
  ConsumerState<CardDetailDialog> createState() => _CardDetailDialogState();
}

class _CardDetailDialogState extends ConsumerState<CardDetailDialog> {
  final _commentCtrl = TextEditingController();
  bool _sendingComment = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendComment() async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _sendingComment = true);
    try {
      final repo = ref.read(dealCardsRepositoryProvider);
      await repo.addComment(widget.card.id, text);
      _commentCtrl.clear();
      ref.invalidate(cardCommentsProvider(widget.card.id));
    } finally {
      if (mounted) setState(() => _sendingComment = false);
    }
  }

  Future<void> _changeStatus(String newStatus, {String? reviewType}) async {
    final repo = ref.read(dealCardsRepositoryProvider);
    await repo.updateCardStatus(
      widget.card.id,
      status: newStatus,
      reviewType: reviewType,
    );
    ref.invalidate(dealCardsProvider(widget.card.simulationId));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final card = widget.card;
    final borderColor = Color(CardStatus.colors[card.status] ?? 0xFF9E9E9E);
    final eurFmt = NumberFormat.currency(locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);
    final commentsAsync = ref.watch(cardCommentsProvider(card.id));

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: borderColor.withValues(alpha: 0.06),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                border: Border(bottom: BorderSide(color: borderColor.withValues(alpha: 0.2))),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: borderColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          CardStatus.labels[card.status] ?? card.status,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: borderColor,
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    card.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (card.description != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      card.description!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  // Metrics row
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      if (card.ticketAmount != null)
                        _DetailMetric('Ticket', eurFmt.format(card.ticketAmount)),
                      if (card.preMoney != null)
                        _DetailMetric('Pre-Money', eurFmt.format(card.preMoney)),
                      if (card.structureType != null)
                        _DetailMetric('Struttura', _structureLabel(card.structureType!)),
                      if (card.moicBase != null)
                        _DetailMetric('MOIC', '${card.moicBase!.toStringAsFixed(1)}x'),
                      if (card.irrBase != null)
                        _DetailMetric('IRR', '${card.irrBase!.toStringAsFixed(0)}%'),
                    ],
                  ),
                ],
              ),
            ),

            // Actions bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _buildActions(card),
                ),
              ),
            ),

            const Divider(height: 1),

            // Comments
            Expanded(
              child: commentsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Errore: $e')),
                data: (comments) => comments.isEmpty
                    ? Center(
                        child: Text(
                          'Nessun commento',
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: comments.length,
                        itemBuilder: (_, i) => _CommentBubble(comment: comments[i]),
                      ),
              ),
            ),

            // Comment input
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.3))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentCtrl,
                      decoration: InputDecoration(
                        hintText: 'Scrivi un commento...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        isDense: true,
                      ),
                      maxLines: 2,
                      minLines: 1,
                      onSubmitted: (_) => _sendComment(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: _sendingComment
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send, size: 20),
                    onPressed: _sendingComment ? null : _sendComment,
                    color: const Color(0xFF2D6A4F),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildActions(DealCard card) {
    final actions = <Widget>[];

    switch (card.status) {
      case CardStatus.draft:
        actions.add(_ActionChip(
          label: 'Richiedi Revisione Async',
          icon: Icons.rate_review_outlined,
          color: const Color(0xFFFF9800),
          onTap: () => _changeStatus(CardStatus.reviewRequested, reviewType: 'async'),
        ));
        actions.add(const SizedBox(width: 6));
        actions.add(_ActionChip(
          label: 'Richiedi con Meeting',
          icon: Icons.video_call_outlined,
          color: const Color(0xFF2196F3),
          onTap: () => _changeStatus(CardStatus.reviewRequested, reviewType: 'with_meeting'),
        ));
      case CardStatus.reviewRequested:
        actions.add(_ActionChip(
          label: 'Prendi in Carico',
          icon: Icons.assignment_ind_outlined,
          color: const Color(0xFF2196F3),
          onTap: () => _changeStatus(CardStatus.inReview),
        ));
      case CardStatus.inReview:
        actions.add(_ActionChip(
          label: 'Invia Feedback',
          icon: Icons.feedback_outlined,
          color: const Color(0xFF9C27B0),
          onTap: () => _changeStatus(CardStatus.feedbackSent),
        ));
      case CardStatus.feedbackSent:
        actions.add(_ActionChip(
          label: 'Accetta',
          icon: Icons.check_circle_outline,
          color: const Color(0xFF4CAF50),
          onTap: () => _changeStatus(CardStatus.accepted),
        ));
        actions.add(const SizedBox(width: 6));
        actions.add(_ActionChip(
          label: 'Rifiuta',
          icon: Icons.cancel_outlined,
          color: const Color(0xFFF44336),
          onTap: () => _changeStatus(CardStatus.rejected),
        ));
      default:
        break;
    }

    // Always allow archive (unless already archived)
    if (card.status != CardStatus.archived) {
      if (actions.isNotEmpty) actions.add(const SizedBox(width: 6));
      actions.add(_ActionChip(
        label: 'Archivia',
        icon: Icons.archive_outlined,
        color: const Color(0xFF616161),
        onTap: () => _changeStatus(CardStatus.archived),
      ));
    }

    return actions;
  }
}

String _structureLabel(String type) {
  switch (type) {
    case 'equity': return 'Equity';
    case 'safe': return 'SAFE';
    case 'equityPlusConvertible': return 'Equity + Conv.';
    case 'convertible': return 'Conv.';
    default: return type;
  }
}

class _DetailMetric extends StatelessWidget {
  const _DetailMetric(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: Colors.grey)),
        Text(value, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(label, style: TextStyle(fontSize: 11, color: color)),
      onPressed: onTap,
      side: BorderSide(color: color.withValues(alpha: 0.3)),
      backgroundColor: color.withValues(alpha: 0.06),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _CommentBubble extends StatelessWidget {
  const _CommentBubble({required this.comment});
  final CardComment comment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final timeFmt = DateFormat('dd/MM HH:mm');

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: cs.primary.withValues(alpha: 0.1),
            child: Text(
              _initials(comment.authorEmail),
              style: TextStyle(fontSize: 10, color: cs.primary, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment.authorEmail.split('@').first,
                      style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      timeFmt.format(comment.createdAt.toLocal()),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLow,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                  ),
                  child: Text(
                    comment.body,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _initials(String email) {
    final parts = email.split('@').first.split('.');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return email[0].toUpperCase();
  }
}
