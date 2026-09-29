import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../common/shimmer_loading.dart';

/// Skeleton loader matching ProductCard luxury aesthetics
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Box Skeleton
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFEEEEEE),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
                ),
              ),
            ),
            // Content Skeleton
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ShimmerBox(width: 60, height: 10, borderRadius: 4),
                  const SizedBox(height: 8),
                  const ShimmerBox(width: double.infinity, height: 14, borderRadius: 4),
                  const SizedBox(height: 6),
                  const ShimmerBox(width: 80, height: 10, borderRadius: 4),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      ShimmerBox(width: 70, height: 14, borderRadius: 4),
                      ShimmerBox(width: 28, height: 28, borderRadius: 14),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
