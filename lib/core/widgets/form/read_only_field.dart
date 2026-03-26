import 'package:flutter/material.dart';

/// Read-only field: label above, value below. No input box.
class ReadOnlyField extends StatelessWidget {
  const ReadOnlyField({
    required this.label,
    required this.value,
    this.icon,
    this.emptyText = '\u2014',
    this.onDark = false,
    super.key,
  });

  final String label;
  final String? value;
  final IconData? icon;
  final String emptyText;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasValue = value != null && value!.isNotEmpty;
    final displayValue = hasValue ? value! : emptyText;

    final labelColor = onDark ? Colors.white70 : Colors.grey.shade600;
    final valueColor = onDark
        ? (hasValue ? Colors.white : Colors.white38)
        : (hasValue ? theme.colorScheme.onSurface : Colors.grey.shade400);
    final iconColor = onDark ? Colors.white54 : Colors.grey.shade500;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: iconColor),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: labelColor,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.3,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Padding(
            padding: EdgeInsets.only(left: icon != null ? 20.0 : 0),
            child: Text(
              displayValue,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Read-only boolean field showing Si/No.
class ReadOnlyBoolField extends StatelessWidget {
  const ReadOnlyBoolField({
    required this.title,
    required this.value,
    this.subtitle,
    this.icon,
    this.onDark = false,
    super.key,
  });

  final String title;
  final bool value;
  final String? subtitle;
  final IconData? icon;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chipColor = value
        ? (onDark ? Colors.green.shade300 : Colors.green.shade700)
        : (onDark ? Colors.grey.shade400 : Colors.grey.shade500);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: onDark ? Colors.white70 : Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: chipColor),
                const SizedBox(width: 6),
              ],
              Text(
                value ? 'S\u00EC' : 'No',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: onDark
                      ? Colors.white
                      : (value
                          ? Colors.green.shade700
                          : Colors.grey.shade600),
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(width: 8),
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 11,
                    color: onDark ? Colors.white38 : Colors.grey.shade400,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
