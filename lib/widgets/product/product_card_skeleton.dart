import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../common/shimmer_loading.dart';

/// Skeleton loader mirroring the [ProductCard] layout: a 3:4 image with the
/// title, price and colour-swatch placeholders beneath it.
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 3 / 4,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.skeleton,
                borderRadius: AppRadius.xxlRadius,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const ShimmerBox(width: 130, height: 12, borderRadius: 4),
          const SizedBox(height: AppSpacing.xs),
          const ShimmerBox(width: 62, height: 13, borderRadius: 4),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: const [
              ShimmerBox(width: 12, height: 12, borderRadius: 6),
              SizedBox(width: 6),
              ShimmerBox(width: 12, height: 12, borderRadius: 6),
              SizedBox(width: 6),
              ShimmerBox(width: 12, height: 12, borderRadius: 6),
            ],
          ),
        ],
      ),
    );
  }
}
