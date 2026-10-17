import 'package:flutter/material.dart';

/// Atelier colour system for Almina Clothing.
///
/// A warm, paper-like palette: [linen] is the page, [paper] the card, [ink]
/// the mark, and [terracotta] the single accent. A parallel night palette
/// ([night] canvas, [nightText] cream, [forestLight] accent) drives the dark
/// theme.
///
/// **Brightness-aware tokens.** Every token that is *only* meaningful as "the
/// page", "a card", "text on it" or "a hairline" is a [isDark] getter: it
/// returns the warm value in the light theme and the night value in the dark
/// theme. The flip happens here, at the token, so the ~500 call sites that
/// spell `AppColors.paper` / `AppColors.textPrimary` restyle together without
/// threading a `BuildContext` through them.
///
/// Tokens that carry *meaning* rather than *theme* stay `const`: brand fills
/// ([ink], [primary], [terracotta]), on-ink foregrounds ([textLight]), the
/// third-party brand colours and the product [fabricSwatches] (a swatch must
/// always show the garment's real colour).
///
/// The active flag is written by `AppThemeScope` before either theme's
/// subtree builds.
///
/// Every legacy name is kept and mapped onto this palette, so the app restyles
/// without touching call sites.
class AppColors {
  AppColors._();

  /// Whether the dark theme is the one on screen.
  ///
  /// Written by `AppThemeScope` (the `MaterialApp.builder` wrapper) on every
  /// theme resolution, so tokens read correctly during the very build that
  /// follows a light↔dark switch. Defaults to `false` (light), which keeps
  /// widget tests that never mount the app on the warm palette.
  static bool isDark = false;

  // ---------------------------------------------------------------------------
  // Canvas & surfaces — warm by day, charcoal by night
  // ---------------------------------------------------------------------------

  /// Dark-mode page background.
  static const Color night = Color(0xFF1A1A18);

  /// Page background.
  static const Color _linen = Color(0xFFF3EEE4);
  static Color get linen => isDark ? night : _linen;

  /// Dark-mode card, sheet and dialog surface.
  static const Color nightSurface = Color(0xFF23231F);

  /// Card, sheet and dialog surface.
  static const Color _paper = Color(0xFFFBF8F2);
  static Color get paper => isDark ? nightSurface : _paper;

  /// Dark-mode quiet fill — image placeholders, tracks, inert chips.
  static const Color nightSurfaceAlt = Color(0xFF2C2C26);

  /// Quiet fill — image placeholders, tracks, inert chips.
  static const Color _paperDeep = Color(0xFFF1EADC);
  static Color get paperDeep => isDark ? nightSurfaceAlt : _paperDeep;

  /// Dark-mode deeper fill for pressed or sunken blocks.
  static const Color nightSunken = Color(0xFF151513);

  /// Deeper fill for pressed or sunken blocks.
  static const Color _paperSunken = Color(0xFFE7DFD0);
  static Color get paperSunken => isDark ? nightSunken : _paperSunken;

  // ---------------------------------------------------------------------------
  // Brand
  // ---------------------------------------------------------------------------

  /// The mark. Also the default button fill. Always the same value — an ink
  /// button reads as the brand by day and stays a deliberate dark slab by
  /// night (its label is [textLight], which never flips).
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

  /// Accent *text* and icons (links, active icons, the sort/filter glyphs).
  ///
  /// [primary] is the ink **fill** and never changes; this is its readable
  /// counterpart — ink on paper, forest light on charcoal.
  static Color get link => isDark ? forestLight : ink;

  /// Filled-slab backgrounds: primary buttons, selected chips, drawer CTAs.
  ///
  /// The same near-black ink by day; the dark theme's forest by night so a
  /// button still separates from the charcoal canvas (cream labels clear
  /// 5.6:1 on it). Barriers, snackbars and scrims keep [primary].
  static Color get cta => isDark ? forest : ink;

  // ---------------------------------------------------------------------------
  // Dark theme — charcoal canvas, cream text, forest accents
  //
  // The forest accent is the brand ink lightened so it clears contrast on the
  // charcoal canvas, rather than the warm terracotta used in the light theme.
  // ---------------------------------------------------------------------------

  /// Dark-mode hairline.
  static const Color nightLine = Color(0xFF3A3A33);

  /// Dark-mode soft hairline.
  static const Color nightLineSoft = Color(0xFF2F2F29);

  /// Dark-mode strong hairline.
  static const Color nightLineStrong = Color(0xFF4A4A41);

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

  static const Color _line = Color(0xFFDDD3C2);
  static Color get line => isDark ? nightLine : _line;

  static const Color _lineSoft = Color(0xFFE8E0D0);
  static Color get lineSoft => isDark ? nightLineSoft : _lineSoft;

  static const Color _lineStrong = Color(0xFFCFC3AE);
  static Color get lineStrong => isDark ? nightLineStrong : _lineStrong;

  // ---------------------------------------------------------------------------
  // Tiles — soft colour fields for chips, category blocks and empty states
  //
  // Muted to charcoal-tinted fields at night so a tile still reads as a
  // colour field without glaring. Their label text runs through [textPrimary],
  // which flips with them.
  // ---------------------------------------------------------------------------

  static const Color _tileRose = Color(0xFFEFD9D0);
  static Color get tileRose => isDark ? const Color(0xFF43312C) : _tileRose;

  static const Color _tileSage = Color(0xFFDCE3D5);
  static Color get tileSage => isDark ? const Color(0xFF2F3A31) : _tileSage;

  static const Color _tileSand = Color(0xFFE9DFCF);
  static Color get tileSand => isDark ? const Color(0xFF3B3629) : _tileSand;

  // ---------------------------------------------------------------------------
  // Legacy aliases — kept so existing call sites keep working
  // ---------------------------------------------------------------------------

  /// Near-black brand colour. Maps to [ink]. A fill, so it never flips.
  static const Color primary = ink;

  static const Color secondary = inkSoft;

  /// App canvas. Maps to [linen].
  static Color get background => linen;

  /// Card / sheet surface. Maps to [paper].
  static Color get surface => paper;

  static Color get surfaceAlt => tileSand;
  static Color get surfaceMuted => paperDeep;
  static Color get surfaceSunken => paperSunken;

  /// Inverted fill (ink slab) and, at night, its cream counterpart for
  /// surfaces that must jump off the charcoal canvas.
  static Color get surfaceInverse => isDark ? nightText : ink;

  static Color get accentGold => saffron;
  static Color get accentGoldLight => tileSand;
  static const Color accentGoldDark = terracotta;
  static Color get accentGoldBorder => line;

  static Color get textPrimary => isDark ? nightText : ink;
  static Color get textSecondary =>
      isDark ? nightTextSecondary : const Color(0xFF525C55);
  static Color get textMuted =>
      isDark ? nightTextMuted : const Color(0xFF5A625B);

  /// Foreground on ink/forest fills. **Never flips** — a filled button, the
  /// selected size chip and the dark zoom viewer always want cream text.
  /// (This is [paper]'s value spelled out so [paper] can become a getter.)
  static const Color textLight = Color(0xFFFBF8F2);
  static const Color textOnGold = Color(0xFFFBF8F2);
  static Color get textDisabled =>
      isDark ? nightTextDisabled : const Color(0xFFC4BCAC);

  static Color get border => line;
  static Color get borderLight => lineSoft;
  static Color get borderStrong => lineStrong;
  static Color get divider => line;

  // ---------------------------------------------------------------------------
  // Status — tuned to sit quietly inside the warm palette by day, and lifted
  // onto dark containers by night so an error never disappears into the canvas
  // ---------------------------------------------------------------------------

  static Color get success =>
      isDark ? forestLight : const Color(0xFF2E6B4E);
  static Color get successBg =>
      isDark ? forestContainer : const Color(0xFFE4EFE6);

  static Color get error =>
      isDark ? const Color(0xFFE9A092) : const Color(0xFFA6382A);
  static Color get errorBg =>
      isDark ? const Color(0xFF35231F) : const Color(0xFFF8E7E2);

  /// Darkened so it clears 4.5:1 on the tile colours too.
  static Color get warning =>
      isDark ? const Color(0xFFE3BE79) : const Color(0xFF80560F);
  static Color get warningBg =>
      isDark ? const Color(0xFF332E1F) : const Color(0xFFF5EDDA);

  static Color get warningDark =>
      isDark ? const Color(0xFFF0C88A) : const Color(0xFF9A4A22);

  static Color get info =>
      isDark ? const Color(0xFFA9C9DC) : const Color(0xFF37576B);
  static Color get infoBg =>
      isDark ? const Color(0xFF1F2A31) : const Color(0xFFE5EDF0);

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

  /// The wordmark's ink — cream by night so [AppLogo] stays legible on the
  /// charcoal canvas.
  static Color get logoInk => isDark ? nightText : ink;
  static const Color logoRule = Color(0xFFC9B896);
  static Color get logoMuted =>
      isDark ? nightTextMuted : const Color(0xFF7A7F79);

  // ---------------------------------------------------------------------------
  // Effects
  // ---------------------------------------------------------------------------

  static const Color scrim = Color(0x99000000);
  static const Color shadow = Color(0x14000000);
  static Color get skeleton =>
      isDark ? nightSurfaceAlt : const Color(0xFFEDE7DA);
  static Color get skeletonHighlight =>
      isDark ? const Color(0xFF34342D) : const Color(0xFFF7F2E8);

  // ---------------------------------------------------------------------------
  // Bottom navigation
  //
  // The floating bar is its own little world of translucent cream and a dark
  // ink pill, so its colours live here rather than being repeated as literals.
  // ---------------------------------------------------------------------------

  /// Translucent cream fill of the floating bar (80%) by day; a charcoal
  /// glass by night so the bar melts into the canvas.
  static Color get navGlass =>
      isDark ? const Color(0xCC232320) : const Color(0xCCF7F1E6);

  /// Active icon and label on the dark pill.
  static const Color navCream = Color(0xFFF7F1E6);

  /// Idle icon on the bar — warm grey by day, cream-muted by night.
  static Color get navInactive =>
      isDark ? nightTextMuted : const Color(0xFF6F675E);

  /// The active pill — dark ink by day, lifted charcoal by night so it still
  /// separates from the glass.
  static Color get navPill =>
      isDark ? const Color(0xFF3A3A33) : const Color(0xFF14201A);

  /// Terracotta count badge on the bag tab.
  static const Color navBadge = Color(0xFFC4623F);

  // ---------------------------------------------------------------------------
  // Product swatches
  //
  // Colour names come from the product data; these are their presentation
  // values. Anything unrecognised falls back to [lineStrong].
  // Never flips: a swatch must show the garment's real colour in either theme.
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
