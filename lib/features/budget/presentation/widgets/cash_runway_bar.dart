import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:mgmt_template/l10n/app_localizations.dart';

/// Large horizontal bar showing cash position, runway, and burn rate.
class CashRunwayBar extends StatefulWidget {
  const CashRunwayBar({
    required this.currentCash,
    required this.runwayMonths,
    required this.burnRate,
    required this.cashM0,
    required this.cashM18,
    this.runwayTrend,
    this.onCashM0Changed,
    super.key,
  });

  final double currentCash;
  final double runwayMonths;
  final double burnRate;
  final double cashM0;
  final double cashM18;
  final double? runwayTrend;
  final ValueChanged<double>? onCashM0Changed;

  @override
  State<CashRunwayBar> createState() => _CashRunwayBarState();
}

class _CashRunwayBarState extends State<CashRunwayBar> {
  late final TextEditingController _ctrl;
  static final _numFmt = NumberFormat('#,##0', 'it_IT');

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: _numFmt.format(widget.cashM0));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    final eur = NumberFormat.currency(locale: 'it_IT', symbol: '\u20AC', decimalDigits: 0);
    const blue = Color(0xFF1565C0);

    final Color statusColor;
    final String statusLabel;
    final IconData statusIcon;
    if (widget.runwayMonths > 12) {
      statusColor = const Color(0xFF2D6A4F);
      statusLabel = l.bgHealthy;
      statusIcon = Icons.check_circle_rounded;
    } else if (widget.runwayMonths > 6) {
      statusColor = const Color(0xFFE65100);
      statusLabel = l.bgWarning;
      statusIcon = Icons.warning_rounded;
    } else {
      statusColor = const Color(0xFFC62828);
      statusLabel = l.bgCritical;
      statusIcon = Icons.error_rounded;
    }

    final m18Color = widget.cashM18 >= 0
        ? const Color(0xFF1B5E20)
        : const Color(0xFFC62828);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            statusColor.withValues(alpha: 0.08),
            statusColor.withValues(alpha: 0.03),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          // Status icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(statusIcon, color: statusColor, size: 28),
          ),
          const SizedBox(width: 20),

          // Cassa Iniziale M0 — editable
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.bgInitialCash,
                    style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                SizedBox(
                  height: 34,
                  width: 180,
                  child: TextField(
                    controller: _ctrl,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: blue,
                    ),
                    decoration: InputDecoration(
                      prefixText: '\u20AC ',
                      prefixStyle: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: blue,
                      ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                            color: blue.withValues(alpha: 0.3)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                            color: blue.withValues(alpha: 0.3)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide:
                            const BorderSide(color: blue, width: 1.5),
                      ),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (val) {
                      final clean = val.replaceAll(RegExp(r'[^\d]'), '');
                      final parsed = double.tryParse(clean);
                      if (parsed != null) {
                        widget.onCashM0Changed?.call(parsed);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),

          // Cassa M18
          _Metric(
            label: l.bgCashM18,
            value: eur.format(widget.cashM18),
            color: m18Color,
          ),
          const SizedBox(width: 32),

          // Runway
          _Metric(
            label: l.bgRunwayLabel,
            value: widget.runwayMonths.isFinite
                ? '${widget.runwayMonths.toStringAsFixed(1)} ${l.bgMonths}'
                : l.bgMoreThan24,
            color: statusColor,
            trend: widget.runwayTrend,
          ),
          const SizedBox(width: 32),

          // Burn rate
          _Metric(
            label: l.bgBurnRateAvg,
            value: eur.format(widget.burnRate),
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 24),

          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(statusIcon, size: 14, color: statusColor),
                const SizedBox(width: 4),
                Text(statusLabel,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: statusColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.color,
    this.trend,
  });

  final String label;
  final String value;
  final Color color;
  final double? trend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 11,
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: color)),
            if (trend != null) ...[
              const SizedBox(width: 6),
              Icon(
                trend! >= 0
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                size: 14,
                color: trend! >= 0
                    ? const Color(0xFF2D6A4F)
                    : const Color(0xFFC62828),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
