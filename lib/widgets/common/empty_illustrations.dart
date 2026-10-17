import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Line-art illustrations for the empty states, drawn to a shared grammar: a
/// single rounded stroke in [AppColors.textPrimary] on the page colour,
/// nothing filled. Each is a plain [CustomPaint], so there is no asset to
/// load and the mark scales cleanly with the system text size.
///
/// [HeartHangerEmpty] stands for a wishlist, [ToteBagEmpty] for the bag, and
/// [FoldedGarmentEmpty] for orders.

// ---------------------------------------------------------------------------
// Shared scaffolding
// ---------------------------------------------------------------------------

/// One rounded stroke, matching across every illustration.
Paint _line(Color color, double strokeWidth) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = strokeWidth
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// The heart outline, fitted to the box it is drawn into.
Path _heartPath(Size size) {
  final w = size.width;
  final h = size.height;
  return Path()
    ..moveTo(w * 0.5, h * 0.92)
    ..cubicTo(w * 0.06, h * 0.60, w * 0.16, h * 0.14, w * 0.5, h * 0.36)
    ..cubicTo(w * 0.84, h * 0.14, w * 0.94, h * 0.60, w * 0.5, h * 0.92)
    ..close();
}

/// Square-ish canvas with a semantic label, so the drawing is announced as an
/// image rather than skipped.
class _Illustration extends StatelessWidget {
  final CustomPainter painter;
  final double size;
  final String semanticsLabel;

  const _Illustration({
    required this.painter,
    required this.size,
    required this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: semanticsLabel,
      child: SizedBox(
        height: size * 0.92,
        width: size,
        child: CustomPaint(painter: painter),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Wishlist — a hanger with a heart
// ---------------------------------------------------------------------------

/// A clothes hanger with a heart hanging beneath it, for the wishlist.
class HeartHangerEmpty extends StatelessWidget {
  final double size;
  final Color? color;
  final double strokeWidth;

  const HeartHangerEmpty({
    super.key,
    this.size = 120,
    this.color,
    this.strokeWidth = 1.4,
  });

  @override
  Widget build(BuildContext context) {
    return _Illustration(
      size: size,
      semanticsLabel: 'Empty wishlist',
      painter: _HeartHangerPainter(
        color: color ?? AppColors.textPrimary,
        strokeWidth: strokeWidth,
      ),
    );
  }
}

class _HeartHangerPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  _HeartHangerPainter({required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = _line(color, strokeWidth);
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // Hook, curling back on itself.
    final hook = Path()
      ..moveTo(cx, h * 0.26)
      ..cubicTo(
        cx - w * 0.02, h * 0.16,
        cx - w * 0.14, h * 0.16,
        cx - w * 0.14, h * 0.08,
      )
      ..cubicTo(cx - w * 0.14, h * 0.0, cx - w * 0.02, h * 0.0, cx, h * 0.045);
    canvas.drawPath(hook, paint);

    // Shoulders and bar.
    final body = Path()
      ..moveTo(cx, h * 0.26)
      ..lineTo(cx, h * 0.34)
      ..lineTo(w * 0.95, h * 0.66)
      ..lineTo(w * 0.05, h * 0.66)
      ..lineTo(cx, h * 0.34)
      ..close();
    canvas.drawPath(body, paint);
    canvas.drawLine(
      Offset(w * 0.05, h * 0.66),
      Offset(w * 0.95, h * 0.66),
      paint,
    );

    // The saved piece: a heart beneath the bar.
    final heart = w * 0.26;
    canvas.save();
    canvas.translate(cx - heart / 2, h * 0.82 - heart / 2);
    canvas.drawPath(_heartPath(Size(heart, heart)), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeartHangerPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

// ---------------------------------------------------------------------------
// Bag — a tote
// ---------------------------------------------------------------------------

/// A tote bag, for an empty shopping bag.
class ToteBagEmpty extends StatelessWidget {
  final double size;
  final Color? color;
  final double strokeWidth;

  const ToteBagEmpty({
    super.key,
    this.size = 120,
    this.color,
    this.strokeWidth = 1.4,
  });

  @override
  Widget build(BuildContext context) {
    return _Illustration(
      size: size,
      semanticsLabel: 'Empty bag',
      painter: _ToteBagPainter(
        color: color ?? AppColors.textPrimary,
        strokeWidth: strokeWidth,
      ),
    );
  }
}

class _ToteBagPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  _ToteBagPainter({required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = _line(color, strokeWidth);
    final w = size.width;
    final h = size.height;

    // Handle: a soft U rising from the top of the body.
    final handle = Path()
      ..moveTo(w * 0.34, h * 0.40)
      ..cubicTo(w * 0.34, h * 0.12, w * 0.66, h * 0.12, w * 0.66, h * 0.40);
    canvas.drawPath(handle, paint);

    // Body.
    final body = RRect.fromRectAndRadius(
      Rect.fromLTRB(w * 0.16, h * 0.36, w * 0.84, h * 0.92),
      Radius.circular(w * 0.07),
    );
    canvas.drawRRect(body, paint);

    // Top hem.
    canvas.drawLine(
      Offset(w * 0.16, h * 0.48),
      Offset(w * 0.84, h * 0.48),
      paint,
    );
  }

  @override
  bool shouldRepaint(_ToteBagPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

// ---------------------------------------------------------------------------
// Orders — a folded garment
// ---------------------------------------------------------------------------

/// A folded, collared garment, for an order history with nothing in it yet.
class FoldedGarmentEmpty extends StatelessWidget {
  final double size;
  final Color? color;
  final double strokeWidth;

  const FoldedGarmentEmpty({
    super.key,
    this.size = 120,
    this.color,
    this.strokeWidth = 1.4,
  });

  @override
  Widget build(BuildContext context) {
    return _Illustration(
      size: size,
      semanticsLabel: 'No orders',
      painter: _FoldedGarmentPainter(
        color: color ?? AppColors.textPrimary,
        strokeWidth: strokeWidth,
      ),
    );
  }
}

class _FoldedGarmentPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  _FoldedGarmentPainter({required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = _line(color, strokeWidth);
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // The folded panel.
    final panel = RRect.fromRectAndRadius(
      Rect.fromLTRB(w * 0.16, h * 0.34, w * 0.84, h * 0.86),
      Radius.circular(w * 0.06),
    );
    canvas.drawRRect(panel, paint);

    // Collar: a V at the top edge.
    final collar = Path()
      ..moveTo(cx - w * 0.13, h * 0.34)
      ..lineTo(cx, h * 0.47)
      ..lineTo(cx + w * 0.13, h * 0.34);
    canvas.drawPath(collar, paint);

    // Folds, drawn in from each shoulder.
    canvas.drawLine(
      Offset(w * 0.16, h * 0.34),
      Offset(w * 0.30, h * 0.47),
      paint,
    );
    canvas.drawLine(
      Offset(w * 0.84, h * 0.34),
      Offset(w * 0.70, h * 0.47),
      paint,
    );

    // The crease across the middle of the fold.
    canvas.drawLine(
      Offset(w * 0.16, h * 0.64),
      Offset(w * 0.84, h * 0.64),
      paint,
    );
  }

  @override
  bool shouldRepaint(_FoldedGarmentPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

// ---------------------------------------------------------------------------
// Offline — a cloud with no signal
// ---------------------------------------------------------------------------

/// A cloud floating over a flat, broken line, for when the network dropped and
/// the order history cannot reload.
class CloudOfflineEmpty extends StatelessWidget {
  final double size;
  final Color? color;
  final double strokeWidth;

  const CloudOfflineEmpty({
    super.key,
    this.size = 120,
    this.color,
    this.strokeWidth = 1.4,
  });

  @override
  Widget build(BuildContext context) {
    return _Illustration(
      size: size,
      semanticsLabel: 'Offline',
      painter: _CloudOfflinePainter(
        color: color ?? AppColors.textPrimary,
        strokeWidth: strokeWidth,
      ),
    );
  }
}

class _CloudOfflinePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  _CloudOfflinePainter({required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = _line(color, strokeWidth);
    final w = size.width;
    final h = size.height;

    // A soft cloud: two rounded humps over a wide base.
    final cloud = Path()
      ..moveTo(w * 0.2, h * 0.68)
      ..cubicTo(w * 0.06, h * 0.68, w * 0.04, h * 0.5, w * 0.15, h * 0.47)
      ..cubicTo(w * 0.26, h * 0.3, w * 0.52, h * 0.3, w * 0.62, h * 0.45)
      ..cubicTo(w * 0.82, h * 0.4, w * 0.98, h * 0.52, w * 0.83, h * 0.68)
      ..close();
    canvas.drawPath(cloud, paint);

    // The dropped line beneath, its hump slumped.
    final ground = Path()
      ..moveTo(w * 0.18, h * 0.82)
      ..quadraticBezierTo(w * 0.3, h * 0.78, w * 0.42, h * 0.82)
      ..quadraticBezierTo(w * 0.54, h * 0.86, w * 0.66, h * 0.82)
      ..quadraticBezierTo(w * 0.78, h * 0.78, w * 0.88, h * 0.82);
    canvas.drawPath(ground, paint);
  }

  @override
  bool shouldRepaint(_CloudOfflinePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

// ---------------------------------------------------------------------------
// Server problem — a parcel needing attention
// ---------------------------------------------------------------------------

/// A boxed parcel marked with an exclamation, for when the server hiccups and
/// an order history cannot load.
class ParcelSnagEmpty extends StatelessWidget {
  final double size;
  final Color? color;
  final double strokeWidth;

  const ParcelSnagEmpty({
    super.key,
    this.size = 120,
    this.color,
    this.strokeWidth = 1.4,
  });

  @override
  Widget build(BuildContext context) {
    return _Illustration(
      size: size,
      semanticsLabel: 'Order could not load',
      painter: _ParcelSnagPainter(
        color: color ?? AppColors.textPrimary,
        strokeWidth: strokeWidth,
      ),
    );
  }
}

class _ParcelSnagPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  _ParcelSnagPainter({required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = _line(color, strokeWidth);
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // The parcel body and its lid.
    final body = RRect.fromRectAndRadius(
      Rect.fromLTRB(w * 0.2, h * 0.32, w * 0.8, h * 0.86),
      Radius.circular(w * 0.05),
    );
    canvas.drawRRect(body, paint);
    canvas.drawLine(
      Offset(w * 0.2, h * 0.44),
      Offset(w * 0.8, h * 0.44),
      paint,
    );

    // The exclamation standing on the lid.
    canvas.drawLine(
      Offset(cx, h * 0.52),
      Offset(cx, h * 0.68),
      paint,
    );
    canvas.drawCircle(
      Offset(cx, h * 0.77),
      w * 0.03,
      paint,
    );
  }

  @override
  bool shouldRepaint(_ParcelSnagPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}
