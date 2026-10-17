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
class AppChip extends StatefulWidget {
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
  State<AppChip> createState() => _AppChipState();
}

class _AppChipState extends State<AppChip> {
  bool _pressed = false;

  void _onTapDown(_) => setState(() => _pressed = true);
  void _onTapUp(_) => setState(() => _pressed = false);
  void _onTapCancel() => setState(() => _pressed = false);

  @override
  Widget build(BuildContext context) {
    final fill = widget.isSelected
        ? (widget.selectedColor ?? AppColors.cta)
        : (widget.unselectedColor ?? AppColors.surface);
    final fg = widget.isSelected
        ? (widget.selectedTextColor ?? AppColors.textLight)
        : (widget.unselectedTextColor ?? AppColors.textPrimary);
    final border = widget.isSelected
        ? (widget.selectedBorderColor ?? widget.selectedColor ?? AppColors.cta)
        : (widget.unselectedBorderColor ?? AppColors.border);

    final labelColor = widget.isDisabled ? AppColors.textDisabled : fg;
    final scale = 1 - (0.06 * (_pressed ? 1 : 0));

    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTapDown: widget.isDisabled || widget.onTap == null ? null : _onTapDown,
        onTapUp: widget.isDisabled || widget.onTap == null ? null : _onTapUp,
        onTapCancel: widget.isDisabled || widget.onTap == null ? null : _onTapCancel,
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 80),
          curve: Curves.easeOut,
          child: InkWell(
            onTap: widget.isDisabled ? null : widget.onTap,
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
                  color: widget.isDisabled ? AppColors.borderLight : border,
                ),
                boxShadow: widget.isSelected
                    ? [
                        BoxShadow(
                          color: fill.withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.leadingIcon != null) ...[
                    IconTheme(
                      data: IconThemeData(color: labelColor, size: 14),
                      child: widget.leadingIcon!,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                  ],
                  Text(
                    widget.label,
                    style: AppTypography.buttonSmall.copyWith(
                      color: labelColor,
                      decoration: widget.isDisabled
                          ? TextDecoration.lineThrough
                          : null,
                      decorationColor: AppColors.textDisabled,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
