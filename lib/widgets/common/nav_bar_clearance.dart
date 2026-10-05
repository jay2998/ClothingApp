import 'package:flutter/material.dart';

/// Vertical space taken by the floating bottom navigation bar.
///
/// The bar floats over the body rather than sitting in a reserved band, so
/// scrolling content needs [of] as bottom padding for its last item to clear
/// the pill.
class NavBarClearance {
  const NavBarClearance._();

  /// Height of the pill itself.
  static const double barHeight = 64;

  /// Gap between the pill and the screen edge.
  static const double barMargin = 16;

  /// Breathing room between content and the pill.
  static const double gap = 8;

  /// Bottom padding a scroll view needs to clear the floating bar.
  ///
  /// The pill is fixed-height chrome, so this does not move with the system
  /// text size — see `MainNavigationScreen`, which clamps its own scale.
  static double of(BuildContext context) {
    return barHeight + barMargin + gap + MediaQuery.paddingOf(context).bottom;
  }

  /// Bottom inset anything floating over the body needs to clear the bar —
  /// snackbars, sheets, overlays. Same geometry as [of], minus the breathing
  /// room that scroll content wants.
  static double inset(BuildContext context) {
    return barHeight + barMargin + MediaQuery.paddingOf(context).bottom;
  }
}
