import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/constants/app_motion.dart';
import 'scroll_visibility.dart';

/// A horizontal rail of fixed-width tiles that drifts forward on its own,
/// looping seamlessly through a repeated copy of its children.
///
/// The marquee move: the rail never sits still, so a shopper glancing at the
/// screen reads it as "keep browsing" rather than as a row that happens to
/// end. The children are laid out three times over; the drift wraps by one
/// loop width, at which point the repeated copy is on screen and the wrap is
/// invisible. A [TickerMode] that goes quiet (an inactive tab) or a surface
/// that scrolls away parks the drift entirely, so it costs nothing while it
/// cannot be seen; a drag or a coasting settle hands the rail to the shopper
/// and the drift picks up once the rail is at rest again.
///
/// With reduced motion requested the rail never drifts on its own — it stays
/// a plain swipeable list. Without a [ScrollVisibilityScope] above it, it
/// drifts whenever it is built.
class DriftingCarousel extends StatefulWidget {
  /// How many distinct tiles the rail holds. The rail renders this many
  /// times over, so only distinct content belongs here.
  final int itemCount;

  /// Builds tile [index] (always a distinct index, 0..itemCount-1).
  final IndexedWidgetBuilder itemBuilder;

  /// Width of one tile, and the gap that follows it.
  final double itemWidth;
  final double itemGap;

  /// Height reserved for the rail; tiles lay out from the top of it.
  final double height;

  /// Drift speed in logical pixels per second.
  final double speed;

  const DriftingCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.itemWidth,
    required this.itemGap,
    required this.height,
    this.speed = 34,
  });

  @override
  State<DriftingCarousel> createState() => _DriftingCarouselState();
}

class _DriftingCarouselState extends State<DriftingCarousel>
    with TickerProviderStateMixin {
  /// How many times the children are laid out. Three is the smallest count
  /// that always covers a viewport at both ends of the wrap: the drift wraps
  /// by one loop, and the copy after it must still fill the screen.
  static const int _copies = 3;

  final ScrollController _controller = ScrollController();

  late final Ticker _ticker = createTicker(_onTick);

  /// The previous tick, so the advance can use real elapsed time. Null while
  /// the ticker is (re)starting, which anchors the clock on the first tick.
  Duration? _lastElapsed;

  /// Set once the reduced-motion preference and the scroll feed have been
  /// read, so a later dependency change never starts a second drift.
  bool _started = false;

  /// Whether the rail currently overlaps the viewport. Assumed true when no
  /// scope is published above it.
  bool _onScreen = true;

  /// The page's scroll feed above this rail, for as long as it is mounted.
  ValueListenable<double>? _pixels;

  /// True while a post-frame visibility check is pending.
  bool _checkQueued = false;

  /// One full pass over the distinct tiles, the distance the drift wraps by.
  double get _loopWidth =>
      widget.itemCount * (widget.itemWidth + widget.itemGap);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Reduced motion: the rail never drifts on its own. Read here rather than
    // in initState, where the MediaQuery is not yet available to depend on.
    if (AppMotion.isReduced(context)) return;
    final feed = ScrollVisibilityScope.maybeOf(context);
    if (feed == null) {
      // No scroll feed above this element — drift whenever built.
      _syncTicker();
      return;
    }
    _onScreen = false;
    _pixels = feed;
    feed.addListener(_queueCheck);
    _queueCheck();
  }

  @override
  void dispose() {
    _pixels?.removeListener(_queueCheck);
    _ticker.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Asks for a measurement once the current frame has laid out, so the drift
  /// only starts once the rail can actually be seen.
  void _queueCheck() {
    if (_checkQueued) return;
    _checkQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkQueued = false;
      if (!mounted) return;
      final visible = isOnScreen(context);
      if (visible == _onScreen) return;
      _onScreen = visible;
      _syncTicker();
    });
  }

  /// Starts or parks the drift so it only runs while it can be seen. A
  /// [TickerMode] that goes quiet (an inactive tab) mutes the ticker beneath
  /// it without stopping it, which parks this the same way.
  void _syncTicker() {
    if (!mounted) return;
    final shouldRun = _started && _onScreen && !AppMotion.isReduced(context);
    if (shouldRun && !_ticker.isActive) {
      _lastElapsed = null;
      _ticker.start();
    } else if (!shouldRun && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    if (_lastElapsed == null) {
      _lastElapsed = elapsed;
      return;
    }
    final dt = (elapsed - _lastElapsed!).inMicroseconds / 1e6;
    _lastElapsed = elapsed;
    if (dt <= 0) return;

    final position = _controller.position;
    if (!position.hasPixels || !position.hasContentDimensions) return;
    // The shopper is dragging or the rail is coasting to a stop: hands off
    // until it is at rest again.
    if (position.isScrollingNotifier.value) return;

    final loop = _loopWidth;
    // The wrap is only invisible while the rail can scroll at least one loop
    // (so the copy is genuinely on screen) — otherwise, hold still.
    if (loop <= 0 || position.maxScrollExtent < loop) return;

    var next = position.pixels + widget.speed * dt;
    while (next > position.maxScrollExtent) {
      next -= loop;
    }
    while (next < position.minScrollExtent) {
      next += loop;
    }
    // `jumpTo` rather than `setPixels`: the rail advances at rest, with no
    // scroll activity behind it, which is exactly what `setPixels` asserts
    // against. The jump leaves the activity idle, so the drag check above
    // never mistakes the drift for the shopper.
    if (next != position.pixels) position.jumpTo(next);
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        height: widget.height,
        child: ListView.separated(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          itemCount: widget.itemCount * _copies,
          separatorBuilder: (_, _) => SizedBox(width: widget.itemGap),
          itemBuilder: (context, index) => SizedBox(
            width: widget.itemWidth,
            child: widget.itemBuilder(context, index % widget.itemCount),
          ),
        ),
      ),
    );
  }
}
