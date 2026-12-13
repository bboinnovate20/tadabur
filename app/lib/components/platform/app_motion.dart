import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// Motion tokens: Material 3 Expressive springs (material_ui `Springs`).
/// Spatial springs (movement, size, shape) may overshoot; effects springs
/// (opacity, colour) don't.
abstract final class AppMotion {
  /// Presses and small, quick changes.
  static const press = Springs.expressiveFastSpatial;

  /// Things moving into place: pills, sheets, cards.
  static const move = Springs.expressiveDefaultSpatial;

  /// Larger movements: pages, big surfaces.
  static const moveSlow = Springs.expressiveSlowSpatial;

  /// Fades and colour changes.
  static const fade = Springs.expressiveDefaultEffects;

  /// A spring as a [Curve] plus the time it takes to settle, for implicit
  /// animations (`AnimatedFoo(curve: s.curve, duration: s.duration)`).
  static SpringCurve curve(SpringDescription spring) =>
      _cache.putIfAbsent(spring, () => SpringCurve(spring));

  static final _cache = <SpringDescription, SpringCurve>{};
}

/// A spring from 0 to 1 sampled as a curve. It may pass 1 and come back
/// (overshoot), so use it for properties that allow that (position, scale).
class SpringCurve extends Curve {
  SpringCurve(this.spring) : duration = _settle(spring);

  final SpringDescription spring;

  /// Time to come to rest (within 0.1%).
  final Duration duration;

  late final _sim = SpringSimulation(spring, 0, 1, 0);

  @override
  double transformInternal(double t) =>
      _sim.x(t * duration.inMicroseconds / Duration.microsecondsPerSecond);

  static Duration _settle(SpringDescription s) {
    final sim = SpringSimulation(
      s,
      0,
      1,
      0,
      tolerance: const Tolerance(distance: 0.001, velocity: 0.01),
    );
    var t = 0.0;
    while (!sim.isDone(t) && t < 3) {
      t += 1 / 240;
    }
    return Duration(microseconds: (t * Duration.microsecondsPerSecond).round());
  }
}
