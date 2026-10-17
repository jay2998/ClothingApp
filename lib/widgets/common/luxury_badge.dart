import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';

class LuxuryBadge extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? textColor;
  final bool isSmall;
  final bool isSale;

  const LuxuryBadge({
    super.key,
    required this.label,
    this.backgroundColor,
    this.textColor,
    this.isSmall = false,
    this.isSale = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isSale ? AppColors.errorBg : (backgroundColor ?? AppColors.accentGoldLight);
    final fg = isSale ? AppColors.error : (textColor ?? AppColors.textPrimary);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? 8 : 10,
        vertical: isSmall ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fg.withValues(alpha: 0.25), width: 0.8),
      ),
      child: Text(
        label.toUpperCase(),
        style: AppTypography.badge.copyWith(
          color: fg,
          fontSize: isSmall ? 9.5 : 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
