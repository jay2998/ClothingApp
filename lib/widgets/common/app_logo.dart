import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// The Almina Clothing logotype: ALMINA over a hairline rule, with CLOTHING
/// beneath.
///
/// Drawn from the brand's own proportions (a 280x72 lockup) rather than a
/// bitmap, so it stays crisp at every size and can be recoloured — the splash
/// screen renders it in white on ink.
class AppLogo extends StatelessWidget {
  /// Design-space width the lockup is proportioned against.
  static const double designWidth = 280;

  /// Design-space height of the full lockup, including the CLOTHING line.
  static const double designHeight = 72;

  static const String wordmark = 'ALMINA';
  static const String tagline = 'CLOTHING';

  final double width;

  /// Wordmark colour. Defaults to the brand ink.
  final Color? wordmarkColor;

  /// Hairline rule colour.
  final Color ruleColor;

  /// CLOTHING line colour.
  final Color? taglineColor;

  /// Show the CLOTHING line. Off for tight spaces such as the app bar.
  final bool showTagline;

  /// Where the wordmark and rule sit horizontally.
  final AlignmentGeometry alignment;

  /// A11y/semantics label. Pass null to hide the logo from screen readers.
  final String? semanticLabel;

  const AppLogo({
    super.key,
    this.width = 200,
    this.wordmarkColor,
    this.ruleColor = AppColors.logoRule,
    this.taglineColor,
    this.showTagline = true,
    this.alignment = Alignment.centerLeft,
    this.semanticLabel = 'Almina Clothing',
  });

  @override
  Widget build(BuildContext context) {
    final s = width / designWidth;
    // The rule spans x=8..272 of the 280 design width.
    final ruleWidth = width * (264 / 280);

    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      child: SizedBox(
        width: width,
        // The lockup is laid out at its natural width and scaled down to fit.
        // The wordmark inherits the app's text style, which is wider than the
        // font the mark was designed in, so without this it would wrap or clip.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: _fittedAlignment,
          child: MediaQuery.withNoTextScaling(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: _crossAxis,
              children: [
                Text(
                  wordmark,
                  textAlign: _textAlign,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: 43 * s,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 10 * s,
                    height: 1,
                    color: wordmarkColor ?? AppColors.logoInk,
                  ),
                ),
                SizedBox(height: 2 * s),
                Container(width: ruleWidth, height: 1, color: ruleColor),
                if (showTagline) ...[
                  SizedBox(height: 3 * s),
                  Text(
                    tagline,
                    textAlign: _textAlign,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 7 * s,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 3 * s,
                      height: 1,
                      color: taglineColor ?? AppColors.logoMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Alignment get _fittedAlignment {
    if (alignment == Alignment.centerRight) return Alignment.centerRight;
    if (alignment == Alignment.center) return Alignment.center;
    return Alignment.centerLeft;
  }

  CrossAxisAlignment get _crossAxis {
    if (alignment == Alignment.centerRight) return CrossAxisAlignment.end;
    if (alignment == Alignment.center) return CrossAxisAlignment.center;
    return CrossAxisAlignment.start;
  }

  TextAlign get _textAlign {
    if (alignment == Alignment.centerRight) return TextAlign.right;
    if (alignment == Alignment.center) return TextAlign.center;
    return TextAlign.left;
  }
}
