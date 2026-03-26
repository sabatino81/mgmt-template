import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/features/deal_cards/models/deal_card.dart';

/// Compact card tile for the kanban board.
class DealCardTile extends StatelessWidget {
  const DealCardTile({required this.card, this.onTap, super.key});
  final DealCard card;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final borderColor = Color(CardStatus.colors[card.status] ?? 0xFF9E9E9E);
    final eurFmt = NumberFormat.currency(locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title + status
              Row(
                children: [
                  Expanded(
                    child: Text(
                      card.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (card.reviewType != null)
                    Icon(
                      card.reviewType == 'with_meeting'
                          ? Icons.video_call_outlined
                          : Icons.rate_review_outlined,
                      size: 16,
                      color: borderColor,
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Summary metrics
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (card.ticketAmount != null)
                    _MetricChip(
                      icon: Icons.euro,
                      value: eurFmt.format(card.ticketAmount),
                    ),
                  if (card.structureType != null)
                    _MetricChip(
                      icon: Icons.account_tree_outlined,
                      value: _structureLabel(card.structureType!),
                    ),
                  if (card.moicBase != null)
                    _MetricChip(
                      icon: Icons.trending_up,
                      value: '${card.moicBase!.toStringAsFixed(1)}x',
                    ),
                  if (card.irrBase != null)
                    _MetricChip(
                      icon: Icons.percent,
                      value: '${card.irrBase!.toStringAsFixed(0)}%',
                    ),
                ],
              ),

              const SizedBox(height: 8),

              // Author + date
              Row(
                children: [
                  CircleAvatar(
                    radius: 10,
                    backgroundColor: cs.primary.withValues(alpha: 0.1),
                    child: Text(
                      _initials(card.authorEmail),
                      style: TextStyle(fontSize: 8, color: cs.primary),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      card.authorEmail.split('@').first,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    DateFormat('dd/MM').format(card.updatedAt.toLocal()),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: cs.onSurfaceVariant.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),

              // Parent card indicator
              if (card.parentCardId != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.reply, size: 12, color: cs.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text(
                      'Controproposta',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _initials(String email) {
    final parts = email.split('@').first.split('.');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return email[0].toUpperCase();
  }

  String _structureLabel(String type) {
    switch (type) {
      case 'equity': return 'Equity';
      case 'safe': return 'SAFE';
      case 'equityPlusConvertible': return 'Equity + Conv.';
      case 'convertible': return 'Conv.';
      case 'mixed': return 'Misto';
      default: return type;
    }
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.icon, required this.value});
  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: cs.onSurfaceVariant),
          const SizedBox(width: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
