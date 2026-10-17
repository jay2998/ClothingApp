import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_motion.dart';

/// Branded indeterminate loader: a hairline that sweeps back and forth.
///
/// Replaces bare spinners for page and section level loading states.
class AppLoadingLine extends StatefulWidget {
  final double width;
  final double height;
  final Color? color;

  const AppLoadingLine({
    super.key,
    this.width = double.infinity,
    this.height = 2,
    this.color,
  });

  @override
  State<AppLoadingLine> createState() => _AppLoadingLineState();
}

class _AppLoadingLineState extends State<AppLoadingLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.slow,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      liveRegion: true,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Align(
              alignment: Alignment(-1 + 2 * _controller.value, 0),
              child: FractionallySizedBox(
                widthFactor: 0.45,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: widget.color ?? AppColors.accentGold,
                    borderRadius: BorderRadius.circular(widget.height),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
