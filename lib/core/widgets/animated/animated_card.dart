import 'package:flutter/material.dart';
import 'package:mgmt_template/core/theme/animation_constants.dart';
import 'package:mgmt_template/core/theme/shadow_decorations.dart';

/// A card that animates its shadow and scale on hover.
class AnimatedCard extends StatefulWidget {
  const AnimatedCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin,
    this.borderRadius = 12.0,
    this.color,
    this.enableHover = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? color;
  final bool enableHover;

  @override
  State<AnimatedCard> createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<AnimatedCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = widget.color ?? theme.cardTheme.color ?? Colors.white;

    return MouseRegion(
      onEnter:
          widget.enableHover ? (_) => setState(() => _isHovered = true) : null,
      onExit:
          widget.enableHover ? (_) => setState(() => _isHovered = false) : null,
      cursor:
          widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: AnimationConstants.fast,
          curve: AnimationConstants.defaultCurve,
          margin: widget.margin,
          transform: Matrix4.diagonal3Values(
            _isHovered ? AnimationConstants.cardHoverScale : 1.0,
            _isHovered ? AnimationConstants.cardHoverScale : 1.0,
            1.0,
          ),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: _isHovered
                ? (isDark
                    ? ShadowDecorations.mediumDark
                    : ShadowDecorations.cardHover)
                : (isDark
                    ? ShadowDecorations.subtleDark
                    : ShadowDecorations.cardRest),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: BorderRadius.circular(widget.borderRadius),
                child: Padding(
                  padding: widget.padding ?? const EdgeInsets.all(16),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
