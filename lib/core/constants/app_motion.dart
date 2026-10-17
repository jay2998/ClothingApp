import 'package:flutter/material.dart';

/// Shared motion language.
///
/// Everything animates on a 150/250/300ms scale with ease-out so transitions
/// feel like one system rather than a mix of per-screen durations.
class AppMotion {
  const AppMotion._();

  /// Small state changes — chip selection, icon swap.
  static const Duration fast = Duration(milliseconds: 150);

  /// The default for most UI motion.
  static const Duration base = Duration(milliseconds: 250);

  /// Entrances and route changes.
  static const Duration slow = Duration(milliseconds: 300);

  /// Empty-state reveals: a touch slower than [slow] so the illustration,
  /// headline and actions settle in as one considered moment.
  static const Duration reveal = Duration(milliseconds: 400);

  static const Curve enter = Curves.easeOut;
  static const Curve enterDecelerate = Curves.easeOutCubic;
  static const Curve exit = Curves.easeIn;

  /// Overshoots slightly before settling — pills, badges, taps that should
  /// feel physical rather than programmed.
  static const Curve spring = Curves.easeOutBack;

  /// Symmetric ease for anything that loops: auras, ambient light, sheens.
  static const Curve ambient = Curves.easeInOutSine;

  /// Gap between consecutive items in a staggered reveal.
  static const Duration stagger = Duration(milliseconds: 45);

  /// Vertical travel for a staggered or sliding entrance.
  static const double riseOffset = 0.03;

  /// Travel of a one-shot reveal, in logical pixels.
  static const double revealRise = 18;

  /// Scale a card or tile settles from on reveal.
  static const double revealScale = 0.94;

  /// Ambience loops: ken burns, the nav bar's aura, a specular sweep.
  static const Duration ambientLoop = Duration(milliseconds: 9000);

  /// A one-shot sweep of light across a surface.
  static const Duration sweep = Duration(milliseconds: 1400);

  /// Delay before the sweep starts, once the reveal has landed.
  static const Duration sweepDelay = Duration(milliseconds: 450);

  /// True when the platform has asked for reduced motion — "Remove animations"
  /// in the OS accessibility settings.
  ///
  /// Honour it anywhere motion is decorative, so the UI still changes state
  /// without anything sliding, fading or bouncing.
  static bool isReduced(BuildContext context) {
    // `maybeOf` deliberately avoids registering a dependency, so this is safe
    // to call from initState as well as from build.
    return MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  }

  /// [base] when motion is welcome, [Duration.zero] when it is not.
  static Duration duration(BuildContext context) =>
      isReduced(context) ? Duration.zero : base;

  /// [stagger] when motion is welcome, [Duration.zero] when it is not.
  static Duration staggerFor(BuildContext context) =>
      isReduced(context) ? Duration.zero : stagger;
}

/// Route transition: fade in with a slight upward slide.
class FadeSlidePageTransitionsBuilder extends PageTransitionsBuilder {
  const FadeSlidePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // With reduced motion requested, cross-fade to the new route without the
    // upward slide.
    if (AppMotion.isReduced(context)) {
      return FadeTransition(opacity: animation, child: child);
    }

    final curved = CurvedAnimation(
      parent: animation,
      curve: AppMotion.enterDecelerate,
      reverseCurve: AppMotion.exit,
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, AppMotion.riseOffset),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

/// Text scaling helpers, so fixed-height layouts can grow with the system
/// font size instead of overflowing.
class AppTextScale {
  const AppTextScale._();

  /// Scale factor of the current text size, clamped to a sane range.
  ///
  /// Multiply fixed heights by this and divide fixed aspect ratios by it.
  static double factorOf(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    if (!scaler.scale(16).isFinite) return 1;
    return (scaler.scale(16) / 16).clamp(1.0, 2.0);
  }
}
