import 'package:flutter/material.dart';

/// Horizontal scroll wrapper with always-visible scrollbar.
/// Manages its own [ScrollController] so callers don't need StatefulWidget.
class HScrollable extends StatefulWidget {
  const HScrollable({super.key, required this.child});
  final Widget child;

  @override
  State<HScrollable> createState() => _HScrollableState();
}

class _HScrollableState extends State<HScrollable> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Scrollbar(
        controller: _controller,
        thumbVisibility: true,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: SingleChildScrollView(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
