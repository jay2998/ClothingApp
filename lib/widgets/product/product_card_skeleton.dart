import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../common/shimmer_loading.dart';

/// Skeleton loader mirroring the [ProductCard] layout: a 3:4 image with the
/// name and price placeholders beneath it.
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
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md - 4),
          const ShimmerBox(width: 150, height: 12, borderRadius: 4),
          const SizedBox(height: 4),
          const ShimmerBox(width: 70, height: 14, borderRadius: 4),
        ],
      ),
    );
  }
}
