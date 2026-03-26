import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/features/deal_notes/models/deal_note.dart';
import 'package:mgmt_template/features/deal_notes/presentation/note_status_badge.dart';

/// Compact card for a single note in the list view.
class NoteCard extends StatelessWidget {
  const NoteCard({
    required this.note,
    this.onTap,
    this.onStatusChanged,
    super.key,
  });

  final DealNote note;
  final VoidCallback? onTap;
  final ValueChanged<String>? onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isBlocking = note.status == NoteStatus.blocking;
    final dateFmt = DateFormat('dd/MM HH:mm');

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isBlocking
              ? const Color(0xFFF44336).withValues(alpha: 0.4)
              : cs.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      color: isBlocking
          ? const Color(0xFFF44336).withValues(alpha: 0.04)
          : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title row
              Row(
                children: [
                  NoteStatusBadge(status: note.status, small: true),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      note.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _PriorityIcon(priority: note.priority),
                ],
              ),

              // Body preview
              if (note.body != null && note.body!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  note.body!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              const SizedBox(height: 6),

              // Tags + metadata
              Row(
                children: [
                  // Tags
                  Expanded(
                    child: Wrap(
                      spacing: 4,
                      runSpacing: 2,
                      children: [
                        for (final tag in note.tags.take(3))
                          _TagChip(tag: tag),
                        if (note.tags.length > 3)
                          _TagChip(tag: '+${note.tags.length - 3}'),
                      ],
                    ),
                  ),
                  // Visibility icon
                  _VisibilityIcon(visibility: note.visibility),
                  const SizedBox(width: 4),
                  // Date
                  Text(
                    dateFmt.format(note.updatedAt.toLocal()),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: cs.onSurfaceVariant.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),

              // Waiting for indicator
              if (note.status == NoteStatus.waiting && note.waitingFor != null) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF9800).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    note.waitingFor == 'us' ? 'Noi aspettiamo loro' : 'Loro aspettano noi',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFE65100),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.tag});
  final String tag;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        tag,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w500,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _PriorityIcon extends StatelessWidget {
  const _PriorityIcon({required this.priority});
  final String priority;

  @override
  Widget build(BuildContext context) {
    switch (priority) {
      case 'urgent':
        return const Icon(Icons.priority_high, size: 14, color: Color(0xFFF44336));
      case 'important':
        return const Icon(Icons.arrow_upward, size: 14, color: Color(0xFFFF9800));
      case 'low':
        return Icon(Icons.arrow_downward, size: 14, color: Colors.grey[400]);
      default:
        return const SizedBox.shrink();
    }
  }
}

class _VisibilityIcon extends StatelessWidget {
  const _VisibilityIcon({required this.visibility});
  final String visibility;

  @override
  Widget build(BuildContext context) {
    switch (visibility) {
      case NoteVisibility.internal:
        return Icon(Icons.lock_outline, size: 12, color: Colors.grey[500]);
      case NoteVisibility.sharedInvestor:
        return const Icon(Icons.person_outline, size: 12, color: Color(0xFF2196F3));
      case NoteVisibility.sharedAdvisor:
        return const Icon(Icons.gavel, size: 12, color: Color(0xFF9C27B0));
      case NoteVisibility.all:
        return const Icon(Icons.public, size: 12, color: Color(0xFF4CAF50));
      default:
        return const SizedBox.shrink();
    }
  }
}
