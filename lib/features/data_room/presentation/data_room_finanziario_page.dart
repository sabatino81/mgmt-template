import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mgmt_template/core/widgets/form/form.dart';

class DataRoomFinanziarioPage extends ConsumerWidget {
  const DataRoomFinanziarioPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    const color = Color(0xFF26A69A);

    final documents = <Map<String, dynamic>>[
      {'name': 'Business Plan 2026-2030', 'type': 'XLSX', 'icon': Icons.table_chart},
      {'name': 'Bilancio 2025', 'type': 'PDF', 'icon': Icons.description},
      {'name': 'Bilancio 2024', 'type': 'PDF', 'icon': Icons.description},
      {'name': 'Financial Model', 'type': 'XLSX', 'icon': Icons.table_chart},
      {'name': 'P&L Proiezione 5 Anni', 'type': 'XLSX', 'icon': Icons.table_chart},
      {'name': 'Cash Flow Statement', 'type': 'PDF', 'icon': Icons.description},
      {'name': 'Unit Economics Analysis', 'type': 'PDF', 'icon': Icons.analytics},
      {'name': 'Cap Table Attuale', 'type': 'XLSX', 'icon': Icons.table_chart},
      {'name': 'Use of Funds', 'type': 'PDF', 'icon': Icons.account_balance_wallet},
      {'name': 'Fatture Principali Clienti', 'type': 'ZIP', 'icon': Icons.folder_zip},
      {'name': 'Report Commercialista Q4 2025', 'type': 'PDF', 'icon': Icons.description},
      {'name': 'Budget Marketing 2026', 'type': 'XLSX', 'icon': Icons.table_chart},
    ];

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DataRoomHeader(
              title: 'Finanziario',
              subtitle: 'Bilanci, proiezioni e modelli finanziari',
              icon: Icons.account_balance,
              color: color,
              docCount: documents.length,
            ),
            const SizedBox(height: 24),
            _DocumentList(documents: documents, color: color),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _DataRoomHeader extends StatelessWidget {
  const _DataRoomHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.docCount,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final int docCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormHeader(
          title: title,

          icon: icon,
          gradientColors: [color, color.withAlpha(150)],
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 48),
          child: Text(subtitle,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 48, top: 4),
          child: Text('$docCount documenti',
              style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary, fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }
}

class _DocumentList extends StatelessWidget {
  const _DocumentList({required this.documents, required this.color});

  final List<Map<String, dynamic>> documents;
  final Color color;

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
      child: Column(
        children: documents
            .map((doc) => ListTile(
                  leading: Icon(doc['icon'] as IconData, color: color),
                  title: Text(doc['name'] as String,
                      style: theme.textTheme.bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w500)),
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
                        child: Text(doc['type'] as String,
                            style: theme.textTheme.labelSmall
                                ?.copyWith(fontWeight: FontWeight.w600)),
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
    );
  }
}
