import 'package:flutter/material.dart';

import 'package:mgmt_template/features/deal_notes/models/deal_note.dart';

class NoteStatusBadge extends StatelessWidget {
  const NoteStatusBadge({required this.status, this.small = false, super.key});
  final String status;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    final label = NoteStatus.labels[status] ?? status;

    if (small) {
      return Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 4),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  static Color _statusColor(String status) {
    switch (status) {
      case NoteStatus.open:
        return Colors.grey;
      case NoteStatus.inProgress:
        return const Color(0xFF2196F3);
      case NoteStatus.waiting:
        return const Color(0xFFFF9800);
      case NoteStatus.resolved:
        return const Color(0xFF4CAF50);
      case NoteStatus.archived:
        return const Color(0xFF616161);
      case NoteStatus.blocking:
        return const Color(0xFFF44336);
      default:
        return Colors.grey;
    }
  }
}
