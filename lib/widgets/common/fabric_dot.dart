import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

/// A small circular colour swatch. The selected swatch carries an ink ring and
/// a tick; unselected swatches get a quiet hairline.
class FabricDot extends StatelessWidget {
  /// Resolves a colour name from a product model to a swatch.
  ///
  /// Presentation only — the name itself always comes from the model. Anything
  /// unrecognised falls back to a neutral from the palette.
  static Color swatchFor(String name) {
    return AppColors.fabricSwatches[name.trim().toLowerCase()] ??
        AppColors.lineStrong;
  }

  /// The swatch colour.
  final Color color;

  final bool isSelected;
  final VoidCallback? onTap;

  /// The colour's name, shown beneath the dot. Omit to hide the caption.
  final String? label;

  final double size;
  final double ringWidth;

  /// Whether the selected swatch centres a tick. On the tiny card swatches the
  /// tick would crowd the dot, so callers there turn it off and let the ink
  /// ring alone mark the selection.
  final bool showCheck;

  /// How many lines the caption may take. One keeps the compact swatch rows on
  /// cards; two gives longer colour names such as "Deep Teal" room to break
  /// instead of being cut to an ellipsis at a large text size.
  final int labelMaxLines;

  /// Width of the caption, which is what decides where it breaks.
  final double labelWidth;

  const FabricDot({
    super.key,
    required this.color,
    required this.isSelected,
    this.onTap,
    this.label,
    this.size = 32,
    this.ringWidth = 2,
    this.showCheck = true,
    this.labelMaxLines = 1,
    this.labelWidth = 0,
  });

  @override
  Widget build(BuildContext context) {
    final dot = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? AppColors.link : AppColors.line,
          width: isSelected ? ringWidth : 1,
        ),
      ),
      alignment: Alignment.center,
      child: isSelected && showCheck
          ? Icon(Icons.check_rounded, size: 15, color: AppColors.textLight)
          : null,
    );

    return Semantics(
      button: onTap != null,
      selected: isSelected,
      label: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: dot,
              ),
            ),
          ),
          if (label != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            SizedBox(
              width: labelWidth > 0 ? labelWidth : size + AppSpacing.md,
              child: Text(
                label!,
                textAlign: TextAlign.center,
                maxLines: labelMaxLines,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  fontSize: 10,
                  height: 1.25,
                  color: isSelected ? AppColors.textPrimary : AppColors.textMuted,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
