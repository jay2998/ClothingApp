import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../providers/cms_provider.dart';
import '../../widgets/common/luxury_badge.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cms = Provider.of<CmsProvider>(context);
    final story = cms.aboutStory;
    final stats = cms.aboutStats;
    final partners = cms.aboutPartners;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text('Our Story', style: AppTypography.headingMedium),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.accentGold,
        backgroundColor: Colors.white,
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
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: CachedNetworkImage(
                  imageUrl: story.resolvedImage,
                  fit: BoxFit.cover,
                  errorWidget: (context, error, stackTrace) => Container(color: AppColors.surface),
                ),
              ),
              const SizedBox(height: 18),

              LuxuryBadge(label: '${story.badgeLabel} · ${story.badgeText}'),
              const SizedBox(height: 14),
              Text(story.title, style: AppTypography.displayLarge.copyWith(fontSize: 26)),
              const SizedBox(height: 16),
              Text(
                story.content,
                style: AppTypography.bodyMedium.copyWith(height: 1.6, fontSize: 14),
              ),
              const SizedBox(height: 28),

              // Trust Partner Bar from CMS
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.accentGold,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        partners.rating,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(partners.trustText, style: AppTypography.headingSmall.copyWith(fontSize: 14)),
                          const Text('Overwhelmingly 5-star verified customer satisfaction', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Dynamic Trust Stats Cards from CMS
              if (stats.isNotEmpty) ...[
                Text('By the Numbers', style: AppTypography.headingLarge),
                const SizedBox(height: 16),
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
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            stat.stat,
                            style: AppTypography.displayMedium.copyWith(
                              color: AppColors.primary,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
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
                const SizedBox(height: 28),
              ],

              // Pillars
              Text('Our Core Values', style: AppTypography.headingLarge),
              const SizedBox(height: 16),

              _pillarCard(
                title: 'Artisan Quality Oils',
                description: 'We prioritize high oil concentrations (Extrait de Parfum) to ensure an enduring sillage and rich olfactory progression.',
                icon: Icons.spa_outlined,
              ),
              const SizedBox(height: 12),
              _pillarCard(
                title: 'Thoughtful Composition',
                description: 'Each formulation undergoes meticulous balancing over months, harmonizing bright top accords with velvety heart florals.',
                icon: Icons.auto_awesome_outlined,
              ),
              const SizedBox(height: 12),
              _pillarCard(
                title: 'Bespoke Experience',
                description: 'From tactile minimalist packaging to customer-first service, every detail is engineered to offer pure distinction.',
                icon: Icons.diamond_outlined,
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pillarCard({required String title, required String description, required IconData icon}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 22, color: AppColors.accentGold),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.headingSmall.copyWith(fontSize: 15)),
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
