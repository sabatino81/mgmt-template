import 'package:flutter/material.dart';

/// Modern form card with gradient overlay.
class FormCard extends StatelessWidget {
  const FormCard({
    required this.child,
    this.gradientColors,
    super.key,
  });

  final Widget child;
  final List<Color>? gradientColors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = gradientColors ??
        [
          theme.colorScheme.primary.withValues(alpha: 0.6),
          theme.colorScheme.secondary.withValues(alpha: 0.35),
        ];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: child,
        ),
      ),
    );
  }
}

/// Modern form header with back button and gradient icon.
class FormHeader extends StatelessWidget {
  const FormHeader({
    required this.title,
    this.onBack,
    this.icon,
    this.gradientColors,
    super.key,
  });

  final String title;
  final VoidCallback? onBack;
  final IconData? icon;
  final List<Color>? gradientColors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = gradientColors ??
        [theme.colorScheme.primary, theme.colorScheme.secondary];

    return Row(
      children: [
        if (onBack != null) ...[
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: onBack,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        theme.colorScheme.outline.withValues(alpha: 0.1),
                  ),
                ),
                child: Icon(
                  Icons.arrow_back,
                  color: theme.colorScheme.onSurface,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
        if (icon != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: colors.first.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
        ],
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
        ),
      ],
    );
  }
}

/// Gradient divider for form sections.
class FormDivider extends StatelessWidget {
  const FormDivider({this.gradientColors, super.key});

  final List<Color>? gradientColors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = gradientColors ??
        [
          theme.colorScheme.primary.withValues(alpha: 0.3),
          theme.colorScheme.secondary.withValues(alpha: 0.1),
        ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Container(
        height: 2,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.transparent, ...colors, Colors.transparent],
          ),
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    );
  }
}
