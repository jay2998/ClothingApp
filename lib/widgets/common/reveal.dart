import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import 'scroll_visibility.dart';

/// Fades, lifts and settles its child into place, [delay] after it becomes
/// visible.
///
/// The building block for every entrance on the home screen: the hero's copy,
/// department tiles, section headings and the cards inside them. Compose
/// several with rising [delay] values and a page reads as one choreographed
/// reveal rather than a wall of content snapping into place.
///
/// Inside a screen that publishes a [ScrollVisibilityScope], the clock only
/// starts once the element has actually scrolled into the viewport — so a
/// section below the fold plays its entrance as the shopper arrives at it,
/// instead of finishing unseen while they are still at the top of the page.
/// Screens without a scope (the nav shell, dialogs) reveal on mount as before.
///
/// Nothing here is decorative-only in the accessibility sense — with the
/// platform's "remove animations" switch on, the child is simply placed at its
/// final position on the first frame.
class Reveal extends StatefulWidget {
  /// The content to animate in.
  final Widget child;

  /// How long to wait after the reveal has been granted — on mount for
  /// screens without a scroll feed, once visible for those with one.
  final Duration delay;

  /// Length of the animation itself.
  final Duration duration;

  /// Horizontal travel, in logical pixels, from the resting position.
  final double dx;

  /// Vertical travel, in logical pixels. Positive values rise from below.
  final double dy;

  /// Scale to start from. Leave at 1.0 for a pure fade-and-lift.
  final double scale;

  /// Whether to fade at all. Off for a slide that stays fully opaque.
  final bool fade;

  final Curve curve;

  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppMotion.base,
    this.dx = 0,
    this.dy = AppMotion.revealRise,
    this.scale = 1.0,
    this.fade = true,
    this.curve = AppMotion.enterDecelerate,
  });

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  Timer? _timer;

  /// Set once the reveal has been granted — scheduled or played outright — so
  /// a later dependency change never restarts it or stalls it behind a second
  /// timer.
  bool _scheduled = false;

  /// The page's scroll feed above this reveal while it is still waiting for
  /// its element to arrive on screen. Null without a scope, and null again
  /// once the reveal has been granted.
  ValueListenable<double>? _pixels;

  /// True while a post-frame visibility check is pending, so a burst of scroll
  /// ticks queues one measurement rather than one per tick.
  bool _checkQueued = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduced motion: place the child at its resting position at once —
    // nothing waits, nothing moves. The preference is only readable here; the
    // MediaQuery is not available before the element is mounted.
    if (AppMotion.isReduced(context)) {
      _timer?.cancel();
      _scheduled = true;
      _stopWatching();
      _controller.value = 1;
      return;
    }
    if (_scheduled || _pixels != null) return;
    final feed = ScrollVisibilityScope.maybeOf(context);
    if (feed == null) {
      // No scroll feed above this element — the nav shell, a dialog. Reveal
      // on mount, as this widget always has.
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
    if (_checkQueued || _scheduled) return;
    _checkQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkQueued = false;
      if (!mounted || _scheduled) return;
      if (isOnScreen(context)) _grant();
    });
  }

  /// Plays the reveal after [Reveal.delay], dropping the scroll feed: once
  /// granted, the entrance belongs to the element whether or not the shopper
  /// keeps scrolling.
  void _grant() {
    if (_scheduled) return;
    _scheduled = true;
    _stopWatching();
    if (widget.delay == Duration.zero) {
      _controller.forward();
      return;
    }
    _timer = Timer(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  void _stopWatching() {
    _pixels?.removeListener(_queueCheck);
    _pixels = null;
  }

  @override
  Widget build(BuildContext context) {
    // Content can shift under a reveal without the page scrolling — data
    // arriving, a banner dismissing. Re-measure whenever the parent rebuilds.
    if (!_scheduled && _pixels != null) _queueCheck();

    final curved = CurvedAnimation(parent: _controller, curve: widget.curve);

    Widget result = widget.child;

    if (widget.fade) {
      result = FadeTransition(opacity: curved, child: result);
    }
    if (widget.scale != 1.0) {
      result = ScaleTransition(
        scale: Tween<double>(begin: widget.scale, end: 1.0).animate(curved),
        child: result,
      );
    }
    if (widget.dx != 0 || widget.dy != 0) {
      result = AnimatedBuilder(
        animation: curved,
        builder: (context, child) => Transform.translate(
          offset: Offset(widget.dx, widget.dy) * (1 - curved.value),
          child: child,
        ),
        child: result,
      );
    }

    return result;
  }
}
