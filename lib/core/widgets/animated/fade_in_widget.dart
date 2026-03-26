import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mgmt_template/core/theme/animation_constants.dart';

/// Direction from which the widget slides in.
enum SlideDirection { fromBottom, fromTop, fromLeft, fromRight, none }

/// A widget that fades in with an optional slide animation.
class FadeInWidget extends StatefulWidget {
  const FadeInWidget({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = AnimationConstants.medium,
    this.curve = AnimationConstants.entranceCurve,
    this.slideDirection = SlideDirection.fromBottom,
    this.slideOffset = 20.0,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Curve curve;
  final SlideDirection slideDirection;
  final double slideOffset;

  @override
  State<FadeInWidget> createState() => _FadeInWidgetState();
}

class _FadeInWidgetState extends State<FadeInWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    );

    _slideAnimation = Tween<Offset>(
      begin: _getStartOffset(),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    ));

    unawaited(_startAnimation());
  }

  Offset _getStartOffset() {
    switch (widget.slideDirection) {
      case SlideDirection.fromBottom:
        return Offset(0, widget.slideOffset);
      case SlideDirection.fromTop:
        return Offset(0, -widget.slideOffset);
      case SlideDirection.fromLeft:
        return Offset(-widget.slideOffset, 0);
      case SlideDirection.fromRight:
        return Offset(widget.slideOffset, 0);
      case SlideDirection.none:
        return Offset.zero;
    }
  }

  Future<void> _startAnimation() async {
    if (widget.delay > Duration.zero) {
      await Future<void>.delayed(widget.delay);
    }
    if (mounted) {
      await _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: _slideAnimation.value,
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
