import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mgmt_template/features/simulatore/models/cap_table.dart';
import 'package:mgmt_template/features/simulatore/providers/simulator_providers.dart';
import 'package:mgmt_template/core/widgets/form/form.dart';

class CapTablePage extends ConsumerWidget {
  const CapTablePage({super.key});

  static final _eurFormat = NumberFormat.currency(
    locale: 'it_IT',
    symbol: '\u20AC',
    decimalDigits: 0,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final CapTableEvolution evolution = ref.watch(capTableEvolutionProvider);
    final List<CapTableStage> stages = ref.watch(capTableStagesProvider);

    // Compute total founder dilution from first to last stage
    final double firstHolding = stages.isNotEmpty
        ? (stages.first.percentFor('Holding') ?? 100)
        : 100;
    final double lastHolding = stages.length > 1
        ? (stages.last.percentFor('Holding') ?? 100)
        : firstHolding;
    final double totalFounderDilution = firstHolding - lastHolding;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormHeader(
              title: 'Cap Table Evolution',

              icon: Icons.pie_chart,
            ),
            const SizedBox(height: 8),
            Text(
              'Evoluzione della struttura societaria dal pre-seed alla Series A',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),

            // Input sliders
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Parametri Round',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _RoundSlider(
                      label: 'Seed Raise',
                      value: evolution.seedRaise,
                      min: 1000000,
                      max: 5000000,
                      eurFormat: _eurFormat,
                      onChanged: (v) => ref
                          .read(capTableEvolutionProvider.notifier)
                          .updateSeedRaise(v),
                    ),
                    _RoundSlider(
                      label: 'Seed Pre-Money',
                      value: evolution.seedPreMoney,
                      min: 5000000,
                      max: 20000000,
                      eurFormat: _eurFormat,
                      onChanged: (v) => ref
                          .read(capTableEvolutionProvider.notifier)
                          .updateSeedPreMoney(v),
                    ),
                    _RoundSlider(
                      label: 'Series A Raise',
                      value: evolution.seriesARaise,
                      min: 3000000,
                      max: 15000000,
                      eurFormat: _eurFormat,
                      onChanged: (v) => ref
                          .read(capTableEvolutionProvider.notifier)
                          .updateSeriesARaise(v),
                    ),
                    _RoundSlider(
                      label: 'Series A Pre-Money',
                      value: evolution.seriesAPreMoney,
                      min: 15000000,
                      max: 80000000,
                      eurFormat: _eurFormat,
                      onChanged: (v) => ref
                          .read(capTableEvolutionProvider.notifier)
                          .updateSeriesAPreMoney(v),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Total dilution
            Card(
              elevation: 2,
              color: colorScheme.errorContainer.withAlpha(60),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber, color: colorScheme.error),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Diluizione Totale Fondatori',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${totalFounderDilution.toStringAsFixed(1)}% (da 100% a ${lastHolding.toStringAsFixed(1)}%)',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.error,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Cap table stages
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 900) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: stages
                        .map((stage) => Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: _StageCard(stage: stage),
                              ),
                            ))
                        .toList(),
                  );
                }
                return Column(
                  children: stages
                      .map((stage) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _StageCard(stage: stage),
                          ))
                      .toList(),
                );
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _RoundSlider extends StatelessWidget {
  const _RoundSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.eurFormat,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final NumberFormat eurFormat;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: theme.textTheme.bodyMedium),
              Text(
                eurFormat.format(value),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: ((max - min) / 50000).round(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _StageCard extends StatelessWidget {
  const _StageCard({required this.stage});

  final CapTableStage stage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final stageColors = [
      const Color(0xFF4CAF50),
      const Color(0xFF2196F3),
      const Color(0xFFFF9800),
      const Color(0xFF9C27B0),
      Colors.grey,
    ];

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              stage.stageName,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            // Pie chart placeholder
            Container(
              width: double.infinity,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: stage.entries.asMap().entries.map((entry) {
                  final int i = entry.key;
                  final CapTableEntry e = entry.value;
                  return Expanded(
                    flex: (e.percent * 10).round().clamp(1, 100),
                    child: Container(
                      decoration: BoxDecoration(
                        color: stageColors[i % stageColors.length],
                        borderRadius: BorderRadius.horizontal(
                          left: i == 0
                              ? const Radius.circular(8)
                              : Radius.zero,
                          right: i == stage.entries.length - 1
                              ? const Radius.circular(8)
                              : Radius.zero,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: e.percent > 8
                          ? Text(
                              '${e.percent.toStringAsFixed(0)}%',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            )
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            ...stage.entries.asMap().entries.map((entry) {
              final int i = entry.key;
              final CapTableEntry e = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: stageColors[i % stageColors.length],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        e.name,
                        style: theme.textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${e.percent.toStringAsFixed(1)}%',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
