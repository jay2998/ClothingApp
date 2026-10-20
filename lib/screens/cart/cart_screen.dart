import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/navigation/app_page_route.dart';
import '../../models/cart_model.dart';
import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/cart/cart_item_tile.dart';
import '../../widgets/cart/free_shipping_copy.dart';
import '../../widgets/cart/free_shipping_progress.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/almino_app_bar.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/empty_illustrations.dart';
import '../../widgets/common/stitch_divider.dart';
import '../../widgets/common/trending_carousel.dart';
import '../../widgets/common/nav_bar_clearance.dart';
import '../../widgets/common/offline_banner.dart';
import '../../widgets/common/app_refresh_indicator.dart';
import '../../widgets/navigation/app_drawer.dart';
import '../shop/product_detail_screen.dart';
import '../checkout/checkout_screen.dart';

class CartScreen extends StatefulWidget {
  final VoidCallback onNavigateToShop;
  final Function(int)? onNavigateTab;

  /// True when this screen is hosted as a tab by [MainNavigationScreen], which
  /// floats its own nav bar over the bottom of the page. False when the screen
  /// is pushed on its own, where there is nothing to clear.
  final bool hasFloatingNav;

  /// Lets the host observe this screen's drawer so it can layer its floating
  /// nav bar behind it. Only the visible tab should pass a key.
  final GlobalKey<ScaffoldState>? scaffoldKey;

  const CartScreen({
    super.key,
    required this.onNavigateToShop,
    this.onNavigateTab,
    this.hasFloatingNav = true,
    this.scaffoldKey,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _promoController = TextEditingController();

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _applyCoupon() async {
    final code = _promoController.text.trim();
    if (code.isEmpty) return;

    final cart = Provider.of<CartProvider>(context, listen: false);
    final success = await cart.applyPromo(code);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Promo code "$code" applied!'),
          backgroundColor: AppColors.success,
          action: SnackBarAction(
            label: 'REMOVE',
            textColor: AppColors.accentGold,
            onPressed: () => cart.removePromo(),
          ),
        ),
      );
      _promoController.clear();
    } else if (cart.promoError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(cart.promoError!),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  /// Removes the line and offers to put it back exactly as it was.
  void _handleRemove(CartItemModel item) {
    final cart = Provider.of<CartProvider>(context, listen: false);
    cart.removeItem(item.id);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.title} removed'),
          action: SnackBarAction(
            label: 'Undo',
            textColor: AppColors.accentGold,
            onPressed: () {
              cart.addToCart(
                item.productId,
                quantity: item.quantity,
                size: item.selectedSize,
                color: item.selectedColor,
                image: item.image,
                title: item.title,
                price: item.price,
              );
            },
          ),
        ),
      );
  }

  /// Swipes the line out of the bag and into the wishlist, with undo.
  void _handleSaveForLater(CartItemModel item) {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final wishlist = Provider.of<WishlistProvider>(context, listen: false);

    cart.removeItem(item.id);

    wishlist.toggleWishlist(
      ProductModel(
        id: item.productId,
        slug: item.slug ?? '',
        title: item.title,
        price: item.price,
        image: item.image,
        sizes: item.selectedSize != null ? [item.selectedSize!] : [],
        colors: item.selectedColor != null ? [item.selectedColor!] : [],
        stockQuantity: item.maxStock,
      ),
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.title} saved for later'),
          action: SnackBarAction(
            label: 'Undo',
            textColor: AppColors.accentGold,
            onPressed: () {
              wishlist.toggleWishlist(
                ProductModel(
                  id: item.productId,
                  slug: item.slug ?? '',
                  title: item.title,
                  price: item.price,
                  image: item.image,
                  sizes: item.selectedSize != null ? [item.selectedSize!] : [],
                  colors: item.selectedColor != null ? [item.selectedColor!] : [],
                  stockQuantity: item.maxStock,
                ),
              );
              cart.addToCart(
                item.productId,
                quantity: item.quantity,
                size: item.selectedSize,
                color: item.selectedColor,
                image: item.image,
                title: item.title,
                price: item.price,
              );
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final products = Provider.of<ProductProvider>(context);
    final items = cart.items;
    // The collection load is app-wide, so its failure is the app's only
    // record of being unable to reach the backend.
    final isOffline = products.errorMessage != null && !products.isLoading;

    return ScrollUnderScaffold(
      scaffoldKey: widget.scaffoldKey,
      backgroundColor: AppColors.linen,
      drawer: AppDrawer(onNavigateTab: widget.onNavigateTab),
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
              onRefresh: () => cart.fetchCart(),
              child: items.isEmpty
                  ? _buildEmptyState()
                  : SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.lg + NavBarClearance.of(context),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Free shipping progress, animated. Fed the threshold the bag charges
                          // against — recovered from the provider — so this
                          // strip can never say "add more" while the summary
                          // below already reads FREE.
                          FreeShippingProgress(
                            currentSubtotal: cart.subtotal,
                            threshold: freeShippingThresholdFor(cart) ??
                                cart.subtotal,
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // Items
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: items.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return CartItemTile(
                                item: item,
                                onQuantityChanged: (q) =>
                                    cart.updateQuantity(item.id, q),
                                onRemove: () => _handleRemove(item),
                                onSaveForLater: () => _handleSaveForLater(item),
                              );
                            },
                          ),

                          const SizedBox(height: AppSpacing.lg),
                          const StitchDivider(),
                          const SizedBox(height: AppSpacing.lg),
                          _buildPromoSection(cart),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: items.isEmpty ? null : _buildStickySummary(cart),
    );
  }

  // ---------------------------------------------------------------------------
  // Promo
  // ---------------------------------------------------------------------------

  Widget _buildPromoSection(CartProvider cart) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Have a promo code?', style: AppTypography.titleSmall.copyWith(fontSize: 14)),
          const SizedBox(height: AppSpacing.sm),
          if (cart.appliedPromo != null)
            Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: AppColors.success,
                  size: 18,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Code: ${cart.appliedPromo!.code}',
                    style: AppTypography.buttonSmall.copyWith(
                      color: AppColors.success,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => cart.removePromo(),
                  child: Text(
                    'Remove',
                    style: AppTypography.buttonSmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: TextField(
                      controller: _promoController,
                      textCapitalization: TextCapitalization.characters,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Enter code',
                        hintStyle: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textMuted,
                        ),
                        filled: true,
                        fillColor: AppColors.surface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          borderSide: BorderSide(
                            color: AppColors.link,
                            width: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                PrimaryButton(
                  text: 'Apply',
                  isExpanded: false,
                  height: 44,
                  isLoading: cart.isCheckingPromo,
                  onPressed: _applyCoupon,
                ),
              ],
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Sticky summary
  // ---------------------------------------------------------------------------

  Widget _buildStickySummary(CartProvider cart) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.borderLight)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            // The floating nav bar is painted over this screen when it is a
            // tab, so the Checkout button has to sit clear of it.
            AppSpacing.sm +
                (widget.hasFloatingNav
                    ? NavBarClearance.barHeight + NavBarClearance.barMargin
                    : 0),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Every line comes straight from the provider, stacked so
              // none of them get squeezed out of a single row.
              _buildSummaryRow(
                'Subtotal (${cart.itemCount})',
                CurrencyFormatter.format(cart.subtotal),
              ),
              if (cart.discount > 0)
                _buildSummaryRow(
                  'Discount',
                  '-${CurrencyFormatter.format(cart.discount)}',
                  valueColor: AppColors.success,
                ),
              _buildSummaryRow(
                'Shipping',
                // Only claim FREE when the provider says the order qualifies;
                // a zero fee for any other reason still shows as an amount.
                cart.qualifiesForFreeShipping
                    ? 'FREE'
                    : CurrencyFormatter.format(cart.shippingFee),
                valueColor:
                    cart.qualifiesForFreeShipping ? AppColors.success : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              const StitchDivider(),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Total', style: AppTypography.caption),
                      Text(
                        CurrencyFormatter.format(cart.grandTotal),
                        style: AppTypography.priceLarge,
                      ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: PrimaryButton(
                      text: 'Checkout',
                      onPressed: () {
                        Navigator.push(
                          context,
                          AppPageRoute(
                            builder: (_) => const CheckoutScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(fontSize: 11),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          value,
          style: AppTypography.buttonSmall.copyWith(
            fontSize: 12,
            color: valueColor ?? AppColors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Empty state
  // ---------------------------------------------------------------------------

  Widget _buildEmptyState() {
    final nav = widget.onNavigateTab;
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            illustration: const ToteBagEmpty(size: 120),
            title: 'Your bag is empty',
            message: 'Explore the collection and fill it with timeless pieces.',
            actionLabel: 'Explore collection',
            onAction: widget.onNavigateToShop,
            secondaryLabel: nav == null ? null : 'View your wishlist',
            onSecondary: nav == null ? null : () => nav(2),
          ),
        ),
        SliverToBoxAdapter(
          child: TrendingCarousel(
            title: 'You may like',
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


