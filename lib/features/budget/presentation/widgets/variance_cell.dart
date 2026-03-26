import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// A table cell showing budget vs actual with variance highlighting.
class VarianceCell extends StatelessWidget {
  const VarianceCell({
    required this.budget,
    this.actual,
    this.compact = false,
    super.key,
  });

  final double budget;
  final double? actual;
  final bool compact;

  static final _eur = NumberFormat.currency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    if (actual == null) {
      return Text(
        _eur.format(budget),
        style: TextStyle(
          fontSize: compact ? 11 : 12,
          color: Colors.grey[600],
        ),
        textAlign: TextAlign.right,
      );
    }

    final variance = actual! - budget;
    final variancePct = budget != 0 ? variance / budget * 100 : 0.0;
    final isSignificant = variancePct.abs() > 15;
    final isOver = variance > 0;

    final Color varColor;
    if (!isSignificant) {
      varColor = Colors.grey[500]!;
    } else if (isOver) {
      varColor = const Color(0xFFC62828);
    } else {
      varColor = const Color(0xFF2D6A4F);
    }

    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(_eur.format(actual),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
              textAlign: TextAlign.right),
          const SizedBox(width: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
            decoration: BoxDecoration(
              color: isSignificant
                  ? varColor.withValues(alpha: 0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(3),
            ),
            child: Text(
              '${variancePct >= 0 ? '+' : ''}${variancePct.toStringAsFixed(0)}%',
              style: TextStyle(
                  fontSize: 9, fontWeight: FontWeight.w600, color: varColor),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('B: ${_eur.format(budget)}',
                style: TextStyle(fontSize: 10, color: Colors.grey[500])),
            const SizedBox(width: 8),
            Text('A: ${_eur.format(actual)}',
                style: const TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
          decoration: BoxDecoration(
            color: isSignificant
                ? varColor.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            '\u0394 ${_eur.format(variance)} (${variancePct >= 0 ? '+' : ''}${variancePct.toStringAsFixed(1)}%)',
            style: TextStyle(
                fontSize: 10, fontWeight: FontWeight.w600, color: varColor),
          ),
        ),
      ],
    );
  }
}
