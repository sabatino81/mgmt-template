import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mgmt_template/core/widgets/form/form.dart';

class DataRoomMercatoPage extends ConsumerWidget {
  const DataRoomMercatoPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    const color = Color(0xFFFF9800);

    final documents = <Map<String, dynamic>>[
      {'name': 'TAM/SAM/SOM Analysis', 'type': 'PDF', 'icon': Icons.public},
      {'name': 'Competitive Landscape', 'type': 'PDF', 'icon': Icons.compare},
      {'name': 'Market Research - Agri-Food Italy', 'type': 'PDF', 'icon': Icons.search},
      {'name': 'Consumer Survey Results (n=1200)', 'type': 'PDF', 'icon': Icons.poll},
      {'name': 'Go-to-Market Strategy', 'type': 'PDF', 'icon': Icons.rocket_launch},
      {'name': 'Pricing Strategy & Elasticity', 'type': 'XLSX', 'icon': Icons.table_chart},
      {'name': 'Partnership Pipeline', 'type': 'PDF', 'icon': Icons.handshake},
      {'name': 'Regolamentazione Settore', 'type': 'PDF', 'icon': Icons.gavel},
      {'name': 'Trend Report Food-Tech 2026', 'type': 'PDF', 'icon': Icons.trending_up},
    ];

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormHeader(
              title: 'Mercato',

              icon: Icons.store,
              gradientColors: [color, color.withAlpha(150)],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 48),
              child: Text('Analisi di mercato e competitiva',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: colorScheme.onSurfaceVariant)),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 48, top: 4),
              child: Text('${documents.length} documenti',
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w500)),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: colorScheme.outlineVariant),
              ),
              child: Column(
                children: documents
                    .map((doc) => ListTile(
                          leading:
                              Icon(doc['icon'] as IconData, color: color),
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
                                        ?.copyWith(
                                            fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon:
                                    const Icon(Icons.download, size: 20),
                                onPressed: () {},
                              ),
                            ],
                          ),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
