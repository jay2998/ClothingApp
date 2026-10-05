import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';

/// A small circular colour swatch. The selected swatch carries an ink ring and
/// a tick; unselected swatches get a quiet hairline.
class FabricDot extends StatelessWidget {
  /// Resolves a colour name from a product model to a swatch.
  ///
  /// Presentation only — the name itself always comes from the model. Anything
  /// unrecognised falls back to a neutral from the palette.
  static Color swatchFor(String name) {
    const swatches = <String, Color>{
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
    return swatches[name.trim().toLowerCase()] ?? AppColors.lineStrong;
  }

  /// The swatch colour.
  final Color color;

  final bool isSelected;
  final VoidCallback? onTap;

  /// The colour's name, shown beneath the dot. Omit to hide the caption.
  final String? label;

  final double size;
  final double ringWidth;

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
          color: isSelected ? AppColors.ink : AppColors.line,
          width: isSelected ? ringWidth : 1,
        ),
      ),
      alignment: Alignment.center,
      child: isSelected
          ? const Icon(Icons.check_rounded, size: 15, color: AppColors.paper)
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
                style: AppTypography.caption.copyWith(
                  fontSize: 10,
                  height: 1.25,
                  color: isSelected ? AppColors.ink : AppColors.textMuted,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
