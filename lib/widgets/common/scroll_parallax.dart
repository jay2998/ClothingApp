import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Ties its child to a scroll offset published by the page, so imagery drifts
/// past the copy sitting on top of it.
///
/// The drift is measured from the moment the element itself first slides into
/// the viewport, not from the top of the page. An element halfway down the
/// page has not moved at all while the page is still at rest, and tying it to
/// the raw offset would throw the photograph out of its frame before anyone
/// had seen it. Elements that open the page — the hero — enter at offset
/// zero, so for them the drift is simply the page's own offset.
///
/// A [speed] of 0.25 moves the child a quarter of the distance the element has
/// travelled since entering, and [fadeOver] fades it to nothing over that same
/// distance.
///
/// The child always drifts upward, which would leave a gap at the bottom of
/// its frame; [overscan] lays the child out twice the height of the frame so
/// the photograph covers it at every point of the drift. Frames that already
/// end in a deep scrim — the hero — do not need it. The child is expected to
/// be laid out by tight constraints, as it is inside a `Positioned.fill`.
class ScrollParallax extends StatefulWidget {
  /// The page's scroll offset in logical pixels.
  final ValueNotifier<double> offset;

  /// Fraction of the element's own travel mapped onto the child.
  final double speed;

  /// Pixels of travel over which the child fades to nothing. Zero never fades.
  final double fadeOver;

  /// Lays the child out at twice the height of its frame, so the drift never
  /// uncovers the background behind it.
  final bool overscan;

  final Widget child;

  const ScrollParallax({
    super.key,
    required this.offset,
    required this.child,
    this.speed = 0.25,
    this.fadeOver = 0,
    this.overscan = false,
  });

  @override
  State<ScrollParallax> createState() => _ScrollParallaxState();
}

class _ScrollParallaxState extends State<ScrollParallax> {
  /// The page offset at which this element's top edge crosses the bottom of
  /// the viewport — the moment it first becomes visible. Null until measured:
  /// there is no render box to measure on the first frame.
  double? _entry;

  /// Reads the element's position while the page is at rest, which is
  /// scroll-invariant: the document offset it sits at never changes.
  void _measure(double pixels) {
    if (_entry != null) return;
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox ||
        !renderObject.attached ||
        !renderObject.hasSize) {
      return;
    }
    final top = renderObject.localToGlobal(Offset.zero).dy;
    final viewport = MediaQuery.sizeOf(context).height;
    // Clamped so an element that opens the page — one whose top edge starts
    // above the viewport's bottom — drifts from the first pixel, the way the
    // hero always has.
    _entry = math.max(0.0, pixels + top - viewport);
  }

  /// Pixels the element has travelled since it came into view. The child has
  /// not moved at all until the element itself has.
  double _travelled(double pixels) {
    final entry = _entry;
    if (entry == null) return 0;
    return math.max(0.0, pixels - entry);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: widget.offset,
      child: widget.child,
      builder: (context, pixels, child) {
        _measure(pixels);

        // The child never moves down, so all the cover it needs is height it
        // can spill into below the frame.
        Widget result = Transform.translate(
          offset: Offset(0, -_travelled(pixels) * widget.speed),
          child: child,
        );

        if (widget.overscan) {
          result = FractionallySizedBox(
            heightFactor: 2,
            alignment: Alignment.topCenter,
            child: result,
          );
        }

        final travelled = _travelled(pixels);
        if (widget.fadeOver > 0 && travelled > 0) {
          result = Opacity(
            opacity: (1 - travelled / widget.fadeOver).clamp(0.0, 1.0),
            child: result,
          );
        }

        return result;
      },
    );
  }
}
