import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mgmt_template/features/simulatore/engine/simulator_engine.dart';
import 'package:mgmt_template/features/simulatore/models/growth_scenario.dart';
import 'package:mgmt_template/features/simulatore/providers/simulator_providers.dart';
import 'package:mgmt_template/core/widgets/animated/animated.dart';
import 'package:mgmt_template/core/widgets/form/form.dart';

class ScenarioBuilderPage extends ConsumerWidget {
  const ScenarioBuilderPage({super.key});

  static final _eurFormat = NumberFormat.currency(
    locale: 'it_IT',
    symbol: '\u20AC',
    decimalDigits: 0,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final GrowthScenario scenario = ref.watch(activeScenarioProvider);
    final List<YearlyProjection> projections =
        ref.watch(yearlyProjectionsProvider);
    final int? breakEvenMonth = ref.watch(breakEvenMonthProvider);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormHeader(
              title: 'Scenario Builder',

              icon: Icons.science,
            ),
            const SizedBox(height: 8),
            Text(
              'Costruisci e confronta scenari di crescita',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),

            // Preset buttons
            Row(
              children: [
                Expanded(
                  child: _PresetButton(
                    label: 'Conservativo',
                    icon: Icons.shield,
                    isSelected: scenario.name == 'Conservative',
                    color: Colors.blue,
                    onTap: () => ref
                        .read(activeScenarioProvider.notifier)
                        .selectPreset('conservative'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PresetButton(
                    label: 'Base',
                    icon: Icons.balance,
                    isSelected: scenario.name == 'Base',
                    color: const Color(0xFF4CAF50),
                    onTap: () => ref
                        .read(activeScenarioProvider.notifier)
                        .selectPreset('base'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PresetButton(
                    label: 'Ottimistico',
                    icon: Icons.rocket_launch,
                    isSelected: scenario.name == 'Optimistic',
                    color: Colors.amber.shade700,
                    onTap: () => ref
                        .read(activeScenarioProvider.notifier)
                        .selectPreset('optimistic'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Utenti section
            FormSectionHeader(title: 'Utenti', icon: Icons.people),
            _SliderRow(
              label: 'Crescita Utenti Annuale',
              value: scenario.userGrowthRate * 100,
              min: 5,
              max: 300,
              suffix: '%',
              onChanged: (v) => ref
                  .read(activeScenarioProvider.notifier)
                  .updateUserGrowth(v),
            ),
            _SliderRow(
              label: 'Churn Mensile',
              value: scenario.monthlyChurn * 100,
              min: 1,
              max: 10,
              suffix: '%',
              onChanged: (v) =>
                  ref.read(activeScenarioProvider.notifier).updateChurn(v),
            ),
            _SliderRow(
              label: 'Utenti Anno 1',
              value: scenario.usersYear1.toDouble(),
              min: 100,
              max: 5000,
              suffix: '',
              divisions: 49,
              onChanged: (v) => ref
                  .read(activeScenarioProvider.notifier)
                  .updateInitialUsers(v),
            ),
            const SizedBox(height: 24),

            // Revenue section
            FormSectionHeader(title: 'Revenue', icon: Icons.euro),
            _SliderRow(
              label: 'ARPU Mensile D2C',
              value: scenario.avgMonthlyPriceD2C,
              min: 5,
              max: 50,
              suffix: '\u20AC',
              onChanged: (v) =>
                  ref.read(activeScenarioProvider.notifier).updateArpu(v),
            ),
            const SizedBox(height: 24),

            // Costi section
            FormSectionHeader(title: 'Costi', icon: Icons.account_balance_wallet),
            _SliderRow(
              label: 'CAC D2C',
              value: scenario.cacD2C,
              min: 10,
              max: 100,
              suffix: '\u20AC',
              onChanged: (v) =>
                  ref.read(activeScenarioProvider.notifier).updateCac(v),
            ),
            _SliderRow(
              label: 'Costi Fissi Mensili',
              value: scenario.monthlyFixedCosts,
              min: 5000,
              max: 100000,
              suffix: '\u20AC',
              divisions: 95,
              onChanged: (v) => ref
                  .read(activeScenarioProvider.notifier)
                  .updateFixedCosts(v),
            ),
            _SliderRow(
              label: 'Gross Margin D2C',
              value: scenario.grossMarginD2C * 100,
              min: 40,
              max: 90,
              suffix: '%',
              onChanged: (v) => ref
                  .read(activeScenarioProvider.notifier)
                  .updateGrossMargin(v),
            ),
            const SizedBox(height: 32),

            // Output panel
            Text(
              'Proiezione P&L (5 Anni)',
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
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStatePropertyAll(
                    colorScheme.primaryContainer.withAlpha(80),
                  ),
                  columns: const [
                    DataColumn(label: Text('Anno')),
                    DataColumn(label: Text('Utenti'), numeric: true),
                    DataColumn(label: Text('Revenue'), numeric: true),
                    DataColumn(label: Text('Costi'), numeric: true),
                    DataColumn(label: Text('EBITDA'), numeric: true),
                  ],
                  rows: projections.asMap().entries.map((entry) {
                    final int i = entry.key;
                    final YearlyProjection p = entry.value;
                    return DataRow(
                      cells: [
                        DataCell(Text('Anno ${i + 1}')),
                        DataCell(
                            Text(NumberFormat('#,##0').format(p.endUsers))),
                        DataCell(Text(_eurFormat.format(p.totalRevenue))),
                        DataCell(Text(_eurFormat.format(p.opex))),
                        DataCell(Text(
                          _eurFormat.format(p.ebitda),
                          style: TextStyle(
                            color: p.ebitda >= 0
                                ? const Color(0xFF4CAF50)
                                : Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        )),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Summary cards
            LayoutBuilder(
              builder: (context, constraints) {
                final int crossAxisCount = constraints.maxWidth > 700 ? 4 : 2;
                return GridView.count(
                  crossAxisCount: crossAxisCount,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.8,
                  children: [
                    ScaleOnHover(child: _SummaryCard(
                      title: 'Breakeven',
                      value: breakEvenMonth != null
                          ? '$breakEvenMonth mesi'
                          : 'N/A',
                      icon: Icons.trending_flat,
                      color: Colors.blue,
                    )),
                    ScaleOnHover(child: _SummaryCard(
                      title: 'Burn Rate',
                      value: _eurFormat
                          .format(SimulatorEngine.burnRate(scenario)),
                      icon: Icons.local_fire_department,
                      color: Colors.orange,
                    )),
                    ScaleOnHover(child: _SummaryCard(
                      title: 'Runway',
                      value:
                          '${SimulatorEngine.runwayMonths(scenario, 500000).toStringAsFixed(0)} mesi',
                      icon: Icons.access_time,
                      color: const Color(0xFF4CAF50),
                    )),
                    ScaleOnHover(child: _SummaryCard(
                      title: 'Revenue Y5',
                      value: _eurFormat.format(
                        projections.isNotEmpty
                            ? projections.last.totalRevenue
                            : 0,
                      ),
                      icon: Icons.euro,
                      color: Colors.purple,
                    )),
                  ],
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

class _PresetButton extends StatelessWidget {
  const _PresetButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: isSelected ? color.withAlpha(30) : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? color : theme.colorScheme.outlineVariant,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? color : Colors.grey, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected ? color : null,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.suffix,
    required this.onChanged,
    this.divisions,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String suffix;
  final ValueChanged<double> onChanged;
  final int? divisions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final double clampedValue = value.clamp(min, max);
    final String displayValue = clampedValue >= 1000
        ? NumberFormat('#,##0').format(clampedValue)
        : clampedValue.toStringAsFixed(
            clampedValue == clampedValue.roundToDouble() ? 0 : 1);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 180,
            child: Text(label, style: theme.textTheme.bodyMedium),
          ),
          Expanded(
            child: Slider(
              value: clampedValue,
              min: min,
              max: max,
              divisions: divisions ?? (max - min).toInt(),
              onChanged: onChanged,
            ),
          ),
          SizedBox(
            width: 80,
            child: Text(
              '$displayValue$suffix',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: color.withAlpha(20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              title,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
