import 'package:flutter/material.dart';
import 'package:mgmt_template/core/theme/animation_constants.dart';

/// A widget that scales up slightly when hovered (desktop) or pressed (mobile).
class ScaleOnHover extends StatefulWidget {
  const ScaleOnHover({
    super.key,
    required this.child,
    this.scale = AnimationConstants.hoverScale,
    this.duration = AnimationConstants.fast,
    this.curve = AnimationConstants.defaultCurve,
    this.onTap,
  });

  final Widget child;
  final double scale;
  final Duration duration;
  final Curve curve;
  final VoidCallback? onTap;

  @override
  State<ScaleOnHover> createState() => _ScaleOnHoverState();
}

class _ScaleOnHoverState extends State<ScaleOnHover> {
  bool _isHovered = false;
  bool _isPressed = false;

  double get _scale {
    if (_isPressed) return AnimationConstants.pressedScale;
    if (_isHovered) return widget.scale;
    return 1.0;
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor:
          widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _scale,
          duration: widget.duration,
          curve: widget.curve,
          child: widget.child,
        ),
      ),
    );
  }
}
