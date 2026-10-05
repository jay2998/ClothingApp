import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'shimmer_loading.dart';

/// Banner skeleton loader for Home and Shop header
class BannerSkeleton extends StatelessWidget {
  final double height;
  final double borderRadius;

  const BannerSkeleton({
    super.key,
    this.height = 460,
    this.borderRadius = 0,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.skeleton,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}
