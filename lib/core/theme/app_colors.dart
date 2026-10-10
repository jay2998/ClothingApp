import 'package:flutter/material.dart';

/// Atelier colour system for Almina Clothing.
///
/// A warm, paper-like palette: [linen] is the page, [paper] the card, [ink]
/// the mark, and [terracotta] the single accent. A parallel night palette
/// ([night] canvas, [nightText] cream, [forestLight] accent) drives the dark
/// theme.
///
/// Every legacy name is kept and mapped onto this palette, so the app restyles
/// without touching call sites.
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
  // Dark theme — charcoal canvas, cream text, forest accents
  //
  // The forest accent is the brand ink lightened so it clears contrast on the
  // charcoal canvas, rather than the warm terracotta used in the light theme.
  // ---------------------------------------------------------------------------

  /// Dark-mode page background.
  static const Color night = Color(0xFF1A1A18);

  /// Dark-mode card, sheet and dialog surface.
  static const Color nightSurface = Color(0xFF23231F);

  /// Dark-mode quiet fill — placeholders, tracks, inert chips.
  static const Color nightSurfaceAlt = Color(0xFF2C2C26);

  /// Dark-mode deeper fill for pressed or sunken blocks.
  static const Color nightSunken = Color(0xFF151513);

  /// Dark-mode hairline.
  static const Color nightLine = Color(0xFF3A3A33);

  /// Dark-mode soft hairline.
  static const Color nightLineSoft = Color(0xFF2F2F29);

  /// Dark-mode primary text — cream on charcoal.
  static const Color nightText = Color(0xFFF2ECDF);

  /// Dark-mode secondary text.
  static const Color nightTextSecondary = Color(0xFFCFC7B6);

  /// Dark-mode muted text.
  static const Color nightTextMuted = Color(0xFFA79F8E);

  /// Dark-mode disabled text.
  static const Color nightTextDisabled = Color(0xFF6B6558);

  /// Forest-green accent base — the brand mark in the dark theme.
  static const Color forest = Color(0xFF2E6B4E);

  /// Forest accent lightened for contrast on the charcoal canvas.
  static const Color forestLight = Color(0xFF7FC49B);

  /// Forest accent for action text and icons on dark fills.
  static const Color forestOnNight = Color(0xFF8FD4A8);

  /// Quiet forest container for chips and selected fills on charcoal.
  static const Color forestContainer = Color(0xFF1E3328);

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

  // ---------------------------------------------------------------------------
  // Bottom navigation
  //
  // The floating bar is its own little world of translucent cream and a dark
  // ink pill, so its colours live here rather than being repeated as literals.
  // ---------------------------------------------------------------------------

  /// Translucent cream fill of the floating bar (80%).
  static const Color navGlass = Color(0xCCF7F1E6);

  /// Active icon and label on the dark pill.
  static const Color navCream = Color(0xFFF7F1E6);

  /// Idle icon on the translucent cream bar.
  static const Color navInactive = Color(0xFF6F675E);

  /// The dark active pill.
  static const Color navPill = Color(0xFF14201A);

  /// Terracotta count badge on the bag tab.
  static const Color navBadge = Color(0xFFC4623F);

  // ---------------------------------------------------------------------------
  // Product swatches
  //
  // Colour names come from the product data; these are their presentation
  // values. Anything unrecognised falls back to [lineStrong].
  // ---------------------------------------------------------------------------

  static const Map<String, Color> fabricSwatches = <String, Color>{
    'black': Color(0xFF16221C),
    'jet black': Color(0xFF16221C),
    'white': Color(0xFFFBF8F2),
    'ivory': Color(0xFFF7F3EA),
    'cream': Color(0xFFEFE6D2),
    'beige': Color(0xFFE3D5BE),
    'navy': Color(0xFF1B2A44),
    'blue': Color(0xFF3A5F8A),
    'grey': Color(0xFF8A8A8A),
    'gray': Color(0xFF8A8A8A),
    'charcoal': Color(0xFF3A3A3A),
    'brown': Color(0xFF6B4A2F),
    'tan': Color(0xFFC8A97E),
    'camel': Color(0xFFB98D5E),
    'khaki': Color(0xFFBDB08A),
    'olive': Color(0xFF6B6B3D),
    'green': Color(0xFF2F5D3A),
    'red': Color(0xFF9E2B25),
    'burgundy': Color(0xFF5C1A24),
    'pink': Color(0xFFE8C4C4),
    'rose': Color(0xFFEFD9D0),
  };
}
