import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../providers/product_provider.dart';
import '../common/section_header.dart';
import '../common/shimmer_loading.dart';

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

/// Editorial collections carousel: tall rounded cards, snap paging, dots.
class ShopTheCollectionsSection extends StatefulWidget {
  final VoidCallback onNavigateToShop;
  final Function(int)? onNavigateTab;

  const ShopTheCollectionsSection({
    super.key,
    required this.onNavigateToShop,
    this.onNavigateTab,
  });

  @override
  State<ShopTheCollectionsSection> createState() =>
      _ShopTheCollectionsSectionState();
}

class _ShopTheCollectionsSectionState extends State<ShopTheCollectionsSection> {
  static const double _cardHeight = 440;
  static const double _viewportFraction = 0.82;

  late final PageController _pageController;
  double _page = 0;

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

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: _viewportFraction);
    _pageController.addListener(_handlePageChanged);
  }

  void _handlePageChanged() {
    if (!_pageController.hasClients) return;
    if (!_pageController.position.hasContentDimensions) return;
    final page = _pageController.page ?? 0;
    if ((page - _page).abs() < 0.001) return;
    if (!mounted) return;
    setState(() => _page = page);
  }

  @override
  void dispose() {
    _pageController.removeListener(_handlePageChanged);
    _pageController.dispose();
    super.dispose();
  }

  void _handleCollectionTap(ClothingCollectionItem item) {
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

    widget.onNavigateTab?.call(1); // Navigate to Shop screen
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionHeader(
              overline: 'FIND YOUR FIT',
              title: 'Shop the collections',
              actionLabel: 'View all',
              onAction: widget.onNavigateToShop,
            ),
          ),
          const SizedBox(height: 16),

          // Snap-scrolling collection cards
          SizedBox(
            height: _cardHeight,
            child: PageView.builder(
              controller: _pageController,
              itemCount: collections.length,
              padEnds: false,
              itemBuilder: (context, index) {
                final item = collections[index];
                return Padding(
                  padding: const EdgeInsets.only(left: 16, right: 6),
                  child: _buildCard(context, item),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          // Page indicator
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildPageIndicator(),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context, ClothingCollectionItem item) {
    return GestureDetector(
      onTap: () => _handleCollectionTap(item),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.surfaceMuted,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: item.image,
                fit: BoxFit.cover,
                placeholder: (context, url) => const ShimmerBox(
                  width: double.infinity,
                  height: double.infinity,
                ),
                errorWidget: (context, url, error) => Container(
                  color: AppColors.surfaceMuted,
                  child: const Icon(
                    Icons.checkroom,
                    color: AppColors.textMuted,
                    size: 40,
                  ),
                ),
              ),

              // Scrim so the type stays legible over any photo
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.45, 1.0],
                    colors: [
                      Colors.transparent,
                      AppColors.primary.withValues(alpha: 0.82),
                    ],
                  ),
                ),
              ),

              // Editorial index, top-left
              Positioned(
                top: 18,
                left: 18,
                child: Text(
                  '0${collections.indexOf(item) + 1}',
                  style: AppTypography.overline.copyWith(
                    color: AppColors.textLight,
                  ),
                ),
              ),

              // Title block, bottom-left
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.subtitle.toUpperCase(),
                      style: AppTypography.overline.copyWith(
                        color: AppColors.accentGold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      style: AppTypography.displaySmall.copyWith(
                        color: AppColors.textLight,
                        fontSize: 28,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          'Explore',
                          style: AppTypography.buttonSmall.copyWith(
                            color: AppColors.textLight,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 15,
                          color: AppColors.textLight,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      children: [
        for (int i = 0; i < collections.length; i++)
          Container(
            margin: const EdgeInsets.only(right: 6),
            height: 4,
            // Interpolates so the active pill slides between dots.
            width: 22 - 16 * (_page - i).abs().clamp(0.0, 1.0),
            decoration: BoxDecoration(
              color: (_page - i).abs() < 0.5
                  ? AppColors.primary
                  : AppColors.borderStrong,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    );
  }
}
