import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../widgets/common/stitch_divider.dart';
import '../../core/constants/app_typography.dart';
import '../../providers/cms_provider.dart';
import '../../widgets/common/luxury_badge.dart';
import '../../widgets/common/almino_app_bar.dart';
import '../../widgets/common/app_refresh_indicator.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cms = Provider.of<CmsProvider>(context);
    final story = cms.aboutStory;
    // Only figures the CMS actually sent are shown. The model fills absent
    // fields with placeholders, and a placeholder is not a statistic.
    final stats = cms.aboutStats
        .where(
          (stat) => stat.stat.trim().isNotEmpty && stat.label.trim().isNotEmpty,
        )
        .toList();
    // The partners section is the same story: it arrives with a built-in
    // "4.9/5 · Trusted by 1k+ customers", which is a claim rather than data,
    // so the bar is only drawn when the CMS supplied its own copy.
    final partnersSection = cms.getSectionContent('about', 'partners');
    final trustText = _providedText(partnersSection, 'trustText');
    final rating = _providedText(partnersSection, 'rating');
    final showTrustBar = trustText.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.linen,
      appBar: const AlminaAppBar(
        showLogo: false,
        showBackButton: true,
        titleText: 'Our Story',
      ),
      body: AppRefreshIndicator(
        color: AppColors.terracotta,
        backgroundColor: AppColors.linen,
        onRefresh: () => cms.loadCmsData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Story Image from CMS
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: CachedNetworkImage(
                  imageUrl: story.resolvedImage,
                  fit: BoxFit.cover,
                  // Full column width and 200 tall — a screenful, never the
                  // whole uploaded file. Never upscales a smaller source.
                  memCacheWidth: 1280,
                  errorWidget: (context, error, stackTrace) =>
                      Container(color: AppColors.surface),
                ),
              ),
              const SizedBox(height: 18),

              LuxuryBadge(label: '${story.badgeLabel} · ${story.badgeText}'),
              const SizedBox(height: 14),
              Text(story.title, style: AppTypography.displaySmall),
              const SizedBox(height: AppSpacing.sm),
              Text(
                story.content,
                style: AppTypography.bodyMedium.copyWith(height: 1.6),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Trust Partner Bar from CMS, only when the CMS provided the copy.
              if (showTrustBar) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.borderLight),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      if (rating.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.ink,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Text(
                            rating,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      Expanded(
                        child: Text(
                          trustText,
                          style: AppTypography.headingSmall.copyWith(
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),
                const StitchDivider(),
                const SizedBox(height: AppSpacing.lg),
              ],

              // Dynamic Trust Stats Cards from CMS
              if (stats.isNotEmpty) ...[
                Text('By the Numbers', style: AppTypography.titleLarge),
                const SizedBox(height: AppSpacing.md),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: stats.length,
                  itemBuilder: (context, index) {
                    final stat = stats[index];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.borderLight),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            stat.stat,
                            style: AppTypography.displayMedium.copyWith(
                              color: AppColors.link,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            stat.label,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              const StitchDivider(),
              const SizedBox(height: AppSpacing.lg),

              // Pillars
              Text('Our Core Values', style: AppTypography.titleLarge),
              const SizedBox(height: AppSpacing.md),

              _pillarCard(
                title: 'Considered Fabrics',
                description: 'We source long-wearing natural fibres and refined blends so every piece keeps its shape, hand and colour season after season.',
                icon: Icons.texture_rounded,
              ),
              const SizedBox(height: AppSpacing.sm),
              _pillarCard(
                title: 'Timeless Design',
                description: 'Each silhouette is refined over many seasons, balancing relaxed everyday shapes with a sharp, modern line.',
                icon: Icons.auto_awesome_outlined,
              ),
              const SizedBox(height: AppSpacing.sm),
              _pillarCard(
                title: 'Responsible Craft',
                description: 'From minimal recyclable packaging to fair, audited suppliers, every detail is chosen to be worn for years, not seasons.',
                icon: Icons.diamond_outlined,
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  /// The value for [key], but only when the CMS actually sent a non-empty one.
  ///
  /// Everything else on these pages comes from models that substitute their own
  /// placeholders for missing fields, so a value is only real if it is present
  /// in the raw section payload.
  static String _providedText(Map<String, dynamic>? section, String key) {
    final value = section?[key];
    if (value is! String) return '';
    final trimmed = value.trim();
    return trimmed;
  }

  Widget _pillarCard({
    required String title,
    required String description,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.large,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadius.md),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, size: 22, color: AppColors.accentGoldDark),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.headingSmall.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 6),
                Text(description, style: AppTypography.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

