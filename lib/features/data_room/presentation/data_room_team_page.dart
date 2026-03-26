import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mgmt_template/core/widgets/form/form.dart';

class DataRoomTeamPage extends ConsumerWidget {
  const DataRoomTeamPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    const color = Color(0xFFEF5350);

    final documents = <Map<String, dynamic>>[
      {'name': 'CV Fondatore - CEO', 'type': 'PDF', 'icon': Icons.person},
      {'name': 'CV Co-Fondatore - CTO', 'type': 'PDF', 'icon': Icons.person},
      {'name': 'CV Co-Fondatrice - CMO', 'type': 'PDF', 'icon': Icons.person},
      {'name': 'Organigramma Aziendale', 'type': 'PDF', 'icon': Icons.account_tree},
      {'name': 'Piano Assunzioni 2026-2027', 'type': 'XLSX', 'icon': Icons.table_chart},
      {'name': 'Advisory Board & Mentors', 'type': 'PDF', 'icon': Icons.groups},
    ];

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormHeader(
              title: 'Team',

              icon: Icons.people,
              gradientColors: [color, color.withAlpha(150)],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 48),
              child: Text('Fondatori, team e piano assunzioni',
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
