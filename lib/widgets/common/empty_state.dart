import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import 'app_button.dart';
import 'hanger_empty.dart';

/// The shared empty state: a line-art illustration, a serif headline, a line of
/// copy, a primary way out and an optional secondary link.
///
/// The whole block fades and rises into place over [AppMotion.reveal] (400ms),
/// and holds still when the platform asks for reduced motion.
class EmptyState extends StatelessWidget {
  /// The line-art mark above the copy. Defaults to the generic hanger; pass a
  /// purpose-built illustration (see `empty_illustrations.dart`) to give the
  /// screen its own character.
  final Widget illustration;

  final String title;
  final String message;

  /// Primary action. Both [actionLabel] and [onAction] are required for the
  /// button to appear.
  final String? actionLabel;
  final VoidCallback? onAction;

  /// A quieter way out, shown as an underlined link beneath the button. Both
  /// [secondaryLabel] and [onSecondary] are required for it to appear.
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  final EdgeInsetsGeometry padding;

  const EmptyState({
    super.key,
    this.illustration = const HangerEmpty(size: 120),
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  @override
  Widget build(BuildContext context) {
    return _Reveal(
      child: Center(
        child: SingleChildScrollView(
          padding: padding,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                illustration,
                const SizedBox(height: AppSpacing.xl),
                Text(
                  title,
                  style: AppTypography.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  message,
                  style: AppTypography.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: AppSpacing.xl),
                  PrimaryButton(
                    text: actionLabel!,
                    isExpanded: false,
                    onPressed: onAction,
                  ),
                ],
                if (secondaryLabel != null && onSecondary != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  _SecondaryLink(
                    label: secondaryLabel!,
                    onTap: onSecondary!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The optional underlined link beneath the primary action.
class _SecondaryLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SecondaryLink({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.terracotta,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        minimumSize: const Size(0, AppSpacing.touchTarget),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: AppTypography.buttonSmall.copyWith(
          color: AppColors.terracotta,
          decoration: TextDecoration.underline,
          decorationColor: AppColors.terracotta,
        ),
      ),
    );
  }
}

/// Fades the child up into place once, honouring reduced motion.
class _Reveal extends StatelessWidget {
  final Widget child;

  const _Reveal({required this.child});

  @override
  Widget build(BuildContext context) {
    if (AppMotion.isReduced(context)) return child;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: AppMotion.reveal,
      curve: AppMotion.enterDecelerate,
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 16),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
