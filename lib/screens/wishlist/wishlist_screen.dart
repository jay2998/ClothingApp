import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../providers/wishlist_provider.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/product/product_card.dart';
import '../../widgets/product/product_card_skeleton.dart';
import '../../widgets/common/zeescents_app_bar.dart';
import '../../widgets/navigation/app_drawer.dart';
import '../shop/product_detail_screen.dart';

class WishlistScreen extends StatefulWidget {
  final VoidCallback onNavigateToShop;
  final Function(int)? onNavigateTab;
  final bool isActive;

  const WishlistScreen({
    super.key,
    required this.onNavigateToShop,
    this.onNavigateTab,
    this.isActive = true,
  });

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  bool _isScreenEntering = true;

  @override
  void initState() {
    super.initState();
    _triggerScreenShimmer();
  }

  @override
  void didUpdateWidget(covariant WishlistScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _triggerScreenShimmer();
    }
  }

  void _triggerScreenShimmer() {
    if (mounted) {
      setState(() => _isScreenEntering = true);
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() => _isScreenEntering = false);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final wishlist = Provider.of<WishlistProvider>(context);
    final cart = Provider.of<CartProvider>(context, listen: false);
    final items = wishlist.wishlistItems;

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: AppDrawer(onNavigateTab: widget.onNavigateTab),
      appBar: ZeeScentsAppBar(
        showLogo: true,
        showDrawerButton: true,
        onNavigateTab: widget.onNavigateTab,
      ),
      body: RefreshIndicator(
        color: AppColors.accentGold,
        backgroundColor: Colors.white,
        onRefresh: () => wishlist.fetchWishlist(),
        child: (_isScreenEntering || (wishlist.isLoading && items.isEmpty))
            ? GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: 4,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.58,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemBuilder: (context, index) => const ProductCardSkeleton(),
              )
            : items.isEmpty
                ? CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  height: 80,
                                  width: 80,
                                  decoration: const BoxDecoration(
                                    color: AppColors.surface,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.favorite_border_rounded, size: 36, color: AppColors.textMuted),
                                ),
                                const SizedBox(height: 20),
                                Text('Nothing saved here yet', style: AppTypography.headingMedium),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap the heart icon on any fragrance to curate your personal wish collection.',
                                  style: AppTypography.bodyMedium,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 24),
                                ElevatedButton(
                                  onPressed: widget.onNavigateToShop,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                  ),
                                  child: const Text('Browse Fragrances'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.58,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                    ),
                    itemBuilder: (context, index) {
                      final product = items[index];
                      return Column(
                        children: [
                          Expanded(
                            child: ProductCard(
                              product: product,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ProductDetailScreen(product: product),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Move to Bag CTA
                          SizedBox(
                            width: double.infinity,
                            height: 38,
                            child: ElevatedButton(
                              onPressed: product.isSoldOut
                                  ? null
                                  : () async {
                                      final moved = await wishlist.moveToBag(product, cart);
                                      if (context.mounted && moved) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('${product.title} moved to bag!'),
                                            backgroundColor: AppColors.primary,
                                          ),
                                        );
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                              child: Text(
                                product.isSoldOut ? 'Sold out' : 'Move to bag',
                                style: AppTypography.badge.copyWith(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
      ),
    );
  }
}
