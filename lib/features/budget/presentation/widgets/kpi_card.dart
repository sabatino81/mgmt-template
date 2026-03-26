import 'package:flutter/material.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';

/// Financial KPI card with value, delta vs previous, and delta vs budget.
class BudgetKpiCard extends StatelessWidget {
  const BudgetKpiCard({
    required this.title,
    required this.value,
    required this.icon,
    this.deltaPrev,
    this.deltaBudget,
    this.valueColor,
    super.key,
  });

  final String title;
  final String value;
  final IconData icon;
  final double? deltaPrev;
  final double? deltaBudget;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, size: 12, color: cs.primary),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(title,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurfaceVariant)),
              ),
            ],
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value,
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: valueColor ?? cs.onSurface)),
          ),
          const Spacer(),
          if (deltaPrev != null || deltaBudget != null)
            Flexible(
              child: Wrap(
                spacing: 4,
                runSpacing: 2,
                children: [
                  if (deltaPrev != null)
                    _DeltaBadge(label: AppLocalizations.of(context)!.bgVsPrev, delta: deltaPrev!),
                  if (deltaBudget != null)
                    _DeltaBadge(label: AppLocalizations.of(context)!.bgVsBudget, delta: deltaBudget!),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _DeltaBadge extends StatelessWidget {
  const _DeltaBadge({required this.label, required this.delta});

  final String label;
  final double delta;

  @override
  Widget build(BuildContext context) {
    final isPositive = delta >= 0;
    final color =
        isPositive ? const Color(0xFF2D6A4F) : const Color(0xFFC62828);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPositive
                ? Icons.arrow_upward_rounded
                : Icons.arrow_downward_rounded,
            size: 10,
            color: color,
          ),
          const SizedBox(width: 2),
          Text(
            '${delta.abs().toStringAsFixed(1)}% $label',
            style: TextStyle(
                fontSize: 9, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}
