import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';

/// A price label drawn like a paper hang tag: a notched top corner with a
/// punched hole, the price set into the body.
///
/// Drawn rather than composed so the notch stays crisp at any size.
class HangTag extends StatelessWidget {
  /// Usually the formatted price, e.g. "Rs. 249".
  final String price;

  /// Optional leading text, e.g. a currency symbol or "was".
  final String? prefix;

  final double height;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final double fontSize;

  const HangTag({
    super.key,
    required this.price,
    this.prefix,
    this.height = 32,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.fontSize = 13,
  });

  @override
  Widget build(BuildContext context) {
    final priceStyle = AppTypography.price.copyWith(
      fontSize: fontSize,
      color: textColor ?? AppColors.textPrimary,
    );
    final prefixStyle = AppTypography.badge.copyWith(
      fontSize: fontSize - 2,
      color: AppColors.textSecondary,
    );

    // Space that clears the notch and the punched hole, so the copy always
    // starts to the right of both.
    final leftInset = height * 0.42;
    final rightInset = height * 0.28;

    return Semantics(
      label: prefix == null ? price : '$prefix $price',
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Measured rather than laid out: the tag is a drawn shape, so its
          // width has to be known before there is a box to lay text out in.
          // The measurement runs at the same text scale the copy will render
          // at — measuring at 1x is what used to leave the box a scale too
          // narrow and the price truncated.
          final painter = TextPainter(
            textScaler: MediaQuery.textScalerOf(context),
            text: TextSpan(
              children: [
                if (prefix != null)
                  TextSpan(text: '$prefix ', style: prefixStyle),
                TextSpan(text: price, style: priceStyle),
              ],
            ),
            maxLines: 1,
            textDirection: TextDirection.ltr,
          )..layout();

          // Text plus the insets that clear the notch and the hole.
          final intrinsic = painter.width + leftInset + rightInset;
          final available = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : intrinsic;

          return SizedBox(
            // Wrapped to its copy, never to the space it is offered, so the
            // shape ends just after the last character.
            width: intrinsic > available ? available : intrinsic,
            height: height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _HangTagPainter(
                      backgroundColor: backgroundColor ?? AppColors.paper,
                      borderColor: borderColor,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    left: leftInset,
                    right: rightInset,
                  ),
                  // The price is never cut off. Given less room than it wants
                  // the whole string scales down to fit rather than ending in
                  // an ellipsis.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (prefix != null) ...[
                          Text(prefix!, style: prefixStyle),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          price,
                          maxLines: 1,
                          softWrap: false,
                          style: priceStyle,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HangTagPainter extends CustomPainter {
  final Color backgroundColor;
  final Color? borderColor;

  /// Notch depth as a fraction of the tag height.
  static const double _notch = 0.42;

  _HangTagPainter({required this.backgroundColor, required this.borderColor});

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final w = size.width;
    final n = h * _notch;
    final corner = h * 0.28;
    final radius = Radius.circular(corner);

    final path = Path()
      ..moveTo(n, 0)
      ..lineTo(w - corner, 0)
      ..arcToPoint(Offset(w, corner), radius: radius)
      ..lineTo(w, h - corner)
      ..arcToPoint(Offset(w - corner, h), radius: radius)
      ..lineTo(corner, h)
      ..arcToPoint(Offset(0, h - corner), radius: radius)
      ..lineTo(0, n)
      ..lineTo(n, 0)
      ..close();

    canvas.drawPath(path, Paint()..color = backgroundColor);
    final border = borderColor;
    if (border != null) {
      canvas.drawPath(
        path,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    // The punched hole, in the body of the tag and clipped to the outline, so
    // it can never spill past the notch as a stray dot however the tag is
    // scaled.
    canvas.save();
    canvas.clipPath(path);
    canvas.drawCircle(
      Offset(h * 0.30, h * 0.34),
      h * 0.085,
      Paint()..color = border ?? AppColors.lineStrong,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HangTagPainter oldDelegate) =>
      oldDelegate.backgroundColor != backgroundColor ||
      oldDelegate.borderColor != borderColor;
}
