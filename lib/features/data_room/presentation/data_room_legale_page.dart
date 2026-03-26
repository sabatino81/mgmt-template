import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mgmt_template/core/widgets/form/form.dart';

class DataRoomLegalePage extends ConsumerWidget {
  const DataRoomLegalePage({super.key});

  static const _documents = <_DocItem>[
    _DocItem(name: 'Statuto Societ\u00E0', type: 'PDF', icon: Icons.description),
    _DocItem(name: 'Atto Costitutivo', type: 'PDF', icon: Icons.description),
    _DocItem(name: 'Patti Parasociali', type: 'PDF', icon: Icons.description),
    _DocItem(name: 'Term Sheet Draft', type: 'DOCX', icon: Icons.article),
    _DocItem(name: 'SHA (Shareholders Agreement)', type: 'PDF', icon: Icons.description),
    _DocItem(name: 'Visura Camerale', type: 'PDF', icon: Icons.badge),
    _DocItem(name: 'Privacy Policy & GDPR', type: 'PDF', icon: Icons.shield),
    _DocItem(name: 'Marchi e Brevetti', type: 'PDF', icon: Icons.verified),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _DataRoomSubPage(
      title: 'Legale',
      subtitle: 'Documentazione legale e societaria',
      icon: Icons.gavel,
      color: const Color(0xFF5C6BC0),
      documents: _documents,
    );
  }
}

class _DataRoomSubPage extends StatelessWidget {
  const _DataRoomSubPage({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.documents,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final List<_DocItem> documents;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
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
              child: Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 48),
              child: Text(
                '${documents.length} documenti',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w500,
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
              child: Column(
                children: documents
                    .map((doc) => ListTile(
                          leading: Icon(doc.icon, color: color),
                          title: Text(
                            doc.name,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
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
                                  doc.type,
                                  style:
                                      theme.textTheme.labelSmall?.copyWith(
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
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _DocItem {
  const _DocItem({
    required this.name,
    required this.type,
    required this.icon,
  });

  final String name;
  final String type;
  final IconData icon;
}
