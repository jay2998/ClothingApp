import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// A subtle dashed rule, like a stitch line, for separating sections.
class StitchDivider extends StatelessWidget {
  final Color? color;
  final double thickness;
  final double dashLength;
  final double gapLength;
  final double indent;

  const StitchDivider({
    super.key,
    this.color,
    this.thickness = 1,
    this.dashLength = 5,
    this.gapLength = 4,
    this.indent = 0,
  });

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: indent),
        child: SizedBox(
          height: thickness,
          width: double.infinity,
          child: CustomPaint(
            painter: _StitchPainter(
              color: color ?? AppColors.lineStrong,
              thickness: thickness,
              dashLength: dashLength,
              gapLength: gapLength,
            ),
          ),
        ),
      ),
    );
  }
}

class _StitchPainter extends CustomPainter {
  final Color color;
  final double thickness;
  final double dashLength;
  final double gapLength;

  _StitchPainter({
    required this.color,
    required this.thickness,
    required this.dashLength,
    required this.gapLength,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;

    final y = size.height / 2;
    final step = dashLength + gapLength;
    var x = 0.0;
    while (x < size.width) {
      // Clip the final dash so it never paints past the edge.
      canvas.drawLine(
        Offset(x, y),
        Offset(x + dashLength < size.width ? x + dashLength : size.width, y),
        paint,
      );
      x += step;
    }
  }

  @override
  bool shouldRepaint(_StitchPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.thickness != thickness ||
      oldDelegate.dashLength != dashLength ||
      oldDelegate.gapLength != gapLength;
}
