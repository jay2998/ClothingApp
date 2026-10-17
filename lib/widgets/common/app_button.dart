import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';

/// Full-width primary action. Ink fill, white label, 52px tall.
///
/// Shows a spinner and blocks input while [isLoading] is true. The button
/// lifts slightly when pressed and casts a soft shadow so it reads as a
/// physical slab the shopper can push down.
class PrimaryButton extends StatefulWidget {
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
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _pressed = false;

  void _onTapDown(_) => setState(() => _pressed = true);
  void _onTapUp(_) {
    if (!widget.isLoading) HapticFeedback.lightImpact();
    setState(() => _pressed = false);
  }
  void _onTapCancel() => setState(() => _pressed = false);

  @override
  Widget build(BuildContext context) {
    final fg = widget.textColor ?? AppColors.textLight;
    final bg = widget.backgroundColor ?? AppColors.cta;
    final scale = 1 - (0.04 * (_pressed ? 1 : 0));
    final elevation = _pressed ? 0.0 : 6.0;
    final shadow = _pressed
        ? const Color(0x00000000)
        : AppColors.ink.withValues(alpha: 0.25);

    return SizedBox(
      width: widget.isExpanded ? double.infinity : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: widget.height),
        child: GestureDetector(
          onTapDown: widget.isLoading ? null : _onTapDown,
          onTapUp: widget.isLoading ? null : _onTapUp,
          onTapCancel: widget.isLoading ? null : _onTapCancel,
          child: AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 80),
            curve: Curves.easeOut,
            child: ElevatedButton(
              onPressed: widget.isLoading ? null : widget.onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: bg,
                foregroundColor: fg,
                disabledBackgroundColor: AppColors.surfaceSunken,
                disabledForegroundColor: AppColors.textDisabled,
                elevation: elevation,
                shadowColor: shadow,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                ),
                textStyle: AppTypography.button.copyWith(color: fg),
              ),
              child: widget.isLoading
                  ? _Loader(color: fg)
                  : _Content(text: widget.text, icon: widget.icon, color: fg),
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-width outlined action. Soft border, ink label, 52px tall.
///
/// Lifts on press and warms the border toward terracotta so the tap reads as
/// a deliberate brand answer.
class SecondaryButton extends StatefulWidget {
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
  State<SecondaryButton> createState() => _SecondaryButtonState();
}

class _SecondaryButtonState extends State<SecondaryButton> {
  bool _pressed = false;

  void _onTapDown(_) => setState(() => _pressed = true);
  void _onTapUp(_) {
    if (!widget.isLoading) HapticFeedback.lightImpact();
    setState(() => _pressed = false);
  }
  void _onTapCancel() => setState(() => _pressed = false);

  @override
  Widget build(BuildContext context) {
    final fg = widget.textColor ?? AppColors.link;
    final border = widget.borderColor ?? AppColors.borderStrong;
    final scale = 1 - (0.04 * (_pressed ? 1 : 0));
    final pressedBorder = _pressed ? AppColors.terracotta : border;

    return SizedBox(
      width: widget.isExpanded ? double.infinity : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: widget.height),
        child: GestureDetector(
          onTapDown: widget.isLoading ? null : _onTapDown,
          onTapUp: widget.isLoading ? null : _onTapUp,
          onTapCancel: widget.isLoading ? null : _onTapCancel,
          child: AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 80),
            curve: Curves.easeOut,
            child: OutlinedButton(
              onPressed: widget.isLoading ? null : widget.onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: fg,
                disabledForegroundColor: AppColors.textDisabled,
                side: BorderSide(
                  color: pressedBorder,
                  width: 1,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                ),
                textStyle: AppTypography.button.copyWith(color: fg),
              ),
              child: widget.isLoading
                  ? _Loader(color: fg)
                  : _Content(text: widget.text, icon: widget.icon, color: fg),
            ),
          ),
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
