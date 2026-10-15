import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import 'scroll_visibility.dart';

/// Fades and lifts its child into place a beat after [index] * stagger.
///
/// Used for grid and list items on first load. The delay is capped so long
/// lists finish revealing in a reasonable time.
///
/// The entrance is a fade plus a rise by default; [scale] adds the settle a
/// card does when it lands, which is what makes a carousel of product cards
/// read as dealt onto the page rather than pasted on.
///
/// Inside a screen that publishes a [ScrollVisibilityScope], the stagger does
/// not start until the cell has actually arrived on screen — rows below the
/// fold deal themselves in as the shopper scrolls to them. Screens without a
/// scope reveal on mount, as before.
class StaggeredCell extends StatefulWidget {
  final int index;
  final Widget child;
  final Duration duration;
  final Duration stagger;

  /// Vertical travel, in logical pixels. Overrides [AppMotion.riseOffset]'s
  /// fraction when non-zero.
  final double? dy;

  /// Horizontal travel, in logical pixels.
  final double dx;

  /// Scale the child settles from. Below 1.0 it grows gently into place.
  final double scale;

  /// Longest delay any single cell will wait.
  static const int maxStaggerSteps = 8;

  const StaggeredCell({
    super.key,
    required this.index,
    required this.child,
    this.duration = AppMotion.base,
    this.stagger = AppMotion.stagger,
    this.dy,
    this.dx = 0,
    this.scale = 1.0,
  });

  @override
  State<StaggeredCell> createState() => _StaggeredCellState();
}

class _StaggeredCellState extends State<StaggeredCell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  late final Animation<double> _fade = _controller;
  late final Animation<double> _settle = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.spring,
  );

  Timer? _timer;

  /// Set once the stagger has been granted — scheduled or played outright —
  /// so a later dependency change never restarts it.
  bool _granted = false;

  /// The page's scroll feed above this cell while it is still waiting for its
  /// row to arrive on screen. Null without a scope, and null again once the
  /// stagger has been granted.
  ValueListenable<double>? _pixels;

  /// True while a post-frame visibility check is pending, so a burst of scroll
  /// ticks queues one measurement rather than one per tick.
  bool _checkQueued = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The stagger is decoration, so with motion reduced the cell simply
    // appears — read here rather than in initState, where MediaQuery cannot
    // be depended on yet.
    if (AppMotion.isReduced(context)) {
      _timer?.cancel();
      _granted = true;
      _stopWatching();
      _controller.value = 1;
      return;
    }
    if (_granted || _pixels != null) return;
    final feed = ScrollVisibilityScope.maybeOf(context);
    if (feed == null) {
      // No scroll feed above this element — reveal on mount, as always.
      _grant();
      return;
    }
    _pixels = feed;
    feed.addListener(_queueCheck);
    _queueCheck();
  }

  @override
  void dispose() {
    _stopWatching();
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Asks for a measurement once the current frame has laid out.
  void _queueCheck() {
    if (_checkQueued || _granted) return;
    _checkQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkQueued = false;
      if (!mounted || _granted) return;
      if (isOnScreen(context)) _grant();
    });
  }

  /// Starts the stagger: the same schedule as ever — nothing for the first
  /// cell, [StaggeredCell.stagger] per step after it, capped — now anchored
  /// to the moment the cell became visible instead of the moment it mounted.
  void _grant() {
    if (_granted) return;
    _granted = true;
    _stopWatching();
    // Only reads values off the widget, so it is safe to run from a callback.
    if (widget.stagger == Duration.zero) {
      _controller.value = 1;
      return;
    }
    final steps = widget.index.clamp(0, StaggeredCell.maxStaggerSteps);
    if (steps == 0) {
      _controller.forward();
      return;
    }
    _timer = Timer(widget.stagger * steps, () {
      if (mounted) _controller.forward();
    });
  }

  void _stopWatching() {
    _pixels?.removeListener(_queueCheck);
    _pixels = null;
  }

  @override
  Widget build(BuildContext context) {
    // Rows can shift under a cell without the page scrolling — data arriving,
    // a filter applying. Re-measure whenever the parent rebuilds.
    if (!_granted && _pixels != null) _queueCheck();

    Widget result = widget.child;

    if (widget.scale != 1.0) {
      result = ScaleTransition(
        scale: Tween<double>(begin: widget.scale, end: 1.0).animate(_settle),
        child: result,
      );
    }

    // An explicit pixel rise travels that many logical pixels; otherwise the
    // shared fraction of the cell's own height travels with it. Both keep the
    // fade in place — the cell is always opaque once it has landed.
    final dy = widget.dy;
    if (dy != null || widget.dx != 0) {
      final begin = Offset(widget.dx, dy ?? AppMotion.riseOffset);
      result = AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.translate(
          offset: Offset(begin.dx, begin.dy) * (1 - _controller.value),
          child: child,
        ),
        child: result,
      );
    } else {
      result = SlideTransition(
        position:
            Tween<Offset>(
              begin: const Offset(0, AppMotion.riseOffset),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: _controller,
                curve: AppMotion.enterDecelerate,
              ),
            ),
        child: result,
      );
    }

    return FadeTransition(opacity: _fade, child: result);
  }
}
