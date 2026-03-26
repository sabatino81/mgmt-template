import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mgmt_template/core/widgets/animated/animated.dart';

class BoardReportingPage extends ConsumerWidget {
  const BoardReportingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 2,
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
                    'Board Reporting',
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Report mensili e materiali per il board',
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
                Tab(text: 'Monthly Update'),
                Tab(text: 'Board Materials'),
              ],
              labelStyle: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              indicatorSize: TabBarIndicatorSize.label,
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _MonthlyUpdateTab(),
                  _BoardMaterialsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthlyUpdateTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Febbraio 2026',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50).withAlpha(20),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Pubblicato 1 Mar 2026',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: const Color(0xFF4CAF50),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Highlights
          _SectionCard(
            title: 'Highlights',
            color: const Color(0xFF4CAF50),
            icon: Icons.thumb_up,
            children: [
              _BulletPoint(
                text: 'MRR cresciuto del 18% a \u20AC12.4K - in linea con il piano',
                color: const Color(0xFF4CAF50),
              ),
              _BulletPoint(
                text: 'Partnership con 3 nuovi ristoranti stellati a Milano',
                color: const Color(0xFF4CAF50),
              ),
              _BulletPoint(
                text: 'App rating salito a 4.8/5 su App Store',
                color: const Color(0xFF4CAF50),
              ),
              _BulletPoint(
                text: 'Completata integrazione cold-chain tracking',
                color: const Color(0xFF4CAF50),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Lowlights
          _SectionCard(
            title: 'Lowlights & Challenges',
            color: const Color(0xFFFF9800),
            icon: Icons.warning_amber,
            children: [
              _BulletPoint(
                text: 'CAC aumentato del 12% per saturazione canali paid',
                color: const Color(0xFFFF9800),
              ),
              _BulletPoint(
                text: 'Ritardo di 2 settimane nel rilascio feature B2B',
                color: const Color(0xFFFF9800),
              ),
              _BulletPoint(
                text: 'Churn in leggero aumento tra gli utenti acquisiti in Q3',
                color: const Color(0xFFFF9800),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // KPI Table
          Card(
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
                    'KPI Principali',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStatePropertyAll(
                        colorScheme.primaryContainer.withAlpha(80),
                      ),
                      columns: const [
                        DataColumn(label: Text('KPI')),
                        DataColumn(label: Text('Target'), numeric: true),
                        DataColumn(label: Text('Actual'), numeric: true),
                        DataColumn(label: Text('vs Target'), numeric: true),
                      ],
                      rows: [
                        _kpiRow('MRR', '\u20AC11K', '\u20AC12.4K', '+12.7%', true),
                        _kpiRow('Active Users', '1,700', '1,847', '+8.6%', true),
                        _kpiRow('Churn', '3.0%', '3.2%', '+0.2pp', false),
                        _kpiRow('CAC', '\u20AC38', '\u20AC42', '+10.5%', false),
                        _kpiRow('NPS', '65', '72', '+10.8%', true),
                        _kpiRow('Orders/Month', '450', '520', '+15.6%', true),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Cash position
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
                    'Posizione di Cassa',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _CashMetric(
                          label: 'Cash in Bank',
                          value: '\u20AC392K',
                          icon: Icons.account_balance,
                        ),
                      ),
                      Expanded(
                        child: _CashMetric(
                          label: 'Burn Rate',
                          value: '\u20AC28K/mo',
                          icon: Icons.local_fire_department,
                        ),
                      ),
                      Expanded(
                        child: _CashMetric(
                          label: 'Runway',
                          value: '14 mesi',
                          icon: Icons.access_time,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Priorities
          _SectionCard(
            title: 'Priorit\u00E0 Prossimo Mese',
            color: colorScheme.primary,
            icon: Icons.flag,
            children: [
              _BulletPoint(
                text: 'Lancio canale B2B per ristoranti (target: 10 onboarding)',
                color: colorScheme.primary,
              ),
              _BulletPoint(
                text: 'Riduzione CAC tramite referral program',
                color: colorScheme.primary,
              ),
              _BulletPoint(
                text: 'Completamento integrazione pagamenti ricorrenti',
                color: colorScheme.primary,
              ),
              _BulletPoint(
                text: 'Kick-off campagna estiva "Orto in Citt\u00E0"',
                color: colorScheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  DataRow _kpiRow(
      String kpi, String target, String actual, String vs, bool positive) {
    return DataRow(cells: [
      DataCell(Text(kpi, style: const TextStyle(fontWeight: FontWeight.w500))),
      DataCell(Text(target)),
      DataCell(Text(actual, style: const TextStyle(fontWeight: FontWeight.w600))),
      DataCell(Text(
        vs,
        style: TextStyle(
          color: positive ? const Color(0xFF4CAF50) : const Color(0xFFEF5350),
          fontWeight: FontWeight.w600,
        ),
      )),
    ]);
  }
}

class _BoardMaterialsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final materials = [
      {'name': 'Board Deck Q4 2025', 'type': 'PPTX', 'date': '15 Gen 2026'},
      {'name': 'Board Deck Q1 2026', 'type': 'PPTX', 'date': '1 Mar 2026'},
      {'name': 'Minutes Board Meeting - Gen 2026', 'type': 'PDF', 'date': '20 Gen 2026'},
      {'name': 'Minutes Board Meeting - Feb 2026', 'type': 'PDF', 'date': '22 Feb 2026'},
      {'name': 'Budget Approvato 2026', 'type': 'XLSX', 'date': '15 Gen 2026'},
      {'name': 'Strategic Plan 2026-2028', 'type': 'PDF', 'date': '15 Gen 2026'},
      {'name': 'Investor Update Template', 'type': 'DOCX', 'date': '1 Gen 2026'},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        child: Column(
          children: materials
              .map((doc) => ListTile(
                    leading: Icon(
                      Icons.description,
                      color: colorScheme.primary,
                    ),
                    title: Text(
                      doc['name']!,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(doc['date']!),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            doc['type']!,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.download, size: 20),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ))
              .toList(),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.color,
    required this.icon,
    required this.children,
  });

  final String title;
  final Color color;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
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
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _BulletPoint extends StatelessWidget {
  const _BulletPoint({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _CashMetric extends StatelessWidget {
  const _CashMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ScaleOnHover(
      child: Column(
        children: [
          Icon(icon, color: colorScheme.primary, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
