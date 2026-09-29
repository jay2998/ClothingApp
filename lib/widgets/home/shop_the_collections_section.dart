import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../providers/product_provider.dart';

class ClothingCollectionItem {
  final String title;
  final String subtitle;
  final String query;
  final String image;

  const ClothingCollectionItem({
    required this.title,
    required this.subtitle,
    required this.query,
    required this.image,
  });
}

class ShopTheCollectionsSection extends StatelessWidget {
  final VoidCallback onNavigateToShop;
  final Function(int)? onNavigateTab;

  const ShopTheCollectionsSection({
    super.key,
    required this.onNavigateToShop,
    this.onNavigateTab,
  });

  static const List<ClothingCollectionItem> collections = [
    ClothingCollectionItem(
      title: "Women",
      subtitle: "Modern essentials",
      query: "women",
      image: "https://images.unsplash.com/photo-1483985988355-763728e1935b?auto=format&fit=crop&w=1000&q=85",
    ),
    ClothingCollectionItem(
      title: "Men",
      subtitle: "Everyday, elevated",
      query: "men",
      image: "https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?auto=format&fit=crop&w=1000&q=85",
    ),
    ClothingCollectionItem(
      title: "New arrivals",
      subtitle: "Just landed",
      query: "new-arrivals",
      image: "https://images.unsplash.com/photo-1539109136881-3be0616acf4b?auto=format&fit=crop&w=1000&q=85",
    ),
  ];

  void _handleCollectionTap(BuildContext context, ClothingCollectionItem item) {
    final productProvider = Provider.of<ProductProvider>(context, listen: false);

    if (item.query == 'women') {
      productProvider.setSelectedDepartment('Women');
      productProvider.setSelectedCategory('All Products');
    } else if (item.query == 'men') {
      productProvider.setSelectedDepartment('Men');
      productProvider.setSelectedCategory('All Products');
    } else if (item.query == 'new-arrivals') {
      productProvider.setSelectedDepartment('All');
      productProvider.setSelectedCategory('All Products');
    }

    onNavigateTab?.call(1); // Navigate to Shop screen
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Kicker
          Text(
            'FIND YOUR FIT',
            style: AppTypography.bodySmall.copyWith(
              letterSpacing: 1.6,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 6),

          // Main Heading
          Text(
            'Shop the collections',
            style: AppTypography.headingLarge.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),

          // Subtitle
          Text(
            'Pieces worth reaching for, day after day.',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 20),

          // 3 Collection Cards Carousel / Grid
          SizedBox(
            height: 380,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: collections.length,
              separatorBuilder: (context, index) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final item = collections[index];
                return GestureDetector(
                  onTap: () => _handleCollectionTap(context, item),
                  child: Container(
                    width: 270,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppColors.surface,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Background Editorial Photo
                          CachedNetworkImage(
                            imageUrl: item.image,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: const Color(0xFFF1F1F3),
                              child: const Center(
                                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: const Color(0xFFF1F1F3),
                              child: const Icon(Icons.checkroom, color: AppColors.textMuted, size: 40),
                            ),
                          ),

                          // Subtle Dark Gradient at Bottom
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: const [0.55, 1.0],
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.78),
                                ],
                              ),
                            ),
                          ),

                          // Bottom Content: Subtitle, Title & Right Arrow
                          Positioned(
                            bottom: 16,
                            left: 16,
                            right: 16,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        item.subtitle,
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.85),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.title,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withValues(alpha: 0.25),
                                  ),
                                  child: const Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Colors.white,
                                    size: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
