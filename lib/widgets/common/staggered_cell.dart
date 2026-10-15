import 'dart:async';

import 'package:flutter/material.dart';
import '../../core/constants/app_motion.dart';

/// Fades and lifts its child into place a beat after [index] * stagger.
///
/// Used for grid and list items on first load. The delay is capped so long
/// lists finish revealing in a reasonable time.
///
/// The entrance is a fade plus a rise by default; [scale] adds the settle a
/// card does when it lands, which is what makes a carousel of product cards
/// read as dealt onto the page rather than pasted on.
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

  @override
  void initState() {
    super.initState();
    // Only reads values off the widget, so it is safe here.
    if (widget.stagger == Duration.zero) {
      _controller.value = 1;
      return;
    }
    final steps = widget.index.clamp(0, StaggeredCell.maxStaggerSteps);
    if (steps == 0) {
      _controller.forward();
    } else {
      _timer = Timer(widget.stagger * steps, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Read the reduced-motion preference here rather than in initState:
    // MediaQuery cannot be depended on before the element is mounted. The
    // stagger is decoration, so with motion reduced the cell simply appears.
    if (AppMotion.isReduced(context)) {
      _timer?.cancel();
      _controller.value = 1;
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
        position: Tween<Offset>(
          begin: const Offset(0, AppMotion.riseOffset),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: _controller, curve: AppMotion.enterDecelerate),
        ),
        child: result,
      );
    }

    return FadeTransition(
      opacity: _fade,
      child: result,
    );
  }
}
