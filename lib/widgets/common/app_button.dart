import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';

/// Full-width primary action. Ink fill, white label, 52px tall.
///
/// Shows a spinner and blocks input while [isLoading] is true.
class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isExpanded;
  final Widget? icon;
  final double height;
  final Color? backgroundColor;
  final Color? textColor;
  final double borderRadius;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isExpanded = true,
    this.icon,
    this.height = 52,
    this.backgroundColor,
    this.textColor,
    this.borderRadius = AppRadius.md,
  });

  @override
  Widget build(BuildContext context) {
    final fg = textColor ?? AppColors.textLight;

    return SizedBox(
      width: isExpanded ? double.infinity : null,
      // Minimum height only — the button grows with the text instead of
      // overflowing when the system font size is increased.
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor ?? AppColors.primary,
            foregroundColor: fg,
            disabledBackgroundColor: AppColors.surfaceSunken,
            disabledForegroundColor: AppColors.textDisabled,
            elevation: 0,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            textStyle: AppTypography.button.copyWith(color: fg),
          ),
          child: isLoading
              ? _Loader(color: fg)
              : _Content(text: text, icon: icon, color: fg),
        ),
      ),
    );
  }
}

/// Full-width outlined action. Soft border, ink label, 52px tall.
class SecondaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isExpanded;
  final Widget? icon;
  final double height;
  final Color? textColor;
  final Color? borderColor;
  final double borderRadius;

  const SecondaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isExpanded = true,
    this.icon,
    this.height = 52,
    this.textColor,
    this.borderColor,
    this.borderRadius = AppRadius.md,
  });

  @override
  Widget build(BuildContext context) {
    final fg = textColor ?? AppColors.primary;

    return SizedBox(
      width: isExpanded ? double.infinity : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: fg,
            disabledForegroundColor: AppColors.textDisabled,
            side: BorderSide(
              color: borderColor ?? AppColors.borderStrong,
              width: 1,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            textStyle: AppTypography.button.copyWith(color: fg),
          ),
          child: isLoading
              ? _Loader(color: fg)
              : _Content(text: text, icon: icon, color: fg),
        ),
      ),
    );
  }
}

/// Branded inline loader shown while a button action is in flight.
class _Loader extends StatelessWidget {
  final Color color;

  const _Loader({required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      width: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  final String text;
  final Widget? icon;
  final Color color;

  const _Content({required this.text, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          IconTheme(
            data: IconThemeData(color: color, size: 18),
            child: icon!,
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
        Flexible(
          child: Text(
            text,
            style: AppTypography.button.copyWith(color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
