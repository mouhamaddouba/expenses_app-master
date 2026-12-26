import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// Motion tokens: one personality for the whole app.
///
/// Every duration, curve and spring lives here so the app feels like one
/// hand made it. The base curve is the iOS "fluid" curve: it starts fast and
/// settles with a long, quiet tail.
abstract final class Motion {
  // Curves ---------------------------------------------------------------
  /// iOS-like curve for large surfaces (pages, sheets, hero cards).
  static const Curve fluid = Cubic(0.32, 0.72, 0, 1);

  /// Gentle ease out for content entering.
  static const Curve enter = Cubic(0.16, 1, 0.3, 1);

  /// Quick ease in for content leaving.
  static const Curve exit = Cubic(0.4, 0, 1, 1);

  /// Small overshoot for small things (chips, icons, numbers).
  static const Curve pop = Cubic(0.34, 1.36, 0.64, 1);

  /// Emphasized curve for the "breathing" ambient loops.
  static const Curve breathe = Cubic(0.45, 0, 0.55, 1);

  // Durations ------------------------------------------------------------
  static const Duration instant = Duration(milliseconds: 120);
  static const Duration quick = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 380);
  static const Duration page = Duration(milliseconds: 560);
  static const Duration pageBack = Duration(milliseconds: 380);
  static const Duration slow = Duration(milliseconds: 900);
  static const Duration sky = Duration(milliseconds: 1400);

  /// Delay between items of a staggered list.
  static const Duration stagger = Duration(milliseconds: 45);

  // Springs --------------------------------------------------------------
  /// Snappy spring for touch feedback.
  static const SpringDescription touch = SpringDescription(mass: 1, stiffness: 520, damping: 30);

  /// Soft spring for surfaces that follow a finger.
  static const SpringDescription surface = SpringDescription(mass: 1, stiffness: 260, damping: 28);

  /// Bouncy spring for playful details.
  static const SpringDescription bouncy = SpringDescription(mass: 1, stiffness: 300, damping: 14);
}

/// A curve that follows a spring simulation from 0 to 1, so implicit
/// animations can use spring physics too.
class SpringCurve extends Curve {
  SpringCurve([SpringDescription spring = Motion.bouncy])
    : _sim = SpringSimulation(spring, 0, 1, 0);

  final SpringSimulation _sim;

  @override
  double transformInternal(double t) {
    // Map t to about one second of simulated time.
    return _sim.x(t * 1.1);
  }
}
