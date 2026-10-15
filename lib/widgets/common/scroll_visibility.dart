import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Publishes a screen's scroll feed to whatever in the tree needs to know
/// when it has scrolled into view.
///
/// A screen that owns a vertical scroll view provides its page offset here —
/// the same notifier it already drives parallax and header condensation from.
/// Widgets below it (entrance reveals, ambient loops) look the scope up
/// without registering a dependency, subscribe while they are waiting, and
/// measure themselves against the viewport whenever the page moves.
///
/// Screens that do not provide a scope are unaffected: the widgets that watch
/// it fall back to running on mount, exactly as they did before.
class ScrollVisibilityScope extends InheritedWidget {
  /// The page's scroll offset in logical pixels.
  final ValueNotifier<double> pixels;

  const ScrollVisibilityScope({
    super.key,
    required this.pixels,
    required super.child,
  });

  /// The feed above [context], or null when the screen does not publish one.
  ///
  /// Deliberately not `dependOnInheritedWidgetOfExactType`: a scroll tick
  /// should call a listener, not rebuild every subscribed widget in the tree.
  static ValueListenable<double>? maybeOf(BuildContext context) {
    final scope = context
        .getInheritedWidgetOfExactType<ScrollVisibilityScope>();
    return scope?.pixels;
  }

  @override
  bool updateShouldNotify(ScrollVisibilityScope oldWidget) =>
      oldWidget.pixels != pixels;
}

/// Whether [context]'s element currently overlaps the viewport vertically.
///
/// Measures the element's own render box in global coordinates, so it works
/// the same for a hero section and for a card nested in a carousel. Elements
/// whose box is not laid out yet — before the first frame, inside a sliver
/// that has not been built — count as not on screen; the next check after
/// layout settles them.
bool isOnScreen(BuildContext context) {
  final renderObject = context.findRenderObject();
  if (renderObject is! RenderBox) return false;
  if (!renderObject.attached || !renderObject.hasSize) return false;
  final topLeft = renderObject.localToGlobal(Offset.zero);
  final height = renderObject.size.height;
  final viewportHeight = MediaQuery.sizeOf(context).height;
  return topLeft.dy < viewportHeight && topLeft.dy + height > 0;
}
