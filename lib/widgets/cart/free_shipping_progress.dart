import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/currency_formatter.dart';

class FreeShippingProgress extends StatelessWidget {
  final double currentSubtotal;
  final double threshold;

  const FreeShippingProgress({
    super.key,
    required this.currentSubtotal,
    this.threshold = 3000.0,
  });

  @override
  Widget build(BuildContext context) {
    final bool qualifies = currentSubtotal >= threshold;
    final double remaining = threshold - currentSubtotal;
    final double progress = (currentSubtotal / threshold).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: qualifies ? AppColors.successBg : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: qualifies ? AppColors.success.withValues(alpha: 0.2) : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                qualifies ? Icons.check_circle_rounded : Icons.local_shipping_outlined,
                size: 18,
                color: qualifies ? AppColors.success : AppColors.textPrimary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  qualifies
                      ? 'Congratulations! You unlocked FREE shipping.'
                      : 'Add ${CurrencyFormatter.format(remaining)} more to get FREE shipping!',
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: qualifies ? AppColors.success : AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Animates up from empty on first paint, then glides to each new value.
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 6,
                backgroundColor: AppColors.surfaceSunken,
                valueColor: AlwaysStoppedAnimation<Color>(
                  qualifies ? AppColors.success : AppColors.terracotta,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
