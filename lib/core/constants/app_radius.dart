import 'package:flutter/material.dart';

/// Corner radius scale.
///
/// The signature shapes of the atelier system: a generous [card] radius, a
/// fully rounded [pill] for actions, and an [arch] — fully rounded at the top
/// only — for imagery and editorial blocks.
class AppRadius {
  const AppRadius._();

  /// Cards, sheets, images.
  static const double card = 24;

  /// Product card imagery.
  static const double xxl = 20;

  /// Chips, buttons, avatars, icon targets.
  static const double pill = 999;

  // Named scale
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;

  // Numeric aliases
  static const double r8 = 8.0;
  static const double r12 = 12.0;
  static const double r16 = 16.0;

  // Ready-made radii for ThemeData and widgets
  static const BorderRadius small = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius medium = BorderRadius.all(Radius.circular(md));
  static const BorderRadius large = BorderRadius.all(Radius.circular(lg));

  /// 24px, the default card corner.
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(card));

  /// 20px, product card imagery.
  static const BorderRadius xxlRadius = BorderRadius.all(Radius.circular(xxl));

  /// Fully rounded.
  static const BorderRadius pillRadius = BorderRadius.all(Radius.circular(pill));

  /// Fully rounded across the top only — a doorway arch.
  static const BorderRadius arch = BorderRadius.vertical(
    top: Radius.circular(pill),
  );

  /// Backwards-compatible alias of [pillRadius].
  static const BorderRadius rounded = pillRadius;
}
