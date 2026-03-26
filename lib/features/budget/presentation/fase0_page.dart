import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/features/budget/models/fase0_entry.dart';
import 'package:mgmt_template/features/budget/providers/budget_providers.dart';
import 'package:mgmt_template/l10n/app_localizations.dart';

class Fase0Page extends ConsumerWidget {
  const Fase0Page({super.key});

  static final _eur = NumberFormat.currency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final companyId = ref.watch(companyBudgetIdProvider);
    final entriesAsync = ref.watch(fase0EntriesProvider(companyId));
    final total = ref.watch(fase0TotalProvider(companyId));

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.bgFase0Title,
                          style: theme.textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(l.bgFase0Subtitle,
                          style: TextStyle(
                              fontSize: 13, color: Colors.grey[500])),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer
                        .withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: theme.colorScheme.primary
                            .withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(l.bgFase0Total,
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.primary)),
                      const SizedBox(height: 2),
                      Text(_eur.format(total),
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.primary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: entriesAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(l.errorGeneric(e.toString()))),
              data: (entries) {
                if (entries.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.account_balance_wallet_outlined,
                            size: 48, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        Text(l.bgFase0Empty,
                            style: TextStyle(
                                fontSize: 14, color: Colors.grey[500])),
                      ],
                    ),
                  );
                }

                final grouped = _groupByCategory(entries);
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final group in grouped.entries) ...[
                        _CategoryHeader(
                          category: group.key,
                          total: group.value
                              .fold(0.0, (sum, e) => sum + e.amount),
                        ),
                        const SizedBox(height: 8),
                        _CategoryTable(entries: group.value),
                        const SizedBox(height: 20),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static Map<String, List<Fase0Entry>> _groupByCategory(
      List<Fase0Entry> entries) {
    final grouped = <String, List<Fase0Entry>>{};
    for (final e in entries) {
      grouped.putIfAbsent(e.category, () => []).add(e);
    }
    return grouped;
  }
}

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({required this.category, required this.total});
  final String category;
  final double total;

  static final _eur = NumberFormat.currency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = Fase0Category.labels[category] ?? category;
    final icon = _iconFor(category);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(label,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary)),
          ),
          Text(_eur.format(total),
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary)),
        ],
      ),
    );
  }

  static IconData _iconFor(String category) {
    switch (category) {
      case Fase0Category.sviluppo:
        return Icons.code;
      case Fase0Category.design:
        return Icons.palette;
      case Fase0Category.legale:
        return Icons.gavel;
      case Fase0Category.contenuti:
        return Icons.camera_alt;
      case Fase0Category.test:
        return Icons.science;
      case Fase0Category.infra:
        return Icons.dns;
      default:
        return Icons.category;
    }
  }
}

class _CategoryTable extends StatelessWidget {
  const _CategoryTable({required this.entries});
  final List<Fase0Entry> entries;

  static final _eur = NumberFormat.currency(
      locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(entries[i].description,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w500)),
                  ),
                  Text(_eur.format(entries[i].amount),
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            if (i < entries.length - 1)
              Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: theme.colorScheme.outlineVariant
                      .withValues(alpha: 0.2)),
          ],
        ],
      ),
    );
  }
}
