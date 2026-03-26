import 'package:flutter/material.dart';

class SectionMeta {
  const SectionMeta({
    required this.name,
    required this.description,
    required this.icon,
    required this.counters,
  });

  final String name;
  final String description;
  final IconData icon;
  final List<MockCounter> counters;

  /// Returns metadata for the blocked section matching [route].
  static SectionMeta forRoute(String route) {
    for (final entry in _registry.entries) {
      if (route == entry.key || route.startsWith('${entry.key}/')) {
        return entry.value;
      }
    }
    return _fallback;
  }

  static const _registry = <String, SectionMeta>{
    '/operativa': SectionMeta(
      name: 'Operations Management',
      description:
          'This section manages orders, suppliers, inventory, and logistics.\n'
          'Aggregated data is available in Budget & Controlling.',
      icon: Icons.agriculture_rounded,
      counters: [
        MockCounter(
            value: 423,
            label: 'orders this month',
            icon: Icons.shopping_bag_outlined),
        MockCounter(
            value: 12,
            label: 'active suppliers',
            icon: Icons.local_shipping_outlined),
        MockCounter(
            value: 89,
            label: 'shipments completed',
            icon: Icons.check_circle_outline),
      ],
    ),
    '/crm': SectionMeta(
      name: 'CRM / Customers',
      description:
          'Area dedicated to D2C and corporate customer management.\n'
          'Acquisition and retention metrics are in Budget & Controlling.',
      icon: Icons.people_alt_rounded,
      counters: [
        MockCounter(
            value: 312,
            label: 'active customers',
            icon: Icons.person_outline),
        MockCounter(
            value: 5,
            label: 'corporate contracts',
            icon: Icons.business_outlined),
        MockCounter(
            value: 47,
            label: 'prospects in pipeline',
            icon: Icons.trending_up),
      ],
    ),
    '/pagamenti': SectionMeta(
      name: 'Payments & Invoicing',
      description:
          'This section tracks all incoming and outgoing cash flows.\n'
          'Aggregated cash flow is available in Budget & Controlling.',
      icon: Icons.payments_rounded,
      counters: [
        MockCounter(
            value: 47200,
            label: '\u20AC transactions/month',
            icon: Icons.euro_outlined,
            isEuro: true),
        MockCounter(
            value: 42,
            label: 'invoices issued',
            icon: Icons.receipt_long_outlined),
      ],
    ),
    '/marketing': SectionMeta(
      name: 'Marketing & Acquisition',
      description:
          'Campaign, partnership, and content management.\n'
          'Acquisition metrics (CAC, conversion) are in Budget & Controlling.',
      icon: Icons.campaign_rounded,
      counters: [
        MockCounter(
            value: 4,
            label: 'active campaigns',
            icon: Icons.ads_click),
        MockCounter(
            value: 12300,
            label: 'impressions/week',
            icon: Icons.visibility_outlined),
      ],
    ),
    '/comunicazioni': SectionMeta(
      name: 'Communications',
      description:
          'Email marketing and user base notifications.\n'
          'Campaign results are visible in Budget & Controlling.',
      icon: Icons.forum_rounded,
      counters: [
        MockCounter(
            value: 15200,
            label: 'emails sent/month',
            icon: Icons.email_outlined),
        MockCounter(
            value: 68,
            label: '% avg open rate',
            icon: Icons.mark_email_read_outlined),
      ],
    ),
  };

  static const _fallback = SectionMeta(
    name: 'Restricted Area',
    description: 'This section is reserved for the operations team.',
    icon: Icons.lock_outline_rounded,
    counters: [],
  );
}

class MockCounter {
  const MockCounter({
    required this.value,
    required this.label,
    required this.icon,
    this.isEuro = false,
  });

  final int value;
  final String label;
  final IconData icon;
  final bool isEuro;
}
