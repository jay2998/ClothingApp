import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Atelier type system for Almina Clothing.
///
///  * **Playfair Display** — display and title. Editorial serif headlines, with
///    italic companions for accent words inside a headline.
///  * **Manrope** — body, caption, overline, prices and buttons.
///  * **Cormorant Garamond** — the bottom-nav label, a quieter serif voice.
///
/// Scale: display > title > body > caption > overline.
class AppTextStyles {
  AppTextStyles._();

  // ---------------------------------------------------------------------------
  // Foundations
  // ---------------------------------------------------------------------------

  /// Playfair Display. Pass [italic] for accent words.
  static TextStyle _serif({
    required double size,
    FontWeight weight = FontWeight.w600,
    Color color = AppColors.textPrimary,
    double letterSpacing = 0,
    double height = 1.2,
    bool italic = false,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: size,
      fontWeight: weight,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  /// Manrope, the UI face.
  static TextStyle _sans({
    required double size,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.textPrimary,
    double letterSpacing = 0,
    double height = 1.4,
  }) {
    return GoogleFonts.manrope(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  // ---------------------------------------------------------------------------
  // Display — Playfair Display. Hero campaigns and one-off statements.
  // ---------------------------------------------------------------------------

  /// 40 / 600. The single largest expression on a screen.
  static final TextStyle displayLarge = _serif(
    size: 40,
    letterSpacing: -0.8,
    height: 1.08,
  );

  /// 32 / 600. Page-level headlines.
  static final TextStyle displayMedium = _serif(
    size: 32,
    letterSpacing: -0.5,
    height: 1.12,
  );

  /// 26 / 600. Large editorial statements inside content.
  static final TextStyle displaySmall = _serif(
    size: 26,
    letterSpacing: -0.3,
    height: 1.18,
  );

  // --- Display italics, for accent words -------------------------------------
  // Use a Text.rich span with these next to the upright styles above:
  //   Text.rich(TextSpan(children: [
  //     TextSpan(text: 'Modern '),
  //     TextSpan(text: 'Silhouettes', style: AppTextStyles.displayMediumItalic),
  //   ]))

  static final TextStyle displayLargeItalic = _serif(
    size: 40,
    letterSpacing: -0.8,
    height: 1.08,
    italic: true,
  );

  static final TextStyle displayMediumItalic = _serif(
    size: 32,
    letterSpacing: -0.5,
    height: 1.12,
    italic: true,
  );

  static final TextStyle displaySmallItalic = _serif(
    size: 26,
    letterSpacing: -0.3,
    height: 1.18,
    italic: true,
  );

  // ---------------------------------------------------------------------------
  // Title — Playfair Display for section headlines, Manrope for card titles.
  // ---------------------------------------------------------------------------

  /// 22 / 600 serif. Section headlines ("New Arrivals", "Our Story").
  static final TextStyle titleLarge = _serif(
    size: 22,
    letterSpacing: -0.2,
    height: 1.2,
  );

  /// 19 / 600 serif. Screen titles and card group headers.
  static final TextStyle titleMedium = _serif(
    size: 19,
    letterSpacing: -0.1,
    height: 1.25,
  );

  /// 16 / 600 sans. Card and list item titles.
  static final TextStyle titleSmall = _sans(
    size: 16,
    weight: FontWeight.w600,
    height: 1.3,
  );

  // --- Title italics, for accent words ---------------------------------------

  static final TextStyle titleLargeItalic = _serif(
    size: 22,
    letterSpacing: -0.2,
    height: 1.2,
    italic: true,
  );

  static final TextStyle titleMediumItalic = _serif(
    size: 19,
    letterSpacing: -0.1,
    height: 1.25,
    italic: true,
  );

  // ---------------------------------------------------------------------------
  // Body — Manrope. Reading copy.
  // ---------------------------------------------------------------------------

  /// 16 / 400. Primary reading size.
  static final TextStyle bodyLarge = _sans(
    size: 16,
    color: AppColors.textPrimary,
    height: 1.55,
  );

  /// 14 / 400. Default body copy.
  static final TextStyle bodyMedium = _sans(
    size: 14,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  /// 13 / 400. Compact copy, list rows.
  static final TextStyle bodySmall = _sans(
    size: 13,
    color: AppColors.textMuted,
    height: 1.4,
  );

  // ---------------------------------------------------------------------------
  // Caption & overline
  // ---------------------------------------------------------------------------

  /// 12 / 400. Hints, metadata, timestamps, field labels.
  static final TextStyle caption = _sans(
    size: 12,
    color: AppColors.textMuted,
    letterSpacing: 0.1,
    height: 1.35,
  );

  /// 11 / 600, wide tracking. Small uppercase eyebrows and kickers.
  static final TextStyle overline = _sans(
    size: 11,
    weight: FontWeight.w600,
    color: AppColors.textSecondary,
    letterSpacing: 1.8,
    height: 1.2,
  );

  // ---------------------------------------------------------------------------
  // Actions & commerce — Manrope
  // ---------------------------------------------------------------------------

  /// 14 / 600. All button labels.
  static final TextStyle button = _sans(
    size: 14,
    weight: FontWeight.w600,
    color: AppColors.textLight,
    letterSpacing: 0.2,
    height: 1.2,
  );

  /// 12 / 600. Compact buttons and chips.
  static final TextStyle buttonSmall = _sans(
    size: 12,
    weight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: 0.4,
    height: 1.2,
  );

  /// 11 / 600. Badges, tags, status pills.
  static final TextStyle badge = _sans(
    size: 11,
    weight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: 0.6,
    height: 1.2,
  );

  /// 16 / 700. Product price.
  static final TextStyle price = _sans(
    size: 16,
    weight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.1,
    height: 1.2,
  );

  /// 20 / 700. Order totals and cart headline figures.
  static final TextStyle priceLarge = _sans(
    size: 20,
    weight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.2,
    height: 1.2,
  );

  /// 13 / 400 struck through. Compare-at price.
  static final TextStyle priceOriginal = _sans(
    size: 13,
    color: AppColors.textMuted,
    height: 1.2,
  ).copyWith(decoration: TextDecoration.lineThrough);

  // ---------------------------------------------------------------------------
  // Navigation
  // ---------------------------------------------------------------------------

  /// 16 / 600 Cormorant Garamond, 0.4 tracking. The bottom-nav active label.
  static final TextStyle navLabel = GoogleFonts.cormorantGaramond(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.4,
    color: AppColors.navCream,
  );

  /// 10 / 700. The bottom-nav count badge.
  static const TextStyle navBadge = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    height: 1,
    color: Colors.white,
  );

  // ---------------------------------------------------------------------------
  // Legacy aliases
  //
  // Kept so existing screens keep working:
  //   headingLarge  -> titleLarge
  //   headingMedium -> titleMedium
  //   headingSmall  -> titleSmall
  // ---------------------------------------------------------------------------

  static final TextStyle headingLarge = titleLarge;
  static final TextStyle headingMedium = titleMedium;
  static final TextStyle headingSmall = titleSmall;
}
