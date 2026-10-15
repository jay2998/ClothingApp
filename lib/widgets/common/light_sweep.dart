import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import 'scroll_visibility.dart';

/// A band of light travelling across its parent, once, a beat after it becomes
/// visible.
///
/// Lay it over a surface with a `Positioned.fill` inside a `Stack` — the hero
/// photograph, a featured card, the bottom nav's glass — to give the surface a
/// specular read without any blur or extra paint layers. With reduced motion
/// requested the sweep never runs.
///
/// Inside a screen that publishes a [ScrollVisibilityScope], the sweep waits
/// for its surface to arrive on screen before it runs, so a card below the
/// fold gets its crossing as the shopper reaches it rather than while the page
/// is still at the top. A [loop] sweep additionally pauses whenever its
/// surface scrolls out of view, so an ambient loop costs nothing while it
/// cannot be seen. Screens without a scope run on mount, as before.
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

  /// Set once the sweep's start has been considered, so a later dependency
  /// change never restarts it.
  bool _started = false;

  /// Set once the delay has been scheduled, so a later visibility check never
  /// schedules a second one.
  bool _armed = false;

  /// Set once the delay has run and the sweep is (or is ready to be) under
  /// way.
  bool _delayDone = false;

  /// True while a looping sweep is driving its controller.
  bool _running = false;

  Timer? _timer;

  /// The page's scroll feed above this sweep, for as long as it still matters:
  /// a one-shot drops it once it plays, a loop keeps it to pause off screen.
  ValueListenable<double>? _pixels;

  /// True while a post-frame visibility check is pending, so a burst of scroll
  /// ticks queues one measurement rather than one per tick.
  bool _checkQueued = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Read the reduced-motion preference here rather than in initState, where
    // the MediaQuery is not yet available to depend on.
    if (AppMotion.isReduced(context)) return;
    final feed = ScrollVisibilityScope.maybeOf(context);
    if (feed == null) {
      // No scroll feed above this element — the nav shell, a dialog. Run on
      // mount, as this widget always has.
      _arm();
      return;
    }
    _pixels = feed;
    feed.addListener(_onPageMoved);
    _queueCheck();
  }

  @override
  void dispose() {
    _stopWatching();
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onPageMoved() {
    if (_delayDone) {
      if (widget.loop) _syncLoop();
      return;
    }
    if (!_armed) _queueCheck();
  }

  /// Asks for a measurement once the current frame has laid out; the sweep
  /// arms the first time its surface is actually on screen.
  void _queueCheck() {
    if (_checkQueued || _armed) return;
    _checkQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkQueued = false;
      if (!mounted || _armed) return;
      if (isOnScreen(context)) _arm();
    });
  }

  /// The surface has been seen: run [LightSweep.delay], then play.
  void _arm() {
    if (_armed) return;
    _armed = true;
    if (widget.delay == Duration.zero) {
      _afterDelay();
      return;
    }
    _timer = Timer(widget.delay, () {
      if (!mounted) return;
      _afterDelay();
    });
  }

  void _afterDelay() {
    _delayDone = true;
    if (widget.loop) {
      // A loop keeps its feed so it can pause whenever the surface leaves the
      // viewport; without a feed it simply runs, as it always has.
      if (_pixels == null) {
        _controller.repeat();
        _running = true;
        return;
      }
      _syncLoop();
      return;
    }
    // One-shot: the crossing belongs to the moment the surface was seen, so
    // the feed is no longer needed.
    _stopWatching();
    _controller.forward();
  }

  /// Starts or stops an ambient loop so it only ticks while it can be seen.
  void _syncLoop() {
    if (!mounted || AppMotion.isReduced(context)) return;
    final visible = isOnScreen(context);
    if (visible && !_running) {
      _controller.repeat();
      _running = true;
    } else if (!visible && _running) {
      _controller.stop();
      _running = false;
    }
  }

  void _stopWatching() {
    _pixels?.removeListener(_onPageMoved);
    _pixels = null;
  }

  @override
  Widget build(BuildContext context) {
    // The band repaints every tick of its animation; a boundary of its own
    // keeps that repaint from reaching up through the card it sits on.
    return RepaintBoundary(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              // The band travels from fully off the leading edge to fully off
              // the trailing edge, so it never pops in or out.
              final head =
                  -widget.spread + _controller.value * (1 + widget.spread * 2);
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
      ),
    );
  }
}
