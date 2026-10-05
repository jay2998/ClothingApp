import 'package:flutter/material.dart';

/// Atelier colour system for Almina Clothing.
///
/// A warm, paper-like palette: [linen] is the page, [paper] the card, [ink]
/// the mark, and [terracotta] the single accent. Every legacy name is kept and
/// mapped onto this palette, so the app restyles without touching call sites.
class AppColors {
  AppColors._();

  // ---------------------------------------------------------------------------
  // Canvas & surfaces
  // ---------------------------------------------------------------------------

  /// Page background.
  static const Color linen = Color(0xFFF3EEE4);

  /// Card, sheet and dialog surface.
  static const Color paper = Color(0xFFFBF8F2);

  /// Quiet fill — image placeholders, tracks, inert chips.
  static const Color paperDeep = Color(0xFFF1EADC);

  /// Deeper fill for pressed or sunken blocks.
  static const Color paperSunken = Color(0xFFE7DFD0);

  // ---------------------------------------------------------------------------
  // Brand
  // ---------------------------------------------------------------------------

  /// The mark. Also the default text and the button fill.
  static const Color ink = Color(0xFF16221C);

  /// Lifted ink for secondary emphasis.
  static const Color inkSoft = Color(0xFF24352C);

  /// The accent: primary CTA highlights, active state, sale marks.
  ///
  /// Darkened from the original A94A2E so it also clears 4.5:1 on the tile
  /// colours (4.91:1 on tileSand, the lightest-contrast case we place it on).
  static const Color terracotta = Color(0xFF9C4327);

  /// A light terracotta, legible on [ink]. Used for action text on dark fills.
  static const Color terracottaOnInk = Color(0xFFE09678);

  /// Warm gold accent for rules, stars and decorative marks. Not for text.
  static const Color saffron = Color(0xFFD9A441);

  // ---------------------------------------------------------------------------
  // Hairlines
  // ---------------------------------------------------------------------------

  static const Color line = Color(0xFFDDD3C2);
  static const Color lineSoft = Color(0xFFE8E0D0);
  static const Color lineStrong = Color(0xFFCFC3AE);

  // ---------------------------------------------------------------------------
  // Tiles — soft colour fields for chips, category blocks and empty states
  // ---------------------------------------------------------------------------

  static const Color tileRose = Color(0xFFEFD9D0);
  static const Color tileSage = Color(0xFFDCE3D5);
  static const Color tileSand = Color(0xFFE9DFCF);

  // ---------------------------------------------------------------------------
  // Legacy aliases — kept so existing call sites keep working
  // ---------------------------------------------------------------------------

  /// Near-black brand colour. Maps to [ink].
  static const Color primary = ink;

  static const Color secondary = inkSoft;

  /// App canvas. Maps to [linen].
  static const Color background = linen;

  /// Card / sheet surface. Maps to [paper].
  static const Color surface = paper;

  static const Color surfaceAlt = tileSand;
  static const Color surfaceMuted = paperDeep;
  static const Color surfaceSunken = paperSunken;
  static const Color surfaceInverse = ink;

  static const Color accentGold = saffron;
  static const Color accentGoldLight = tileSand;
  static const Color accentGoldDark = terracotta;
  static const Color accentGoldBorder = line;

  static const Color textPrimary = ink;
  static const Color textSecondary = Color(0xFF525C55);
  static const Color textMuted = Color(0xFF5A625B);
  static const Color textLight = paper;
  static const Color textOnGold = paper;
  static const Color textDisabled = Color(0xFFC4BCAC);

  static const Color border = line;
  static const Color borderLight = lineSoft;
  static const Color borderStrong = lineStrong;
  static const Color divider = line;

  // ---------------------------------------------------------------------------
  // Status — tuned to sit quietly inside the warm palette
  // ---------------------------------------------------------------------------

  static const Color success = Color(0xFF2E6B4E);
  static const Color successBg = Color(0xFFE4EFE6);

  static const Color error = Color(0xFFA6382A);
  static const Color errorBg = Color(0xFFF8E7E2);

  /// Darkened so it clears 4.5:1 on the tile colours too.
  static const Color warning = Color(0xFF80560F);
  static const Color warningBg = Color(0xFFF5EDDA);

  static const Color warningDark = Color(0xFF9A4A22);

  static const Color info = Color(0xFF37576B);
  static const Color infoBg = Color(0xFFE5EDF0);

  // ---------------------------------------------------------------------------
  // Third-party brand-exact colours
  //
  // Not part of the atelier palette. These exist so payment and OAuth marks
  // keep their official colours without hardcoded literals in the UI.
  // ---------------------------------------------------------------------------

  static const Color googleBlue = Color(0xFF4285F4);
  static const Color jazzCashRed = Color(0xFFC8102E);
  static const Color jazzCashYellow = Color(0xFFFFD166);

  // ---------------------------------------------------------------------------
  // Brand mark
  // ---------------------------------------------------------------------------

  static const Color logoInk = ink;
  static const Color logoRule = Color(0xFFC9B896);
  static const Color logoMuted = Color(0xFF7A7F79);

  // ---------------------------------------------------------------------------
  // Effects
  // ---------------------------------------------------------------------------

  static const Color scrim = Color(0x99000000);
  static const Color shadow = Color(0x14000000);
  static const Color skeleton = Color(0xFFEDE7DA);
  static const Color skeletonHighlight = Color(0xFFF7F2E8);
}
