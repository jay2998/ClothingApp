import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';

/// A line-drawn clothes hanger, for empty states.
class HangerEmpty extends StatelessWidget {
  final double size;
  final Color? color;
  final double strokeWidth;

  /// Optional caption set under the illustration.
  final String? caption;

  const HangerEmpty({
    super.key,
    this.size = 120,
    this.color,
    this.strokeWidth = 1.4,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Nothing here yet',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: size * 0.92,
            width: size,
            child: CustomPaint(
              painter: _HangerPainter(
                color: color ?? AppColors.textPrimary,
                strokeWidth: strokeWidth,
              ),
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: 12),
            Text(
              caption!,
              style: AppTypography.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class _HangerPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  _HangerPainter({required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // Hook: rises from the neck and curls back on itself.
    final hook = Path()
      ..moveTo(cx, h * 0.30)
      ..cubicTo(
        cx - w * 0.02, h * 0.20,
        cx - w * 0.14, h * 0.20,
        cx - w * 0.14, h * 0.10,
      )
      ..cubicTo(
        cx - w * 0.14, h * 0.01,
        cx - w * 0.02, h * 0.0,
        cx, h * 0.06,
      );
    canvas.drawPath(hook, paint);

    // Shoulders and the body of the hanger.
    final body = Path()
      ..moveTo(cx, h * 0.30)
      ..lineTo(cx, h * 0.40)
      ..lineTo(w * 0.96, h * 0.86)
      ..lineTo(w * 0.04, h * 0.86)
      ..lineTo(cx, h * 0.40)
      ..close();
    canvas.drawPath(body, paint);

    // The hem line, hanging from the bar.
    canvas.drawLine(
      Offset(w * 0.04, h * 0.86),
      Offset(w * 0.96, h * 0.86),
      paint,
    );
  }

  @override
  bool shouldRepaint(_HangerPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}
