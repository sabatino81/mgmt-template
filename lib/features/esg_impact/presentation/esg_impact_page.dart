import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mgmt_template/core/widgets/animated/animated.dart';

class EsgImpactPage extends ConsumerWidget {
  const EsgImpactPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ESG & Impact',
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Misura l\'impatto ambientale, sociale e di governance',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TabBar(
              tabs: const [
                Tab(text: 'Dashboard Impatto'),
                Tab(text: 'Il Tuo Impatto'),
                Tab(text: 'Comparables Impact'),
              ],
              labelStyle: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              indicatorSize: TabBarIndicatorSize.label,
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _DashboardImpattoTab(),
                  _IlTuoImpattoTab(),
                  _ComparablesImpactTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardImpattoTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 800 ? 4 : 2;
              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.3,
                children: const [
                  _EsgKpiCard(
                    icon: Icons.co2,
                    title: 'CO2 Risparmiata',
                    value: '12.4 ton',
                    trend: '-18%',
                    trendUp: true,
                    color: Color(0xFF4CAF50),
                  ),
                  _EsgKpiCard(
                    icon: Icons.route,
                    title: 'Km Filiera',
                    value: '45 km',
                    trend: 'vs 1200 km media',
                    trendUp: true,
                    color: Color(0xFF66BB6A),
                  ),
                  _EsgKpiCard(
                    icon: Icons.water_drop,
                    title: 'Acqua Risparmiata',
                    value: '8,500 L',
                    trend: '-22%',
                    trendUp: true,
                    color: Color(0xFF42A5F5),
                  ),
                  _EsgKpiCard(
                    icon: Icons.agriculture,
                    title: 'Produttori Locali',
                    value: '47',
                    trend: '+12 YoY',
                    trendUp: true,
                    color: Color(0xFF8D6E63),
                  ),
                  _EsgKpiCard(
                    icon: Icons.euro,
                    title: 'Reddito Generato',
                    value: '\u20AC285K',
                    trend: '+45% YoY',
                    trendUp: true,
                    color: Color(0xFFFFB74D),
                  ),
                  _EsgKpiCard(
                    icon: Icons.family_restroom,
                    title: 'Famiglie Supportate',
                    value: '47',
                    trend: '+12 nuove',
                    trendUp: true,
                    color: Color(0xFFEF5350),
                  ),
                  _EsgKpiCard(
                    icon: Icons.verified,
                    title: 'ESRS Score',
                    value: 'A+',
                    trend: 'Top 5% settore',
                    trendUp: true,
                    color: Color(0xFF9C27B0),
                  ),
                  _EsgKpiCard(
                    icon: Icons.recycling,
                    title: 'Packaging Riciclabile',
                    value: '98%',
                    trend: '+3% vs 2025',
                    trendUp: true,
                    color: Color(0xFF26A69A),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          Text(
            'Trend CO2 Risparmiata (mensile)',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.show_chart,
                    size: 40, color: const Color(0xFF4CAF50)),
                const SizedBox(height: 8),
                Text('Grafico trend CO2',
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IlTuoImpattoTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 2,
            color: const Color(0xFF33691E).withAlpha(20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Con il tuo investimento di \u20AC500.000...',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF33691E),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _ImpactRow(
                    icon: Icons.co2,
                    label: 'Contribuirai a risparmiare',
                    value: '6.2 tonnellate di CO2/anno',
                    color: const Color(0xFF4CAF50),
                  ),
                  const SizedBox(height: 16),
                  _ImpactRow(
                    icon: Icons.agriculture,
                    label: 'Sosterrai direttamente',
                    value: '23 produttori locali',
                    color: const Color(0xFF8D6E63),
                  ),
                  const SizedBox(height: 16),
                  _ImpactRow(
                    icon: Icons.family_restroom,
                    label: 'Genererai reddito per',
                    value: '23 famiglie in aree rurali',
                    color: const Color(0xFFEF5350),
                  ),
                  const SizedBox(height: 16),
                  _ImpactRow(
                    icon: Icons.water_drop,
                    label: 'Risparmierai',
                    value: '4,250 litri di acqua/anno',
                    color: const Color(0xFF42A5F5),
                  ),
                  const SizedBox(height: 16),
                  _ImpactRow(
                    icon: Icons.local_shipping,
                    label: 'Ridurrai i km della filiera di',
                    value: '96% rispetto alla GDO tradizionale',
                    color: const Color(0xFF66BB6A),
                  ),
                  const SizedBox(height: 16),
                  _ImpactRow(
                    icon: Icons.eco,
                    label: 'Preserverai',
                    value: '12 ettari di biodiversit\u00E0 locale',
                    color: const Color(0xFF558B2F),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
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
                    'Certificato di Impatto',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Riceverai un certificato annuale che attesta il tuo impatto positivo, da condividere con i tuoi stakeholder.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.download),
                    label: const Text('Scarica Certificato 2025'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparablesImpactTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Benchmark vs Food-Tech Investments',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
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
                  DataColumn(label: Text('Metrica')),
                  DataColumn(label: Text('Our Company')),
                  DataColumn(label: Text('Media Settore')),
                  DataColumn(label: Text('Top Performer')),
                ],
                rows: [
                  _benchRow('CO2 Saved/\u20ACM', '24.8 ton', '8.2 ton', '31.0 ton'),
                  _benchRow('Km Filiera', '45 km', '450 km', '30 km'),
                  _benchRow('Produttori Supportati', '47', '12', '85'),
                  _benchRow('Water Efficiency', '-22%', '-8%', '-30%'),
                  _benchRow('Packaging Riciclabile', '98%', '62%', '100%'),
                  _benchRow('ESRS Score', 'A+', 'B', 'A+'),
                  _benchRow('Jobs Created/\u20ACM', '18', '6', '25'),
                  _benchRow('Gender Pay Gap', '0%', '12%', '0%'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            elevation: 0,
            color: const Color(0xFF4CAF50).withAlpha(15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Icon(Icons.emoji_events,
                      color: const Color(0xFFFFB74D), size: 40),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Top 10% Impact Score',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF33691E),
                          ),
                        ),
                        Text(
                          'The company ranks in the top 10% of investments for overall ESG impact.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: const Color(0xFF558B2F),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  DataRow _benchRow(String metric, String ours, String avg, String top) {
    return DataRow(cells: [
      DataCell(Text(metric, style: const TextStyle(fontWeight: FontWeight.w500))),
      DataCell(Text(ours,
          style: const TextStyle(
              fontWeight: FontWeight.bold, color: Color(0xFF4CAF50)))),
      DataCell(Text(avg)),
      DataCell(Text(top)),
    ]);
  }
}

class _EsgKpiCard extends StatelessWidget {
  const _EsgKpiCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.trend,
    required this.trendUp,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String value;
  final String trend;
  final bool trendUp;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ScaleOnHover(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 8),
              Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(title,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 4),
              Text(
                trend,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: const Color(0xFF4CAF50),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImpactRow extends StatelessWidget {
  const _ImpactRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withAlpha(30),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.bodySmall),
              Text(
                value,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
