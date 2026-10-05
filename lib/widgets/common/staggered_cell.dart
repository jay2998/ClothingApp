import 'dart:async';

import 'package:flutter/material.dart';
import '../../core/constants/app_motion.dart';

/// Fades and lifts its child into place a beat after [index] * stagger.
///
/// Used for grid and list items on first load. The delay is capped so long
/// lists finish revealing in a reasonable time.
class StaggeredCell extends StatefulWidget {
  final int index;
  final Widget child;
  final Duration duration;
  final Duration stagger;

  /// Longest delay any single cell will wait.
  static const int maxStaggerSteps = 8;

  const StaggeredCell({
    super.key,
    required this.index,
    required this.child,
    this.duration = AppMotion.base,
    this.stagger = AppMotion.stagger,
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
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, AppMotion.riseOffset),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(parent: _controller, curve: AppMotion.enterDecelerate),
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
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
