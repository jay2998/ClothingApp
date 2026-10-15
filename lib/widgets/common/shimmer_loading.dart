import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_radius.dart';
import 'scroll_visibility.dart';

/// Luxury Shimmer effect container with sweeping gradient beam.
///
/// The sweep is decoration, so with reduced motion requested the placeholder
/// simply holds its tint — still obviously a loading frame, with nothing
/// travelling across it. Inside a screen that publishes a
/// [ScrollVisibilityScope] the ticker also parks while the placeholder is
/// scrolled out of view, so a grid below the fold costs nothing.
class ShimmerLoading extends StatefulWidget {
  final Widget child;
  final bool isLoading;
  final Color? baseColor;
  final Color? highlightColor;

  const ShimmerLoading({
    super.key,
    required this.child,
    this.isLoading = true,
    this.baseColor,
    this.highlightColor,
  });

  @override
  State<ShimmerLoading> createState() => _ShimmerLoadingState();
}

class _ShimmerLoadingState extends State<ShimmerLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  /// True once the settings have been read, so a later dependency change (a
  /// theme swap, a text scale change) never restarts the sweep mid-flight.
  bool _started = false;

  /// True while the sweep is running.
  bool _running = false;

  /// True when the platform has asked for reduced motion.
  bool _reduced = false;

  /// The page's scroll feed above this placeholder, kept while mounted so the
  /// sweep can pause and resume with the scroll.
  ValueListenable<double>? _pixels;

  /// True while a post-frame visibility check is pending, so a burst of scroll
  /// ticks queues one measurement rather than one per tick.
  bool _checkQueued = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Reduced motion arrives through MediaQuery, which is only readable here
    // rather than in initState.
    _reduced = AppMotion.isReduced(context);
    if (_reduced) return;
    final feed = ScrollVisibilityScope.maybeOf(context);
    if (feed == null) {
      // No scroll feed above this element — sweep continuously, as ever.
      _controller.repeat();
      _running = true;
      return;
    }
    _pixels = feed;
    feed.addListener(_queueCheck);
    _queueCheck();
  }

  @override
  void didUpdateWidget(covariant ShimmerLoading oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isLoading != widget.isLoading) _sync();
  }

  @override
  void dispose() {
    _pixels?.removeListener(_queueCheck);
    _controller.dispose();
    super.dispose();
  }

  /// Syncs the sweep with the viewport once the current frame has laid out.
  void _queueCheck() {
    if (_checkQueued) return;
    _checkQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkQueued = false;
      if (!mounted) return;
      _sync();
    });
  }

  /// Starts the sweep when the placeholder is on screen and loading, settles
  /// it when either stops being true.
  void _sync() {
    if (_reduced) return;
    final visible = _pixels == null || isOnScreen(context);
    final shouldRun = visible && widget.isLoading;
    if (shouldRun && !_running) {
      _controller.repeat();
      _running = true;
    } else if (!shouldRun && _running) {
      _controller.stop();
      _running = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isLoading) {
      return widget.child;
    }

    // Reduced motion: a still skeleton. Its tint already reads as "waiting";
    // nothing has to travel across it.
    if (_reduced) return widget.child;

    final base = widget.baseColor ?? AppColors.skeleton;
    final highlight = widget.highlightColor ?? AppColors.skeletonHighlight;

    // The shader repaints every tick; a boundary of its own keeps that
    // repaint from reaching up through the list or section it sits in.
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) {
              final double value = _controller.value;
              final double slide = -0.5 + (value * 2.0);
              return LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [base, highlight, base],
                stops: [
                  (slide - 0.25).clamp(0.0, 1.0),
                  slide.clamp(0.0, 1.0),
                  (slide + 0.25).clamp(0.0, 1.0),
                ],
              ).createShader(bounds);
            },
            child: widget.child,
          );
        },
      ),
    );
  }
}

/// Shimmer Container Box
class ShimmerBox extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final Color? color;

  const ShimmerBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = AppRadius.sm,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color ?? AppColors.skeleton,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}
