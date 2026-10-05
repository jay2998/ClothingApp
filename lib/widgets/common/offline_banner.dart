import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';

/// A slim "You're offline" strip with a retry.
///
/// Sits under a screen's header when its data could not be reached. This app
/// has no connectivity plugin, so the screens decide when to show it from the
/// failure state the data layer already reports — the banner never guesses.
/// It disappears on its own as soon as a retry succeeds, because that clears
/// the failure state the caller is watching.
class OfflineBanner extends StatelessWidget {
  /// Whether the section the caller is showing has failed to load.
  final bool visible;

  /// Re-runs the failed load. Omit to render the strip without an action.
  final VoidCallback? onRetry;

  /// Shows a spinner in place of the label while the retry is in flight.
  final bool isRetrying;

  /// What the strip says. The default is what the guard asks for.
  final String message;

  /// Height of the strip. Slim on purpose: it must not push the page down.
  static const double height = 44;

  const OfflineBanner({
    super.key,
    required this.visible,
    this.onRetry,
    this.isRetrying = false,
    this.message = "You're offline",
  });

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();

    return Semantics(
      liveRegion: true,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.paperSunken,
          border: Border(
            bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.6)),
          ),
        ),
        padding: const EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.xs,
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 16,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                message,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (onRetry != null) _buildRetry(context),
          ],
        ),
      ),
    );
  }

  /// The retry fills the strip's height, so it stays a comfortable target
  /// without making the strip any taller.
  Widget _buildRetry(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Retry',
      child: InkWell(
        onTap: isRetrying ? null : onRetry,
        child: SizedBox(
          height: height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Center(
              child: isRetrying
                  ? const SizedBox(
                      height: 14,
                      width: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.8,
                        color: AppColors.textSecondary,
                      ),
                    )
                  : Text(
                      'Retry',
                      style: AppTypography.buttonSmall.copyWith(
                        color: AppColors.ink,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.ink,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}