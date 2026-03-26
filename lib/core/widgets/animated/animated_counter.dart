import 'package:flutter/material.dart';
import 'package:mgmt_template/core/theme/animation_constants.dart';

/// An animated counter that smoothly transitions between values.
class AnimatedCounter extends StatelessWidget {
  const AnimatedCounter({
    super.key,
    required this.value,
    this.duration = AnimationConstants.slow,
    this.curve = AnimationConstants.defaultCurve,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.decimalPlaces = 0,
    this.thousandsSeparator = '.',
    this.decimalSeparator = ',',
  });

  final double value;
  final Duration duration;
  final Curve curve;
  final TextStyle? style;
  final String prefix;
  final String suffix;
  final int decimalPlaces;
  final String thousandsSeparator;
  final String decimalSeparator;

  String _formatNumber(double number) {
    final fixed = number.toStringAsFixed(decimalPlaces);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final decPart = parts.length > 1 ? parts[1] : '';

    final buffer = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) {
        buffer.write(thousandsSeparator);
      }
      buffer.write(intPart[i]);
    }

    String result = buffer.toString();
    if (decimalPlaces > 0 && decPart.isNotEmpty) {
      result += decimalSeparator + decPart;
    }

    return '$prefix$result$suffix';
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: duration,
      curve: curve,
      builder: (context, animatedValue, child) {
        return Text(
          _formatNumber(animatedValue),
          style: style ?? Theme.of(context).textTheme.headlineMedium,
        );
      },
    );
  }
}

/// A counter that animates integers specifically.
class AnimatedIntCounter extends StatelessWidget {
  const AnimatedIntCounter({
    super.key,
    required this.value,
    this.duration = AnimationConstants.slow,
    this.curve = AnimationConstants.defaultCurve,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.thousandsSeparator = '.',
  });

  final int value;
  final Duration duration;
  final Curve curve;
  final TextStyle? style;
  final String prefix;
  final String suffix;
  final String thousandsSeparator;

  String _formatInt(int number) {
    final str = number.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write(thousandsSeparator);
      }
      buffer.write(str[i]);
    }
    return '$prefix${buffer.toString()}$suffix';
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: value),
      duration: duration,
      curve: curve,
      builder: (context, animatedValue, child) {
        return Text(
          _formatInt(animatedValue),
          style: style ?? Theme.of(context).textTheme.headlineMedium,
        );
      },
    );
  }
}
