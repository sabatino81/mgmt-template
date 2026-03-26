import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mgmt_template/core/widgets/animated/animated.dart';

class ComparablesPage extends ConsumerWidget {
  const ComparablesPage({super.key});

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
                    'Comparables',
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Exit, round e benchmark di settore',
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
                Tab(text: 'Exit Comparables'),
                Tab(text: 'Round Comparables'),
                Tab(text: 'Unit Economics'),
              ],
              labelStyle: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              indicatorSize: TabBarIndicatorSize.label,
              isScrollable: true,
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _ExitComparablesTab(),
                  _RoundComparablesTab(),
                  _UnitEconomicsBenchmarkTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExitComparablesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Card(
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
              DataColumn(label: Text('Azienda')),
              DataColumn(label: Text('Valutazione'), numeric: true),
              DataColumn(label: Text('Multiplo'), numeric: true),
              DataColumn(label: Text('Acquirente')),
              DataColumn(label: Text('Anno'), numeric: true),
              DataColumn(label: Text('Tipo')),
            ],
            rows: [
              _exitRow('Cortilia', '\u20AC100M', '8.5x', 'P&G Ventures', '2024', 'Acquisition'),
              _exitRow('Tannico', '\u20AC120M', '6.2x', 'Campari Group', '2023', 'Acquisition'),
              _exitRow('Foodspring', '\u20AC85M', '5.8x', 'Mars Inc.', '2022', 'Acquisition'),
              _exitRow('Frescobaldi D2C', '\u20AC45M', '7.0x', 'LVMH', '2024', 'Strategic'),
              _exitRow('Nonna Box (US)', '\u20AC32M', '4.5x', 'HelloFresh', '2023', 'Acqui-hire'),
              _exitRow('Bonativo (DE)', '\u20AC28M', '9.2x', 'REWE Group', '2024', 'Acquisition'),
              _exitRow('CrowdFarming', '\u20AC68M', '5.5x', 'IPO', '2025', 'IPO'),
              _exitRow('Gorillas Grocery', '\u20AC1.2B', '3.0x', 'Getir', '2022', 'Merger'),
            ],
          ),
        ),
      ),
    );
  }

  DataRow _exitRow(String company, String valuation, String multiple,
      String acquirer, String year, String type) {
    return DataRow(cells: [
      DataCell(Text(company, style: const TextStyle(fontWeight: FontWeight.w600))),
      DataCell(Text(valuation)),
      DataCell(Text(multiple,
          style: const TextStyle(
              fontWeight: FontWeight.bold, color: Color(0xFF4CAF50)))),
      DataCell(Text(acquirer)),
      DataCell(Text(year)),
      DataCell(Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFF42A5F5).withAlpha(20),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(type, style: const TextStyle(fontSize: 12)),
      )),
    ]);
  }
}

class _RoundComparablesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Card(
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
              DataColumn(label: Text('Azienda')),
              DataColumn(label: Text('Round')),
              DataColumn(label: Text('Raccolta'), numeric: true),
              DataColumn(label: Text('Pre-Money'), numeric: true),
              DataColumn(label: Text('Lead Investor')),
              DataColumn(label: Text('Anno'), numeric: true),
            ],
            rows: [
              _roundRow('Cortilia', 'Series B', '\u20AC34M', '\u20AC80M', 'Red Circle', '2023'),
              _roundRow('Soplaya', 'Seed', '\u20AC2.5M', '\u20AC8M', 'P101', '2024'),
              _roundRow('Biorfarm', 'Pre-Seed', '\u20AC500K', '\u20AC2M', 'LVenture', '2022'),
              _roundRow('CrowdFarming', 'Series A', '\u20AC7.5M', '\u20AC25M', 'JME Ventures', '2023'),
              _roundRow('Bonativo', 'Seed', '\u20AC1.8M', '\u20AC6M', 'Cherry Ventures', '2023'),
              _roundRow('Hectare Agritech', 'Series A', '\u20AC5M', '\u20AC18M', 'Astanor', '2024'),
              _roundRow('Local Bounti', 'Series B', '\u20AC12M', '\u20AC45M', 'Cargill', '2023'),
              _roundRow('Nuveen Natural', 'Seed', '\u20AC3M', '\u20AC10M', 'Finistere', '2024'),
            ],
          ),
        ),
      ),
    );
  }

  DataRow _roundRow(String company, String round, String raised,
      String preMoney, String lead, String year) {
    return DataRow(cells: [
      DataCell(Text(company, style: const TextStyle(fontWeight: FontWeight.w600))),
      DataCell(Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFFFB74D).withAlpha(30),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(round, style: const TextStyle(fontSize: 12)),
      )),
      DataCell(Text(raised, style: const TextStyle(fontWeight: FontWeight.w500))),
      DataCell(Text(preMoney)),
      DataCell(Text(lead)),
      DataCell(Text(year)),
    ]);
  }
}

class _UnitEconomicsBenchmarkTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 700 ? 3 : 1;
              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.1,
                children: const [
                  _BenchmarkCard(
                    metric: 'CAC',
                    ours: '\u20AC42',
                    industry: '\u20AC65',
                    better: true,
                    description: 'Costo acquisizione cliente pi\u00F9 basso della media',
                  ),
                  _BenchmarkCard(
                    metric: 'LTV',
                    ours: '\u20AC380',
                    industry: '\u20AC220',
                    better: true,
                    description: 'Lifetime value superiore grazie alla retention',
                  ),
                  _BenchmarkCard(
                    metric: 'LTV/CAC',
                    ours: '9.0x',
                    industry: '3.4x',
                    better: true,
                    description: 'Rapporto eccellente, benchmark >3x',
                  ),
                  _BenchmarkCard(
                    metric: 'Gross Margin',
                    ours: '62%',
                    industry: '45%',
                    better: true,
                    description: 'Margine lordo sopra la media food-tech',
                  ),
                  _BenchmarkCard(
                    metric: 'Churn',
                    ours: '3.2%',
                    industry: '5.8%',
                    better: true,
                    description: 'Churn mensile inferiore alla media',
                  ),
                  _BenchmarkCard(
                    metric: 'Payback',
                    ours: '4.7 mesi',
                    industry: '9.2 mesi',
                    better: true,
                    description: 'Recupero CAC in meno della met\u00E0 del tempo',
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _BenchmarkCard extends StatelessWidget {
  const _BenchmarkCard({
    required this.metric,
    required this.ours,
    required this.industry,
    required this.better,
    required this.description,
  });

  final String metric;
  final String ours;
  final String industry;
  final bool better;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ScaleOnHover(
      child: Card(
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
              Row(
                children: [
                  Text(
                    metric,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    better ? Icons.arrow_upward : Icons.arrow_downward,
                    color: better ? const Color(0xFF4CAF50) : Colors.red,
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          ours,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF4CAF50),
                          ),
                        ),
                        Text('Our Company',
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: colorScheme.outlineVariant,
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          industry,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Text('Media Settore',
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
