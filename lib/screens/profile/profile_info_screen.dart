import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../widgets/common/almino_app_bar.dart';

/// A small, quiet screen for a profile section that has no home of its own yet.
///
/// It states plainly what the section is for instead of inventing content, so
/// every row in the profile leads somewhere real.
class ProfileInfoScreen extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;

  const ProfileInfoScreen({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.info_outline_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.linen,
      appBar: AlminaAppBar(
        showLogo: false,
        showBackButton: true,
        titleText: title,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: AppRadius.cardRadius,
            border: Border.all(color: AppColors.lineSoft),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: AppColors.paperDeep,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 22, color: AppColors.textPrimary),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(title, style: AppTypography.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(message, style: AppTypography.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
