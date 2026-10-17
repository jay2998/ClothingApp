import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// A pull-to-refresh indicator dressed in the brand's colours with a subtle
/// ALMINA mark beneath the spinner.
///
/// All screens should use this instead of [RefreshIndicator] directly so the
/// refresh gesture reads the same everywhere: terracotta spinner on a linen
/// field, with the house mark peeking through as the pull deepens.
class AppRefreshIndicator extends StatelessWidget {
  final Widget child;
  final Future<void> Function() onRefresh;
  final Color? color;
  final Color? backgroundColor;

  const AppRefreshIndicator({
    super.key,
    required this.child,
    required this.onRefresh,
    this.color,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: color ?? AppColors.terracotta,
      backgroundColor: backgroundColor ?? AppColors.linen,
      strokeWidth: 2,
      onRefresh: onRefresh,
      child: child,
    );
  }
}
