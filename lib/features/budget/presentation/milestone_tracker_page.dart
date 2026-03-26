import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/features/budget/models/budget_milestone.dart';
import 'package:mgmt_template/features/budget/providers/budget_providers.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';

class MilestoneTrackerPage extends ConsumerWidget {
  const MilestoneTrackerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final companyId = ref.watch(companyBudgetIdProvider);

    final milestonesAsync = ref.watch(budgetMilestonesProvider(companyId));

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.bgMilestoneTitle,
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(l.bgMilestoneSubtitle,
                    style:
                        TextStyle(fontSize: 13, color: Colors.grey[500])),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFB74D).withAlpha(80)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.schedule_rounded, size: 20, color: Color(0xFFE65100)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.bgMilestoneDisclaimer,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: const Color(0xFFE65100).withAlpha(200),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: milestonesAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(l.errorGeneric(e.toString()))),
              data: (milestones) {
                if (milestones.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.flag_outlined,
                            size: 48, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        Text(l.bgMilestoneEmpty,
                            style: TextStyle(
                                fontSize: 14, color: Colors.grey[500])),
                        const SizedBox(height: 6),
                        Text(l.bgMilestoneEmptyHint,
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[400])),
                      ],
                    ),
                  );
                }

                final grouped = _groupByPhase(milestones);
                final achieved =
                    milestones.where((m) => m.isAchieved).length;
                final total = milestones.length;

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Summary bar
                      _SummaryBar(
                        achieved: achieved,
                        total: total,
                        milestones: milestones,
                      ),
                      const SizedBox(height: 24),

                      // Phase sections
                      for (final phase in grouped.entries) ...[
                        _PhaseSection(
                          phaseNumber: phase.key,
                          milestones: phase.value,
                        ),
                        const SizedBox(height: 20),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static Map<int, List<BudgetMilestone>> _groupByPhase(
      List<BudgetMilestone> milestones) {
    final grouped = <int, List<BudgetMilestone>>{};
    for (final m in milestones) {
      grouped.putIfAbsent(m.phaseNumber, () => []).add(m);
    }
    return Map.fromEntries(
        grouped.entries.toList()..sort((a, b) => a.key.compareTo(b.key)));
  }
}

// ══════════════════════════════════════════
//  Summary Bar
// ══════════════════════════════════════════

class _SummaryBar extends StatelessWidget {
  const _SummaryBar({
    required this.achieved,
    required this.total,
    required this.milestones,
  });
  final int achieved;
  final int total;
  final List<BudgetMilestone> milestones;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final atRisk = milestones.where((m) => m.isAtRisk).length;
    final inProgress = milestones
        .where((m) => m.status == MilestoneStatus.inProgress)
        .length;
    final pct = total > 0 ? achieved / total : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color:
                theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          // Progress ring
          SizedBox(
            width: 56,
            height: 56,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: pct,
                  strokeWidth: 5,
                  backgroundColor: Colors.grey.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation(
                    pct >= 1.0
                        ? const Color(0xFF2D6A4F)
                        : pct >= 0.5
                            ? const Color(0xFF1565C0)
                            : const Color(0xFFE65100),
                  ),
                ),
                Text('${(pct * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(width: 20),

          // Stats
          Expanded(
            child: Builder(builder: (context) {
              final l = AppLocalizations.of(context)!;
              return Row(
                children: [
                  _StatChip(
                    label: l.bgCompleted,
                    value: '$achieved/$total',
                    color: const Color(0xFF2D6A4F),
                    icon: Icons.check_circle_rounded,
                  ),
                  const SizedBox(width: 16),
                  _StatChip(
                    label: l.bgInProgress,
                    value: '$inProgress',
                    color: const Color(0xFF1565C0),
                    icon: Icons.pending_rounded,
                  ),
                  const SizedBox(width: 16),
                  _StatChip(
                    label: l.bgAtRisk,
                    value: '$atRisk',
                    color: const Color(0xFFC62828),
                    icon: Icons.warning_rounded,
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label,
                style: TextStyle(fontSize: 10, color: Colors.grey[500])),
            Text(value,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: color)),
          ],
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════
//  Phase Section
// ══════════════════════════════════════════

class _PhaseSection extends StatelessWidget {
  const _PhaseSection({
    required this.phaseNumber,
    required this.milestones,
  });
  final int phaseNumber;
  final List<BudgetMilestone> milestones;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final achieved = milestones.where((m) => m.isAchieved).length;
    final total = milestones.length;

    final phaseLabel = switch (phaseNumber) {
      1 => l.bgPhase1,
      2 => l.bgPhase2,
      3 => l.bgPhase3,
      _ => l.bgPhaseN(phaseNumber),
    };

    final phaseColor = switch (phaseNumber) {
      1 => const Color(0xFFE65100),
      2 => const Color(0xFF1565C0),
      3 => const Color(0xFF2D6A4F),
      _ => Colors.grey,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Phase header
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: phaseColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border:
                Border.all(color: phaseColor.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Icon(Icons.flag_rounded, size: 18, color: phaseColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(phaseLabel,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: phaseColor)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: phaseColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('$achieved/$total',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: phaseColor)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Milestone cards
        for (final m in milestones) ...[
          _MilestoneCard(milestone: m, phaseColor: phaseColor),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

// ══════════════════════════════════════════
//  Milestone Card
// ══════════════════════════════════════════

class _MilestoneCard extends StatelessWidget {
  const _MilestoneCard({
    required this.milestone,
    required this.phaseColor,
  });
  final BudgetMilestone milestone;
  final Color phaseColor;

  static final _dateFmt = DateFormat('dd MMM yyyy', 'it_IT');
  static final _numFmt = NumberFormat('#,##0.##', 'it_IT');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final m = milestone;

    final statusColor = switch (m.status) {
      MilestoneStatus.achieved => const Color(0xFF2D6A4F),
      MilestoneStatus.inProgress => const Color(0xFF1565C0),
      MilestoneStatus.atRisk => const Color(0xFFC62828),
      MilestoneStatus.notStarted => Colors.grey,
    };

    final statusIcon = switch (m.status) {
      MilestoneStatus.achieved => Icons.check_circle_rounded,
      MilestoneStatus.inProgress => Icons.pending_rounded,
      MilestoneStatus.atRisk => Icons.warning_rounded,
      MilestoneStatus.notStarted => Icons.radio_button_unchecked,
    };

    final statusLabel = switch (m.status) {
      MilestoneStatus.achieved => l.bgAchieved,
      MilestoneStatus.inProgress => l.bgInProgress,
      MilestoneStatus.atRisk => l.bgAtRisk,
      MilestoneStatus.notStarted => l.bgNotStarted,
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: m.isAchieved
              ? statusColor.withValues(alpha: 0.3)
              : theme.colorScheme.outlineVariant.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(statusIcon, size: 18, color: statusColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(m.description,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      decoration: m.isAchieved
                          ? TextDecoration.lineThrough
                          : null,
                      color: m.isAchieved ? Colors.grey[500] : null,
                    )),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(statusLabel,
                    style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: statusColor)),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Progress bar
          if (m.targetValue > 0) ...[
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: m.progress,
                      minHeight: 6,
                      backgroundColor:
                          Colors.grey.withValues(alpha: 0.12),
                      valueColor:
                          AlwaysStoppedAnimation(statusColor),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text('${(m.progress * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: statusColor)),
              ],
            ),
            const SizedBox(height: 6),
          ],

          // Details row
          Row(
            children: [
              if (m.targetValue > 0) ...[
                Text(l.bgCurrent,
                    style: TextStyle(
                        fontSize: 10, color: Colors.grey[500])),
                Text(_numFmt.format(m.actualValue),
                    style: const TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w600)),
                Text(' / ${_numFmt.format(m.targetValue)}',
                    style: TextStyle(
                        fontSize: 10, color: Colors.grey[500])),
                const SizedBox(width: 12),
              ],
              Text(l.bgMetricLabelColon,
                  style:
                      TextStyle(fontSize: 10, color: Colors.grey[500])),
              Text(m.metricKey,
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600])),
              const Spacer(),
              if (m.targetDate != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calendar_today,
                        size: 11, color: Colors.grey[400]),
                    const SizedBox(width: 4),
                    Text(_dateFmt.format(m.targetDate!),
                        style: TextStyle(
                            fontSize: 10, color: Colors.grey[500])),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
