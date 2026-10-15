import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';

/// A slow, endless drift and zoom over its child — the "living photograph"
/// move that editorial hero images carry.
///
/// The scale breathes between [from] and [to] on a reverse loop, so the frame
/// never sits perfectly still and the hero reads as a shot rather than a
/// poster. With reduced motion requested it holds still at [from].
class KenBurns extends StatefulWidget {
  /// Resting scale, and the far end of the breathing loop.
  final double from;
  final double to;

  /// How long one half of the loop takes.
  final Duration duration;

  /// Nudges the frame as it zooms, so the motion has a direction rather than
  /// growing out of the centre.
  final Offset drift;

  final Widget child;

  const KenBurns({
    super.key,
    required this.child,
    this.from = 1.0,
    this.to = 1.09,
    this.duration = AppMotion.ambientLoop,
    this.drift = const Offset(0, -8),
  });

  @override
  State<KenBurns> createState() => _KenBurnsState();
}

class _KenBurnsState extends State<KenBurns>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  /// Whether the loop has been started, so a later dependency change (a text
  /// scale change, a theme swap) never restarts it.
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Reduced motion: hold still. Read here rather than in initState, where
    // the MediaQuery is not yet available to depend on.
    if (AppMotion.isReduced(context)) {
      _controller.value = 0;
      return;
    }
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = Curves.easeInOutSine.transform(_controller.value);
        final scale = widget.from + (widget.to - widget.from) * t;
        return Transform.scale(
          scale: scale,
          alignment: Alignment.center,
          child: Transform.translate(
            offset: widget.drift * t,
            child: child,
          ),
        );
      },
    );
  }
}
