import 'package:flutter/material.dart';

/// Animation constants for consistent timing across the app.
class AnimationConstants {
  AnimationConstants._();

  // Durations
  static const Duration instant = Duration(milliseconds: 50);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration slower = Duration(milliseconds: 700);

  // Stagger delays for list animations
  static const Duration staggerDelay = Duration(milliseconds: 80);
  static const Duration staggerDelayLong = Duration(milliseconds: 120);

  // Curves
  static const Curve defaultCurve = Curves.easeOutCubic;
  static const Curve entranceCurve = Curves.easeOutQuart;
  static const Curve exitCurve = Curves.easeInCubic;
  static const Curve bounceCurve = Curves.elasticOut;
  static const Curve smoothCurve = Curves.easeInOutCubic;

  // Hover scale factors
  static const double hoverScale = 1.02;
  static const double pressedScale = 0.98;
  static const double cardHoverScale = 1.01;

  // Slide offsets for entrance animations
  static const Offset slideFromBottom = Offset(0, 20);
  static const Offset slideFromTop = Offset(0, -20);
  static const Offset slideFromLeft = Offset(-20, 0);
  static const Offset slideFromRight = Offset(20, 0);

  // Page transition
  static const Duration pageTransition = Duration(milliseconds: 250);
  static const Curve pageTransitionCurve = Curves.easeInOut;
}
