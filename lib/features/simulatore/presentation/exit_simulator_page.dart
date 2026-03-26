import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mgmt_template/features/simulatore/models/exit_params.dart';
import 'package:mgmt_template/features/simulatore/providers/simulator_providers.dart';
import 'package:mgmt_template/core/widgets/form/form.dart';

class ExitSimulatorPage extends ConsumerWidget {
  const ExitSimulatorPage({super.key});

  static final _eurFormat = NumberFormat.currency(
    locale: 'it_IT',
    symbol: '\u20AC',
    decimalDigits: 0,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final ExitParams exitParams = ref.watch(exitParamsProvider);
    final List<ExitValuation> valuations = ref.watch(exitValuationsProvider);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormHeader(
              title: 'Exit Simulator',

              icon: Icons.exit_to_app,
            ),
            const SizedBox(height: 8),
            Text(
              'Simula scenari di exit e distribuzione dei proventi',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),

            // Exit year slider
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Anno di Exit',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Anno ${exitParams.exitYear}',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: exitParams.exitYear.toDouble(),
                      min: 3,
                      max: 7,
                      divisions: 4,
                      label: 'Anno ${exitParams.exitYear}',
                      onChanged: (v) => ref
                          .read(exitParamsProvider.notifier)
                          .updateExitYear(v.round()),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Anno 3', style: theme.textTheme.bodySmall),
                        Text('Anno 7', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Valuation method cards
            Text(
              'Metodi di Valutazione',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ...valuations.map((ExitValuation valuation) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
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
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                valuation.method,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                _eurFormat.format(valuation.value),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text('Multiplo: ',
                                  style: theme.textTheme.bodyMedium),
                              Text(
                                '${valuation.multiple.toStringAsFixed(1)}x',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text('Base: ',
                                  style: theme.textTheme.bodyMedium),
                              Text(
                                _eurFormat.format(valuation.baseMetric),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                )),
            const SizedBox(height: 24),

            // Waterfall visualization
            Text(
              'Waterfall di Distribuzione',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  height: 200,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _WaterfallBar(
                        label: 'Liquidation\nPref.',
                        value: 0.25,
                        color: const Color(0xFFEF5350),
                      ),
                      const SizedBox(width: 8),
                      _WaterfallBar(
                        label: 'Investitori\nSeed',
                        value: 0.20,
                        color: const Color(0xFF42A5F5),
                      ),
                      const SizedBox(width: 8),
                      _WaterfallBar(
                        label: 'Investitori\nSeries A',
                        value: 0.30,
                        color: const Color(0xFF66BB6A),
                      ),
                      const SizedBox(width: 8),
                      _WaterfallBar(
                        label: 'Fondatori',
                        value: 0.55,
                        color: const Color(0xFFFFB74D),
                      ),
                      const SizedBox(width: 8),
                      _WaterfallBar(
                        label: 'ESOP',
                        value: 0.10,
                        color: const Color(0xFFAB47BC),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Liquidation preference & founder bonus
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
                      'Opzioni Avanzate',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Text('Liquidation Preference: ',
                            style: theme.textTheme.bodyMedium),
                        const SizedBox(width: 12),
                        SegmentedButton<double>(
                          segments: const [
                            ButtonSegment(value: 1.0, label: Text('1x')),
                            ButtonSegment(value: 1.5, label: Text('1.5x')),
                            ButtonSegment(value: 2.0, label: Text('2x')),
                          ],
                          selected: {exitParams.liquidationPreference},
                          onSelectionChanged: (v) => ref
                              .read(exitParamsProvider.notifier)
                              .updateLiquidationPreference(v.first),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ModernSwitchTile(
                      title: 'Founder Bonus',
                      subtitle: 'Bonus extra al raggiungimento della soglia',
                      value: exitParams.founderBonusEnabled,
                      onChanged: (bool v) => ref.read(exitParamsProvider.notifier).toggleFounderBonus(v),
                      icon: Icons.card_giftcard,
                    ),
                    if (exitParams.founderBonusEnabled) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Bonus: ${exitParams.founderBonusPercent.toStringAsFixed(0)}%',
                                  style: theme.textTheme.bodyMedium,
                                ),
                                Slider(
                                  value: exitParams.founderBonusPercent.clamp(1, 10),
                                  min: 1,
                                  max: 10,
                                  divisions: 9,
                                  onChanged: (double v) => ref
                                      .read(exitParamsProvider.notifier)
                                      .updateFounderBonusPercent(v),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Soglia: ${_eurFormat.format(exitParams.founderBonusThreshold)}',
                                  style: theme.textTheme.bodyMedium,
                                ),
                                Slider(
                                  value: exitParams.founderBonusThreshold,
                                  min: 5000000,
                                  max: 30000000,
                                  divisions: 25,
                                  onChanged: (double v) => ref
                                      .read(exitParamsProvider.notifier)
                                      .updateFounderBonusThreshold(v),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _WaterfallBar extends StatelessWidget {
  const _WaterfallBar({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            '${(value * 100).toStringAsFixed(0)}%',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 160 * value,
            decoration: BoxDecoration(
              color: color,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(6)),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: theme.textTheme.labelSmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
