import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mgmt_template/core/widgets/form/form.dart';

class DataRoomProdottoPage extends ConsumerWidget {
  const DataRoomProdottoPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    const color = Color(0xFF42A5F5);

    final documents = <Map<String, dynamic>>[
      {'name': 'Product Roadmap 2026-2028', 'type': 'PDF', 'icon': Icons.map},
      {'name': 'Architettura Tecnica', 'type': 'PDF', 'icon': Icons.architecture},
      {'name': 'Stack Tecnologico', 'type': 'PDF', 'icon': Icons.layers},
      {'name': 'App Demo (Android APK)', 'type': 'APK', 'icon': Icons.android},
      {'name': 'App Demo (iOS TestFlight)', 'type': 'LINK', 'icon': Icons.phone_iphone},
      {'name': 'UI/UX Design System', 'type': 'FIGMA', 'icon': Icons.design_services},
      {'name': 'API Documentation', 'type': 'PDF', 'icon': Icons.api},
      {'name': 'Security Audit Report', 'type': 'PDF', 'icon': Icons.security},
      {'name': 'Performance Benchmarks', 'type': 'PDF', 'icon': Icons.speed},
      {'name': 'IP & Codice Sorgente (access)', 'type': 'LINK', 'icon': Icons.code},
      {'name': 'Infrastruttura Cloud', 'type': 'PDF', 'icon': Icons.cloud},
      {'name': 'CI/CD Pipeline Overview', 'type': 'PDF', 'icon': Icons.loop},
      {'name': 'Test Coverage Report', 'type': 'HTML', 'icon': Icons.bug_report},
      {'name': 'Scalability Analysis', 'type': 'PDF', 'icon': Icons.trending_up},
      {'name': 'GDPR Technical Compliance', 'type': 'PDF', 'icon': Icons.shield},
    ];

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormHeader(
              title: 'Prodotto & Tech',

              icon: Icons.devices,
              gradientColors: [color, color.withAlpha(150)],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 48),
              child: Text('Roadmap, architettura e demo',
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
