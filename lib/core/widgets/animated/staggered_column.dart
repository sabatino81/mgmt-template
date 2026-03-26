import 'package:flutter/material.dart';
import 'package:mgmt_template/core/theme/animation_constants.dart';
import 'package:mgmt_template/core/widgets/animated/fade_in_widget.dart';

/// A column that animates its children with staggered delays.
class StaggeredColumn extends StatelessWidget {
  const StaggeredColumn({
    super.key,
    required this.children,
    this.staggerDelay = AnimationConstants.staggerDelay,
    this.itemDuration = AnimationConstants.medium,
    this.slideDirection = SlideDirection.fromBottom,
    this.slideOffset = 20.0,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisSize = MainAxisSize.max,
  });

  final List<Widget> children;
  final Duration staggerDelay;
  final Duration itemDuration;
  final SlideDirection slideDirection;
  final double slideOffset;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisSize mainAxisSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      children: List.generate(children.length, (index) {
        return FadeInWidget(
          delay: staggerDelay * index,
          duration: itemDuration,
          slideDirection: slideDirection,
          slideOffset: slideOffset,
          child: children[index],
        );
      }),
    );
  }
}

/// A row that animates its children with staggered delays.
class StaggeredRow extends StatelessWidget {
  const StaggeredRow({
    super.key,
    required this.children,
    this.staggerDelay = AnimationConstants.staggerDelay,
    this.itemDuration = AnimationConstants.medium,
    this.slideDirection = SlideDirection.fromLeft,
    this.slideOffset = 20.0,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisSize = MainAxisSize.max,
  });

  final List<Widget> children;
  final Duration staggerDelay;
  final Duration itemDuration;
  final SlideDirection slideDirection;
  final double slideOffset;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisSize mainAxisSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      children: List.generate(children.length, (index) {
        return FadeInWidget(
          delay: staggerDelay * index,
          duration: itemDuration,
          slideDirection: slideDirection,
          slideOffset: slideOffset,
          child: children[index],
        );
      }),
    );
  }
}

/// A wrap that animates its children with staggered delays.
class StaggeredWrap extends StatelessWidget {
  const StaggeredWrap({
    super.key,
    required this.children,
    this.staggerDelay = AnimationConstants.staggerDelay,
    this.itemDuration = AnimationConstants.medium,
    this.slideDirection = SlideDirection.fromBottom,
    this.slideOffset = 20.0,
    this.spacing = 8.0,
    this.runSpacing = 8.0,
    this.alignment = WrapAlignment.start,
  });

  final List<Widget> children;
  final Duration staggerDelay;
  final Duration itemDuration;
  final SlideDirection slideDirection;
  final double slideOffset;
  final double spacing;
  final double runSpacing;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: spacing,
      runSpacing: runSpacing,
      alignment: alignment,
      children: List.generate(children.length, (index) {
        return FadeInWidget(
          delay: staggerDelay * index,
          duration: itemDuration,
          slideDirection: slideDirection,
          slideOffset: slideOffset,
          child: children[index],
        );
      }),
    );
  }
}
