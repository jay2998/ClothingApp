import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import 'scroll_visibility.dart';

/// A slow, endless drift and zoom over its child — the "living photograph"
/// move that editorial hero images carry.
///
/// The scale breathes between [from] and [to] on a reverse loop, so the frame
/// never sits perfectly still and the hero reads as a shot rather than a
/// poster. With reduced motion requested it holds still at [from].
///
/// Inside a screen that publishes a [ScrollVisibilityScope], the loop only
/// runs while its photograph is on screen — scroll away and it settles, come
/// back and it picks the breath up again — so the ambient motion costs nothing
/// while it cannot be seen. Screens without a scope run continuously.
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

  /// Whether the loop has been considered, so a later dependency change (a
  /// text scale change, a theme swap) never restarts it.
  bool _started = false;

  /// True while the controller is breathing.
  bool _running = false;

  /// The page's scroll feed above this photograph, kept for as long as it is
  /// mounted so the loop can pause and resume with the scroll.
  ValueListenable<double>? _pixels;

  /// True while a post-frame visibility check is pending, so a burst of scroll
  /// ticks queues one measurement rather than one per tick.
  bool _checkQueued = false;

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
    final feed = ScrollVisibilityScope.maybeOf(context);
    if (feed == null) {
      // No scroll feed above this element — breathe continuously, as ever.
      _controller.repeat(reverse: true);
      _running = true;
      return;
    }
    _pixels = feed;
    feed.addListener(_queueCheck);
    _queueCheck();
  }

  @override
  void dispose() {
    _pixels?.removeListener(_queueCheck);
    _controller.dispose();
    super.dispose();
  }

  /// Syncs the loop with the viewport once the current frame has laid out.
  void _queueCheck() {
    if (_checkQueued) return;
    _checkQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkQueued = false;
      if (!mounted) return;
      _sync();
    });
  }

  /// Starts the breath when the photograph is on screen, settles it when it
  /// is not.
  void _sync() {
    if (_pixels == null || AppMotion.isReduced(context)) return;
    final visible = isOnScreen(context);
    if (visible && !_running) {
      _controller.repeat(reverse: true);
      _running = true;
    } else if (!visible && _running) {
      _controller.stop();
      _running = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // The transform repaints every tick; a boundary of its own keeps that
    // repaint from reaching up through the section it sits in.
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final t = Curves.easeInOutSine.transform(_controller.value);
          final scale = widget.from + (widget.to - widget.from) * t;
          return Transform.scale(
            scale: scale,
            alignment: Alignment.center,
            child: Transform.translate(offset: widget.drift * t, child: child),
          );
        },
      ),
    );
  }
}
