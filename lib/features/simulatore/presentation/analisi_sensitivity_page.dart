import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mgmt_template/core/widgets/animated/animated.dart';
import 'package:mgmt_template/core/widgets/form/form.dart';

class AnalisiSensitivityPage extends ConsumerStatefulWidget {
  const AnalisiSensitivityPage({super.key});

  @override
  ConsumerState<AnalisiSensitivityPage> createState() =>
      _AnalisiSensitivityPageState();
}

class _AnalisiSensitivityPageState
    extends ConsumerState<AnalisiSensitivityPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  // Sensitivity state
  static const _variables = [
    'Churn',
    'Growth',
    'CAC',
    'Price',
    'Exit Multiple',
    'Exit Year',
    'Gross Margin',
  ];

  String _xVariable = 'Growth';
  String _yVariable = 'Exit Multiple';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<List<double>> get _moicMatrix {
    final xIndex = _variables.indexOf(_xVariable);
    final yIndex = _variables.indexOf(_yVariable);
    return List.generate(
      7,
      (row) => List.generate(7, (col) {
        final base = 5.0 + (col - 3) * 1.2 + (row - 3) * 0.8;
        final variation = (xIndex * 0.3 + yIndex * 0.2);
        return (base + variation).clamp(0.5, 18.0);
      }),
    );
  }

  List<String> get _xLabels {
    switch (_xVariable) {
      case 'Churn':
        return ['1%', '2%', '3%', '4%', '5%', '7%', '10%'];
      case 'Growth':
        return ['5%', '10%', '15%', '20%', '25%', '30%', '40%'];
      case 'CAC':
        return ['\u20AC15', '\u20AC25', '\u20AC35', '\u20AC45', '\u20AC55', '\u20AC70', '\u20AC90'];
      case 'Price':
        return ['\u20AC8', '\u20AC12', '\u20AC18', '\u20AC25', '\u20AC32', '\u20AC40', '\u20AC50'];
      case 'Exit Multiple':
        return ['3x', '5x', '7x', '10x', '12x', '15x', '20x'];
      case 'Exit Year':
        return ['Y3', 'Y4', 'Y5', 'Y6', 'Y7', 'Y8', 'Y10'];
      case 'Gross Margin':
        return ['40%', '50%', '55%', '60%', '65%', '70%', '80%'];
      default:
        return List.generate(7, (i) => '${i + 1}');
    }
  }

  List<String> get _yLabels => _xLabels.reversed.toList();

  Color _moicColor(double moic) {
    if (moic < 2) return const Color(0xFFEF5350);
    if (moic < 4) return const Color(0xFFFF7043);
    if (moic < 6) return const Color(0xFFFFB74D);
    if (moic < 8) return const Color(0xFFFFD54F);
    if (moic < 10) return const Color(0xFFAED581);
    if (moic < 13) return const Color(0xFF66BB6A);
    return const Color(0xFF43A047);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FormHeader(
            title: 'Analisi & Sensitivity',

            icon: Icons.analytics,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Metriche di ritorno e analisi di sensitivit\u00E0',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Analisi Ritorno'),
                Tab(text: 'Sensitivity'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAnalisiRitorno(theme, colorScheme),
                _buildSensitivity(theme, colorScheme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Tab 1: Analisi Ritorno ──
  Widget _buildAnalisiRitorno(ThemeData theme, ColorScheme colorScheme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 4 big metric cards
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 800 ? 4 : 2;
              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.2,
                children: [
                  ScaleOnHover(
                    child: _BigMetricCard(
                      title: 'MOIC',
                      value: '7.5x',
                      subtitle: 'Multiple on Invested Capital',
                      icon: Icons.trending_up,
                      color: const Color(0xFF4CAF50),
                    ),
                  ),
                  ScaleOnHover(
                    child: _BigMetricCard(
                      title: 'IRR',
                      value: '68%',
                      subtitle: 'Internal Rate of Return',
                      icon: Icons.show_chart,
                      color: const Color(0xFF2196F3),
                    ),
                  ),
                  ScaleOnHover(
                    child: _BigMetricCard(
                      title: 'DPI',
                      value: '5.2x',
                      subtitle: 'Distributed to Paid-In',
                      icon: Icons.account_balance_wallet,
                      color: const Color(0xFFFF9800),
                    ),
                  ),
                  ScaleOnHover(
                    child: _BigMetricCard(
                      title: 'Anni',
                      value: '4.5',
                      subtitle: 'Tempo al Ritorno',
                      icon: Icons.access_time,
                      color: const Color(0xFF9C27B0),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 32),

          // 3 scenario comparison
          Text(
            'Confronto Scenari',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 700) {
                return const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _ScenarioColumn(
                        title: 'Conservativo',
                        color: Color(0xFF42A5F5),
                        moic: '3.2x',
                        irr: '35%',
                        dpi: '2.5x',
                        years: '5.5',
                        exitValue: '\u20AC8M',
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _ScenarioColumn(
                        title: 'Base',
                        color: Color(0xFF66BB6A),
                        moic: '7.5x',
                        irr: '68%',
                        dpi: '5.2x',
                        years: '4.5',
                        exitValue: '\u20AC15M',
                        highlighted: true,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _ScenarioColumn(
                        title: 'Ottimistico',
                        color: Color(0xFFFFB74D),
                        moic: '15.0x',
                        irr: '112%',
                        dpi: '12.0x',
                        years: '3.5',
                        exitValue: '\u20AC35M',
                      ),
                    ),
                  ],
                );
              }
              return const Column(
                children: [
                  _ScenarioColumn(
                    title: 'Conservativo',
                    color: Color(0xFF42A5F5),
                    moic: '3.2x',
                    irr: '35%',
                    dpi: '2.5x',
                    years: '5.5',
                    exitValue: '\u20AC8M',
                  ),
                  SizedBox(height: 12),
                  _ScenarioColumn(
                    title: 'Base',
                    color: Color(0xFF66BB6A),
                    moic: '7.5x',
                    irr: '68%',
                    dpi: '5.2x',
                    years: '4.5',
                    exitValue: '\u20AC15M',
                    highlighted: true,
                  ),
                  SizedBox(height: 12),
                  _ScenarioColumn(
                    title: 'Ottimistico',
                    color: Color(0xFFFFB74D),
                    moic: '15.0x',
                    irr: '112%',
                    dpi: '12.0x',
                    years: '3.5',
                    exitValue: '\u20AC35M',
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 32),

          // Bar chart
          Text(
            'Confronto Visivo MOIC',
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
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                height: 200,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: const [
                    _BarColumn(
                      label: 'Conservativo',
                      value: 3.2,
                      maxValue: 15,
                      color: Color(0xFF42A5F5),
                    ),
                    _BarColumn(
                      label: 'Base',
                      value: 7.5,
                      maxValue: 15,
                      color: Color(0xFF66BB6A),
                    ),
                    _BarColumn(
                      label: 'Ottimistico',
                      value: 15.0,
                      maxValue: 15,
                      color: Color(0xFFFFB74D),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ── Tab 2: Sensitivity ──
  Widget _buildSensitivity(ThemeData theme, ColorScheme colorScheme) {
    final matrix = _moicMatrix;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Variable selectors
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: ModernDropdown<String>(
                      value: _xVariable,
                      label: 'Asse X (colonne)',
                      items: _variables
                          .where((v) => v != _yVariable)
                          .map((v) => DropdownMenuItem(
                              value: v, child: Text(v)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _xVariable = v);
                      },
                      allowClear: false,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ModernDropdown<String>(
                      value: _yVariable,
                      label: 'Asse Y (righe)',
                      items: _variables
                          .where((v) => v != _xVariable)
                          .map((v) => DropdownMenuItem(
                              value: v, child: Text(v)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _yVariable = v);
                      },
                      allowClear: false,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              _LegendChip(color: Color(0xFFEF5350), label: '<2x'),
              _LegendChip(color: Color(0xFFFF7043), label: '2-4x'),
              _LegendChip(color: Color(0xFFFFB74D), label: '4-6x'),
              _LegendChip(color: Color(0xFFFFD54F), label: '6-8x'),
              _LegendChip(color: Color(0xFFAED581), label: '8-10x'),
              _LegendChip(color: Color(0xFF66BB6A), label: '10-13x'),
              _LegendChip(color: Color(0xFF43A047), label: '>13x'),
            ],
          ),
          const SizedBox(height: 16),

          // Heatmap matrix
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 60),
                      child: Text(
                        _xVariable,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        SizedBox(
                          width: 60,
                          child: Text(
                            '$_yVariable \u2193',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        ..._xLabels.map((label) => SizedBox(
                              width: 64,
                              child: Text(
                                label,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            )),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ...matrix.asMap().entries.map((rowEntry) {
                      final rowIndex = rowEntry.key;
                      final row = rowEntry.value;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 60,
                              child: Text(
                                _yLabels[rowIndex],
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            ...row.map((moic) => Container(
                                  width: 64,
                                  height: 40,
                                  margin: const EdgeInsets.all(1),
                                  decoration: BoxDecoration(
                                    color: _moicColor(moic),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${moic.toStringAsFixed(1)}x',
                                    style:
                                        theme.textTheme.bodySmall?.copyWith(
                                      color: moic < 4
                                          ? Colors.white
                                          : Colors.black87,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 11,
                                    ),
                                  ),
                                )),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ── Shared widgets ──

class _BigMetricCard extends StatelessWidget {
  const _BigMetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withAlpha(30),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              subtitle,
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

class _ScenarioColumn extends StatelessWidget {
  const _ScenarioColumn({
    required this.title,
    required this.color,
    required this.moic,
    required this.irr,
    required this.dpi,
    required this.years,
    required this.exitValue,
    this.highlighted = false,
  });

  final String title;
  final Color color;
  final String moic;
  final String irr;
  final String dpi;
  final String years;
  final String exitValue;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: highlighted ? 4 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: highlighted ? color : theme.colorScheme.outlineVariant,
          width: highlighted ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                if (highlighted) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.withAlpha(30),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'ATTUALE',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            _MetricLine(label: 'MOIC', value: moic),
            _MetricLine(label: 'IRR', value: irr),
            _MetricLine(label: 'DPI', value: dpi),
            _MetricLine(label: 'Anni', value: years),
            const Divider(height: 20),
            _MetricLine(label: 'Exit Value', value: exitValue, bold: true),
          ],
        ),
      ),
    );
  }
}

class _MetricLine extends StatelessWidget {
  const _MetricLine({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyMedium),
          Text(
            value,
            style: bold
                ? theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  )
                : theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
          ),
        ],
      ),
    );
  }
}

class _BarColumn extends StatelessWidget {
  const _BarColumn({
    required this.label,
    required this.value,
    required this.maxValue,
    required this.color,
  });

  final String label;
  final double value;
  final double maxValue;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = value / maxValue;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              '${value.toStringAsFixed(1)}x',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              height: 150 * ratio,
              decoration: BoxDecoration(
                color: color,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(8)),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 3),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
