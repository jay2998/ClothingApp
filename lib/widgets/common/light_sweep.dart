import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';

/// A band of light travelling across its parent, once, a beat after it mounts.
///
/// Lay it over a surface with a `Positioned.fill` inside a `Stack` — the hero
/// photograph, a featured card, the bottom nav's glass — to give the surface a
/// specular read without any blur or extra paint layers. With reduced motion
/// requested the sweep never runs.
class LightSweep extends StatefulWidget {
  /// How long to wait before the band crosses.
  final Duration delay;

  /// How long the crossing takes.
  final Duration duration;

  /// Colour of the band, and how far it spreads.
  final Color color;
  final double spread;

  /// Loops forever rather than playing once, for ambient light.
  final bool loop;

  /// Angle of the band, measured from the horizontal.
  final double angle;

  const LightSweep({
    super.key,
    this.delay = AppMotion.sweepDelay,
    this.duration = AppMotion.sweep,
    this.color = Colors.white,
    this.spread = 0.35,
    this.loop = false,
    this.angle = 0.5,
  });

  @override
  State<LightSweep> createState() => _LightSweepState();
}

class _LightSweepState extends State<LightSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  /// Set once the sweep has been scheduled, so a later dependency change never
  /// restarts it.
  bool _started = false;

  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Read the reduced-motion preference here rather than in initState, where
    // the MediaQuery is not yet available to depend on.
    if (AppMotion.isReduced(context)) return;
    if (widget.delay == Duration.zero) {
      _start();
      return;
    }
    _timer = Timer(widget.delay, () {
      if (mounted) _start();
    });
  }

  void _start() {
    if (widget.loop) {
      _controller.repeat();
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            // The band travels from fully off the leading edge to fully off the
            // trailing edge, so it never pops in or out.
            final head = -widget.spread + _controller.value * (1 + widget.spread * 2);
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-1 - widget.angle, -1 + widget.angle),
                  end: Alignment(1 - widget.angle, 1 + widget.angle),
                  stops: [
                    (head - widget.spread).clamp(0.0, 1.0),
                    head.clamp(0.0, 1.0),
                    (head + widget.spread).clamp(0.0, 1.0),
                  ],
                  colors: [
                    widget.color.withValues(alpha: 0),
                    widget.color.withValues(alpha: 0.16),
                    widget.color.withValues(alpha: 0),
                  ],
                ),
              ),
              child: child,
            );
          },
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}
