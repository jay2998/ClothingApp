import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/constants/app_assets.dart';
import '../../providers/product_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/common/luxury_badge.dart';
import '../../widgets/product/product_card.dart';
import '../../widgets/product/product_card_skeleton.dart';
import '../../widgets/navigation/app_drawer.dart';
import '../../widgets/home/shop_the_collections_section.dart';
import '../shop/product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onNavigateToShop;
  final Function(int)? onNavigateTab;
  final bool isActive;

  const HomeScreen({
    super.key,
    required this.onNavigateToShop,
    this.onNavigateTab,
    this.isActive = true,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ScrollController _scrollController;
  bool _isScreenEntering = true;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _triggerScreenShimmer();
  }

  void _triggerScreenShimmer() {
    if (mounted) {
      setState(() => _isScreenEntering = true);
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          setState(() => _isScreenEntering = false);
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    await Future.wait([
      productProvider.loadProducts(),
      productProvider.loadCategories(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final cart = Provider.of<CartProvider>(context);
    final wishlist = Provider.of<WishlistProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: AppDrawer(onNavigateTab: widget.onNavigateTab),
      body: RefreshIndicator(
        color: AppColors.accentGold,
        backgroundColor: Colors.white,
        onRefresh: _handleRefresh,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Top Navigation Bar
            SliverAppBar(
              pinned: true,
              floating: true,
              elevation: 0,
              backgroundColor: Colors.white,
              leading: Builder(
                builder: (context) => IconButton(
                  icon: const Icon(Icons.menu_rounded, color: AppColors.textPrimary, size: 24),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
              centerTitle: true,
              title: Text(
                'VELOUR',
                style: AppTypography.displayLarge.copyWith(
                  letterSpacing: 4,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              actions: [
                IconButton(
                  icon: Badge(
                    isLabelVisible: wishlist.itemCount > 0,
                    label: Text('${wishlist.itemCount}', style: const TextStyle(fontSize: 10)),
                    backgroundColor: AppColors.accentGold,
                    child: const Icon(Icons.favorite_border_rounded, size: 22),
                  ),
                  onPressed: () => widget.onNavigateTab?.call(2),
                ),
                IconButton(
                  icon: Badge(
                    isLabelVisible: cart.itemCount > 0,
                    label: Text('${cart.itemCount}', style: const TextStyle(fontSize: 10)),
                    backgroundColor: AppColors.primary,
                    child: const Icon(Icons.shopping_bag_outlined, size: 22),
                  ),
                  onPressed: () => widget.onNavigateTab?.call(3),
                ),
                const SizedBox(width: 6),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(0.8),
                child: Container(
                  color: AppColors.border.withValues(alpha: 0.5),
                  height: 0.8,
                ),
              ),
            ),

            // Hero Banner
            SliverToBoxAdapter(
              child: _buildHeroBanner(context),
            ),

            // Value Propositions Strip
            SliverToBoxAdapter(
              child: _buildValueStrip(),
            ),

            // Shop the Collections Section (Matching React Velour Collections)
            SliverToBoxAdapter(
              child: ShopTheCollectionsSection(
                onNavigateToShop: widget.onNavigateToShop,
                onNavigateTab: widget.onNavigateTab,
              ),
            ),

            // Best Sellers Section Title
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 28, 16, 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('CURATED ESSENTIALS', style: AppTypography.bodySmall.copyWith(letterSpacing: 1.2, color: AppColors.accentGold, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('Best Sellers', style: AppTypography.headingLarge),
                      ],
                    ),
                    TextButton(
                      onPressed: widget.onNavigateToShop,
                      child: const Row(
                        children: [
                          Text('View All', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.textPrimary),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Best Sellers Grid
            if (_isScreenEntering || productProvider.isLoading)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.60,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => const ProductCardSkeleton(),
                    childCount: 4,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.60,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final product = productProvider.bestSellers[index];
                      return ProductCard(
                        product: product,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)),
                          );
                        },
                      );
                    },
                    childCount: productProvider.bestSellers.length,
                  ),
                ),
              ),

            // Promo Banner
            SliverToBoxAdapter(
              child: _buildPromoBanner(context),
            ),

            // New Arrivals Section
            SliverToBoxAdapter(
              child: _buildNewArrivalsSection(context, productProvider),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 80),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroBanner(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          SizedBox(
            height: 480,
            width: double.infinity,
            child: CachedNetworkImage(
              imageUrl: AppAssets.fallbackHeroImage,
              fit: BoxFit.cover,
            ),
          ),
          Container(
            height: 480,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.2),
                  Colors.black.withValues(alpha: 0.6),
                  Colors.black.withValues(alpha: 0.85),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 36,
            left: 20,
            right: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const LuxuryBadge(label: 'AUTUMN / WINTER 2026', isSale: false),
                const SizedBox(height: 12),
                Text(
                  'Modern Silhouettes,\nTimeless Luxury.',
                  style: AppTypography.displayLarge.copyWith(
                    color: Colors.white,
                    fontSize: 28,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Explore tailored coats, organic cotton shirts, and Italian knitwear.',
                  style: AppTypography.bodyMedium.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: widget.onNavigateToShop,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  ),
                  child: const Text('Shop The Edit', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValueStrip() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      color: AppColors.surface,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildValueItem(Icons.local_shipping_outlined, 'Free Shipping', 'Over \$150'),
          _buildValueItem(Icons.replay_rounded, 'Easy Returns', '30-Day Policy'),
          _buildValueItem(Icons.verified_outlined, '100% Quality', 'Pure Fabrics'),
        ],
      ),
    );
  }

  Widget _buildValueItem(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Icon(icon, size: 24, color: AppColors.accentGold),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTypography.headingSmall.copyWith(fontSize: 12)),
            Text(subtitle, style: AppTypography.bodySmall.copyWith(fontSize: 11)),
          ],
        ),
      ],
    );
  }

  Widget _buildPromoBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SPECIAL OFFER', style: AppTypography.bodySmall.copyWith(color: AppColors.accentGold, letterSpacing: 1.2, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            'Enjoy 10% Off Your First Order',
            style: AppTypography.displayMedium.copyWith(color: Colors.white, fontSize: 20),
          ),
          const SizedBox(height: 6),
          Text(
            'Use promotional voucher VELOUR10 during checkout.',
            style: AppTypography.bodySmall.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildNewArrivalsSection(BuildContext context, ProductProvider provider) {
    final arrivals = provider.newArrivals;
    if (arrivals.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('New Arrivals', style: AppTypography.headingLarge),
              TextButton(
                onPressed: widget.onNavigateToShop,
                child: const Text('See All', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 290,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: arrivals.length,
            separatorBuilder: (context, index) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final product = arrivals[index];
              return SizedBox(
                width: 170,
                child: ProductCard(
                  product: product,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
