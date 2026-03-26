import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mgmt_template/features/budget/models/budget_config.dart';
import 'package:mgmt_template/features/budget/providers/budget_providers.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';

/// Phase selector: Fase 0 | Fase 1 | Tutto — deal-page card style
class PhaseSelector extends ConsumerWidget {
  const PhaseSelector({super.key});

  static const _accent = Color(0xFF5E35B1);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(budgetPhaseFilterProvider);
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _accent.withAlpha(60)),
        boxShadow: [
          BoxShadow(
            color: _accent.withAlpha(12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_accent, _accent.withValues(alpha: 0.7)],
              ),
              borderRadius: BorderRadius.circular(7),
            ),
            child:
                const Icon(Icons.flag_rounded, size: 13, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Chip(
                  label: AppLocalizations.of(context)!.bgAll,
                  selected: current == null,
                  onTap: () =>
                      ref.read(budgetPhaseFilterProvider.notifier).set(null),
                ),
                _Chip(
                  label: AppLocalizations.of(context)!.bgPreRound,
                  selected: current == BudgetPhase.preRound,
                  color: Colors.grey,
                  onTap: () => ref
                      .read(budgetPhaseFilterProvider.notifier)
                      .set(BudgetPhase.preRound),
                ),
                _Chip(
                  label: AppLocalizations.of(context)!.bgPostRound,
                  selected: current == BudgetPhase.postRound,
                  color: const Color(0xFF2D6A4F),
                  onTap: () => ref
                      .read(budgetPhaseFilterProvider.notifier)
                      .set(BudgetPhase.postRound),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = color ?? theme.colorScheme.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  colors: [accent.withAlpha(30), accent.withAlpha(15)])
              : null,
          color: selected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? accent.withAlpha(80) : Colors.transparent,
            width: selected ? 1.5 : 1,
          ),
          boxShadow: selected
              ? [BoxShadow(color: accent.withAlpha(20), blurRadius: 4)]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? accent : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
