import 'package:flutter/material.dart';

/// Modern switch tile with gradient accent, icon, and compact mode.
class ModernSwitchTile extends StatelessWidget {
  const ModernSwitchTile({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
    this.gradientColors,
    this.accentColor,
    this.compact = false,
    this.readOnly = false,
    this.trailing,
    super.key,
  });

  final String title;
  final bool value;
  final void Function(bool) onChanged;
  final String? subtitle;
  final IconData? icon;
  final List<Color>? gradientColors;
  final Color? accentColor;
  final bool compact;
  final bool readOnly;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = accentColor;
    final colors = gradientColors ??
        (accent != null
            ? [accent, accent]
            : [theme.colorScheme.primary, theme.colorScheme.secondary]);

    final borderColor = accent != null
        ? accent.withValues(alpha: 0.3)
        : (value
            ? colors.first.withValues(alpha: 0.5)
            : theme.colorScheme.outline.withValues(alpha: 0.2));
    final iconColor = accent != null
        ? accent.withValues(alpha: 0.6)
        : (value ? Colors.white : theme.colorScheme.onSurfaceVariant);
    final iconBgColor = accent != null
        ? accent.withValues(alpha: 0.12)
        : (value ? null : theme.colorScheme.surfaceContainerHighest);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 3 : 8,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: borderColor,
          width: accent != null ? 1.5 : (value ? 2 : 1),
        ),
        boxShadow: value && accent == null
            ? [
                BoxShadow(
                  color: colors.first.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.all(compact ? 5 : 10),
              decoration: BoxDecoration(
                gradient: accent == null && value
                    ? LinearGradient(
                        colors: colors,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: accent != null
                    ? iconBgColor
                    : (value ? null : iconBgColor),
                borderRadius: BorderRadius.circular(compact ? 6 : 10),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: compact ? 14 : 20,
              ),
            ),
            SizedBox(width: compact ? 8 : 16),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: compact
                      ? theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          height: 1.1,
                          color: Colors.grey[700],
                        )
                      : theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: compact ? 0.5 : 0.6),
                      fontSize: compact ? 10 : null,
                      height: compact ? 1.1 : null,
                    ),
                  ),
              ],
            ),
          ),
          if (readOnly)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Icon(
                value ? Icons.check_circle : Icons.cancel_outlined,
                color: value ? colors.first : Colors.grey.shade400,
                size: compact ? 18 : 22,
              ),
            )
          else if (compact)
            SizedBox(
              height: 28,
              width: 40,
              child: FittedBox(
                child: Switch(
                  value: value,
                  onChanged: onChanged,
                  activeThumbColor: accent ?? colors.first,
                  activeTrackColor: accent?.withValues(alpha: 0.3),
                ),
              ),
            )
          else
            Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: accent ?? colors.first,
              activeTrackColor: accent?.withValues(alpha: 0.3),
            ),
          if (trailing != null) ...[
            const SizedBox(width: 4),
            trailing!,
          ],
        ],
      ),
    );
  }
}
