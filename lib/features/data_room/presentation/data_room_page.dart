import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mgmt_template/core/widgets/animated/animated.dart';

class DataRoomPage extends ConsumerWidget {
  const DataRoomPage({super.key});

  static const _categories = <_DataRoomCategory>[
    _DataRoomCategory(
      icon: Icons.gavel,
      title: 'Legale',
      documentCount: 8,
      lastUpdated: '2 Mar 2026',
      route: '/data-room/legale',
      color: Color(0xFF5C6BC0),
    ),
    _DataRoomCategory(
      icon: Icons.account_balance,
      title: 'Finanziario',
      documentCount: 12,
      lastUpdated: '1 Mar 2026',
      route: '/data-room/finanziario',
      color: Color(0xFF26A69A),
    ),
    _DataRoomCategory(
      icon: Icons.people,
      title: 'Team',
      documentCount: 6,
      lastUpdated: '28 Feb 2026',
      route: '/data-room/team',
      color: Color(0xFFEF5350),
    ),
    _DataRoomCategory(
      icon: Icons.devices,
      title: 'Prodotto & Tech',
      documentCount: 15,
      lastUpdated: '3 Mar 2026',
      route: '/data-room/prodotto',
      color: Color(0xFF42A5F5),
    ),
    _DataRoomCategory(
      icon: Icons.store,
      title: 'Mercato',
      documentCount: 9,
      lastUpdated: '25 Feb 2026',
      route: '/data-room/mercato',
      color: Color(0xFFFF9800),
    ),
    _DataRoomCategory(
      icon: Icons.trending_up,
      title: 'Traction',
      documentCount: 7,
      lastUpdated: '3 Mar 2026',
      route: '/data-room/traction',
      color: Color(0xFF66BB6A),
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Data Room',
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Documentazione completa per la due diligence',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withAlpha(80),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.folder, size: 16, color: colorScheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    '57 documenti totali',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = constraints.maxWidth > 900
                    ? 3
                    : constraints.maxWidth > 600
                        ? 2
                        : 1;
                return GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.6,
                  ),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    return _CategoryCard(category: cat);
                  },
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

class _DataRoomCategory {
  const _DataRoomCategory({
    required this.icon,
    required this.title,
    required this.documentCount,
    required this.lastUpdated,
    required this.route,
    required this.color,
  });

  final IconData icon;
  final String title;
  final int documentCount;
  final String lastUpdated;
  final String route;
  final Color color;
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});

  final _DataRoomCategory category;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ScaleOnHover(
      child: AnimatedCard(
        onTap: () => context.go(category.route),
        borderRadius: 16,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: category.color.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(category.icon, color: category.color, size: 24),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${category.documentCount} doc',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              category.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.update, size: 14, color: colorScheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(
                  'Aggiornato: ${category.lastUpdated}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
