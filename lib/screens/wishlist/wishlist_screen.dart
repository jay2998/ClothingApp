import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/navigation/app_page_route.dart';
import '../../models/product_model.dart';
import '../../providers/wishlist_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/product/product_card.dart';
import '../../widgets/product/product_card_skeleton.dart';
import '../../widgets/common/almino_app_bar.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/empty_illustrations.dart';
import '../../widgets/common/trending_carousel.dart';
import '../../widgets/common/nav_bar_clearance.dart';
import '../../widgets/common/offline_banner.dart';
import '../../widgets/common/staggered_cell.dart';
import '../../widgets/common/app_refresh_indicator.dart';
import '../../widgets/navigation/app_drawer.dart';
import '../shop/product_detail_screen.dart';

class WishlistScreen extends StatelessWidget {
  final VoidCallback onNavigateToShop;
  final Function(int)? onNavigateTab;
  final bool isActive;

  /// Lets the host observe this screen's drawer so it can layer its floating
  /// nav bar behind it. Only the visible tab should pass a key.
  final GlobalKey<ScaffoldState>? scaffoldKey;

  const WishlistScreen({
    super.key,
    required this.onNavigateToShop,
    this.onNavigateTab,
    this.isActive = true,
    this.scaffoldKey,
  });

  @override
  Widget build(BuildContext context) {
    final wishlist = Provider.of<WishlistProvider>(context);
    final cart = Provider.of<CartProvider>(context, listen: false);
    final products = Provider.of<ProductProvider>(context);
    final items = wishlist.wishlistItems;
    final isLoading = wishlist.isLoading && items.isEmpty;
    // The collection load is app-wide, so its failure is the app's only
    // record of being unable to reach the backend.
    final isOffline = products.errorMessage != null && !products.isLoading;

    return ScrollUnderScaffold(
      scaffoldKey: scaffoldKey,
      backgroundColor: AppColors.linen,
      drawer: AppDrawer(onNavigateTab: onNavigateTab),
      appBar: (scrollUnder) => AlminaAppBar(
        showLogo: true,
        showDrawerButton: true,
        scrollUnder: scrollUnder,
      ),
      body: Column(
        children: [
          OfflineBanner(
            visible: isOffline,
            isRetrying: products.isLoading,
            onRetry: products.loadProducts,
          ),
          Expanded(
            child: AppRefreshIndicator(
              color: AppColors.terracotta,
              backgroundColor: AppColors.linen,
              onRefresh: () => wishlist.fetchWishlist(),
              child: isLoading
                  ? CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        _buildGrid(
                          context,
                          childCount: 4,
                          itemBuilder: (context, index) =>
                              const ProductCardSkeleton(),
                        ),
                      ],
                    )
                  : items.isEmpty
                  ? _buildEmptyState(context)
                  : CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(
                          child: _buildHeader(context, items.length),
                        ),
                        _buildGrid(
                          context,
                          childCount: items.length,
                          itemBuilder: (context, index) {
                            final product = items[index];
                            return _buildCell(context, product, wishlist, cart);
                          },
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  /// Title and count above the saved grid.
  Widget _buildHeader(BuildContext context, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  'Wishlist',
                  style: AppTypography.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                count == 1 ? '1 item' : '$count items',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          if (count > 0) ...[
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              width: double.infinity,
              height: 36,
              child: OutlinedButton(
                onPressed: () => _moveAllToBag(context),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  side: BorderSide(
                    color: AppColors.borderStrong,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  textStyle: AppTypography.buttonSmall.copyWith(fontSize: 12),
                ),
                child: Text(
                  'Move all to bag',
                  style: AppTypography.buttonSmall.copyWith(
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Moves every wishlisted item into the bag in one go.
  Future<void> _moveAllToBag(BuildContext context) async {
    final wishlist = Provider.of<WishlistProvider>(context, listen: false);
    final cart = Provider.of<CartProvider>(context, listen: false);
    final items = wishlist.wishlistItems;

    final messenger = ScaffoldMessenger.of(context);
    int moved = 0;
    for (final product in items) {
      final success = await wishlist.moveToBag(product, cart);
      if (success) moved++;
    }

    if (!context.mounted) return;

    if (moved == items.length) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('All ${items.length} items moved to bag'),
          action: SnackBarAction(
            label: 'VIEW BAG',
            textColor: AppColors.terracotta,
            onPressed: () => onNavigateTab?.call(3),
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.pillRadius,
          ),
        ),
      );
    } else if (moved > 0) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('$moved of ${items.length} items moved to bag'),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.pillRadius,
          ),
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(cart.errorMessage ?? 'Could not move items to bag'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.pillRadius,
          ),
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Grid
  // ---------------------------------------------------------------------------

  Widget _buildGrid(
    BuildContext context, {
    required int childCount,
    required Widget Function(BuildContext, int) itemBuilder,
  }) {
    // Derived from the real card height so the 3:4 image keeps its ratio at
    // any width and text size.
    final ratio = ProductCardMetrics.aspectRatio(
      cellWidth: ProductCardMetrics.columnWidth(context),
      textScale: AppTextScale.factorOf(context),
      extraHeight: ProductCardMetrics.ctaHeight,
    );

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md + NavBarClearance.of(context),
      ),
      // 0.52 leaves room for a true 3:4 image plus the "Move to bag" row.
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          // 0.52 leaves room for a true 3:4 image plus the "Move to bag" row.
          crossAxisCount: 2,
          childAspectRatio: ratio,
          crossAxisSpacing: 14,
          mainAxisSpacing: 18,
        ),
        itemCount: childCount,
        itemBuilder: (context, index) =>
            StaggeredCell(index: index, child: itemBuilder(context, index)),
      ),
    );
  }

  Widget _buildCell(
    BuildContext context,
    ProductModel product,
    WishlistProvider wishlist,
    CartProvider cart,
  ) {
    return Column(
      children: [
        Expanded(
          child: ProductCard(
            product: product,
            heroTag: productHeroTag(product),
            onTap: () {
              Navigator.push(
                context,
                AppPageRoute(
                  builder: (_) => ProductDetailScreen(product: product),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        SizedBox(
          height: 36,
          width: double.infinity,
          child: OutlinedButton(
            onPressed: product.isSoldOut
                ? null
                : () async {
                    final moved = await wishlist.moveToBag(product, cart);
                    if (!context.mounted) return;
                    final messenger = ScaffoldMessenger.of(context);
                    if (!moved) {
                      // The server refused the move, so the product is still
                      // in the wishlist — say so rather than let a tap on a
                      // button that did nothing read as a success.
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            cart.errorMessage ?? 'Could not move to bag',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          backgroundColor: AppColors.error,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.pillRadius,
                          ),
                          duration: const Duration(seconds: 2),
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      );
                      return;
                    }
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text('${product.title} moved to bag'),
                        action: SnackBarAction(
                          label: 'VIEW BAG',
                          textColor: AppColors.terracotta,
                          onPressed: () => onNavigateTab?.call(3),
                        ),
                      ),
                    );
                  },
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.zero,
              side: BorderSide(
                color: product.isSoldOut
                    ? AppColors.borderLight
                    : AppColors.borderStrong,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              textStyle: AppTypography.buttonSmall.copyWith(fontSize: 12),
            ),
            child: Text(
              product.isSoldOut ? 'Sold out' : 'Move to bag',
              style: AppTypography.buttonSmall.copyWith(
                fontSize: 12,
                color: product.isSoldOut
                    ? AppColors.textDisabled
                    : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Empty state
  // ---------------------------------------------------------------------------

  Widget _buildEmptyState(BuildContext context) {
    final nav = onNavigateTab;
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            illustration: const HeartHangerEmpty(size: 120),
            title: 'Your wishlist is empty',
            message: 'Tap the heart on any piece to save it here for later.',
            actionLabel: 'Browse the collection',
            onAction: onNavigateToShop,
            secondaryLabel: nav == null ? null : 'View your bag',
            onSecondary: nav == null ? null : () => nav(3),
          ),
        ),
        SliverToBoxAdapter(
          child: TrendingCarousel(
            title: 'Recently viewed',
            onOpen: (product) {
              Navigator.push(
                context,
                AppPageRoute(
                  builder: (_) => ProductDetailScreen(product: product),
                ),
              );
            },
          ),
        ),
        // Keeps the carousel clear of the floating nav bar.
        SliverToBoxAdapter(
          child: SizedBox(height: NavBarClearance.of(context)),
        ),
      ],
    );
  }
}


