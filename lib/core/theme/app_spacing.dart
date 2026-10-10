/// Spacing scale.
///
/// Every gap, pad and inset in the app should come from this scale.
/// 4 / 8 / 12 / 16 / 24 / 32 — an 8pt base with a 4pt half-step.
class AppSpacing {
  AppSpacing._();

  // Named scale (t-shirt sizing)
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;

  // Numeric aliases, for when the pixel value is the clearer name
  static const double space4 = 4.0;
  static const double space8 = 8.0;
  static const double space12 = 12.0;
  static const double space16 = 16.0;
  static const double space24 = 24.0;
  static const double space32 = 32.0;

  // Common roles
  /// Horizontal page gutter.
  static const double pageGutter = 16.0;

  /// Vertical rhythm between major blocks.
  static const double sectionGap = 24.0;

  /// Standard content padding inside a card or sheet.
  static const double cardPadding = 16.0;

  /// Minimum touch target.
  static const double touchTarget = 44.0;
}
