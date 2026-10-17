import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';

/// Wraps bottom sheet content so it fades in and slides up slightly on entrance,
/// rather than appearing instantly.
class BottomSheetEntrance extends StatefulWidget {
  final Widget child;

  const BottomSheetEntrance({super.key, required this.child});

  @override
  State<BottomSheetEntrance> createState() => _BottomSheetEntranceState();
}

class _BottomSheetEntranceState extends State<BottomSheetEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppMotion.slow,
      vsync: this,
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(_fade);
    _controller.forward();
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
      builder: (context, child) {
        return FadeTransition(
          opacity: _fade,
          child: SlideTransition(position: _slide, child: child),
        );
      },
      child: widget.child,
    );
  }
}
