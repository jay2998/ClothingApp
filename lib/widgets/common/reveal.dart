import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';

/// Fades, lifts and settles its child into place, [delay] after it mounts.
///
/// The building block for every entrance on the home screen: the hero's copy,
/// department tiles, section headings and the cards inside them. Compose
/// several with rising [delay] values and a page reads as one choreographed
/// reveal rather than a wall of content snapping into place.
///
/// Nothing here is decorative-only in the accessibility sense — with the
/// platform's "remove animations" switch on, the child is simply placed at its
/// final position on the first frame.
class Reveal extends StatefulWidget {
  /// The content to animate in.
  final Widget child;

  /// How long to wait after mounting before playing.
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

class _RevealState extends State<Reveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  Timer? _timer;

  /// Set once a delayed reveal has been scheduled, so a later dependency change
  /// never stalls it behind a second timer.
  bool _scheduled = false;

  @override
  void initState() {
    super.initState();
    // A zero delay plays on the very next frame. Anything else waits out its
    // timer, which is set up in didChangeDependencies — the reduced-motion
    // preference is only readable once the MediaQuery is mounted.
    if (widget.delay == Duration.zero) _controller.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.isReduced(context)) {
      _timer?.cancel();
      _controller.value = 1;
      return;
    }
    if (_scheduled || widget.delay == Duration.zero) return;
    _scheduled = true;
    _timer = Timer(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
