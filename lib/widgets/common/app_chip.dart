import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';

/// Selectable pill used for filters and tags.
///
/// Selected state fills with [selectedColor] and labels with
/// [selectedTextColor]; unselected is a quiet outline. All four colours are
/// overridable so a secondary selection style (e.g. gold) stays readable.
///
/// [onTap] always fires, so callers guard against redundant selection the same
/// way they would with a ChoiceChip's `onSelected`.
class AppChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final Widget? leadingIcon;

  /// Renders the label struck through and ignores taps.
  final bool isDisabled;

  final Color? selectedColor;
  final Color? selectedTextColor;
  final Color? selectedBorderColor;
  final Color? unselectedColor;
  final Color? unselectedTextColor;
  final Color? unselectedBorderColor;

  const AppChip({
    super.key,
    required this.label,
    required this.isSelected,
    this.onTap,
    this.leadingIcon,
    this.isDisabled = false,
    this.selectedColor,
    this.selectedTextColor,
    this.selectedBorderColor,
    this.unselectedColor,
    this.unselectedTextColor,
    this.unselectedBorderColor,
  });

  @override
  Widget build(BuildContext context) {
    final fill = isSelected
        ? (selectedColor ?? AppColors.primary)
        : (unselectedColor ?? AppColors.surface);
    final fg = isSelected
        ? (selectedTextColor ?? AppColors.textLight)
        : (unselectedTextColor ?? AppColors.textPrimary);
    final border = isSelected
        ? (selectedBorderColor ?? selectedColor ?? AppColors.primary)
        : (unselectedBorderColor ?? AppColors.border);

    final labelColor = isDisabled ? AppColors.textDisabled : fg;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isDisabled ? null : onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isDisabled ? AppColors.borderLight : border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leadingIcon != null) ...[
                IconTheme(
                  data: IconThemeData(color: labelColor, size: 14),
                  child: leadingIcon!,
                ),
                const SizedBox(width: AppSpacing.xxs),
              ],
              Text(
                label,
                style: AppTypography.buttonSmall.copyWith(
                  color: labelColor,
                  decoration: isDisabled ? TextDecoration.lineThrough : null,
                  decorationColor: AppColors.textDisabled,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
