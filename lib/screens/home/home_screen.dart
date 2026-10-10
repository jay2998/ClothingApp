import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/common/almino_app_bar.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_logo.dart';
import '../../widgets/common/arch_image.dart';
import '../../widgets/common/nav_bar_clearance.dart';
import '../../widgets/common/offline_banner.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/common/staggered_cell.dart';
import '../../widgets/common/stitch_divider.dart';
import '../../widgets/product/product_card.dart';
import '../../widgets/product/product_card_skeleton.dart';
import '../../widgets/navigation/app_drawer.dart';
import '../shop/product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onNavigateToShop;
  final Function(int)? onNavigateTab;
  final bool isActive;

  /// Lets the host observe this screen's drawer so it can layer its floating
  /// nav bar behind it. Only the visible tab should pass a key.
  final GlobalKey<ScaffoldState>? scaffoldKey;

  const HomeScreen({
    super.key,
    required this.onNavigateToShop,
    this.onNavigateTab,
    this.isActive = true,
    this.scaffoldKey,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _heroHeight = 430;
  static const double _lookbookHeight = 200;
  static const double _carouselItemWidth = 172;
  static const double _thumbHeight = 150;

  late final ScrollController _scrollController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    final productProvider = Provider.of<ProductProvider>(
      context,
      listen: false,
    );
    await Future.wait([
      productProvider.loadProducts(),
      productProvider.loadCategories(),
    ]);
  }

  void _openProduct(BuildContext context, ProductModel product) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)),
    );
  }

  /// Mirrors the drawer's department tiles: set the department, then hand off
  /// to the shop tab.
  void _handleDepartmentTap(String department) {
    final productProvider = Provider.of<ProductProvider>(
      context,
      listen: false,
    );
    productProvider.setSelectedDepartment(department);
    widget.onNavigateTab?.call(1);
  }

  /// Runs the typed search on the shop tab.
  void _handleSearch(String value) {
    final productProvider = Provider.of<ProductProvider>(
      context,
      listen: false,
    );
    productProvider.setSearchQuery(value.trim());
    widget.onNavigateTab?.call(1);
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    // A load that failed and has not been retried yet. Only true when the
    // provider is not already fetching again.
    final hasLoadError = productProvider.errorMessage != null &&
        !productProvider.isLoading;

    return Scaffold(
      key: widget.scaffoldKey,
      backgroundColor: AppColors.linen,
      drawer: AppDrawer(onNavigateTab: widget.onNavigateTab),
      body: RefreshIndicator(
        color: AppColors.terracotta,
        backgroundColor: AppColors.paper,
        onRefresh: _handleRefresh,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // The top bar rides along with the scroll instead of leaving with
            // the first flick, so the menu, wordmark and bag are always in
            // reach.
            SliverPersistentHeader(
              pinned: true,
              delegate: _HomeTopBarDelegate(
                statusBarInset: MediaQuery.paddingOf(context).top,
                child: _buildTopBar(),
              ),
            ),

            // Search sits just under the pinned bar and scrolls away.
            SliverToBoxAdapter(child: _buildSearchPill()),

            // Offline strip. Driven by the product load's own failure state —
            // there is no connectivity plugin behind it.
            SliverToBoxAdapter(
              child: OfflineBanner(
                visible: hasLoadError,
                isRetrying: productProvider.isLoading,
                onRetry: _handleRefresh,
              ),
            ),

            // Hero
            SliverToBoxAdapter(child: _buildHero()),

            // Departments
            SliverToBoxAdapter(child: _buildDepartments()),

            // Best Sellers
            SliverToBoxAdapter(
              child: _buildProductSection(
                overline: 'CURATED ESSENTIALS',
                title: 'Best Sellers',
                actionLabel: 'View all',
                products: productProvider.bestSellers,
                isLoading: productProvider.isLoading,
                hasError: hasLoadError,
                onRetry: _handleRefresh,
              ),
            ),

            // New in
            SliverToBoxAdapter(
              child: _buildProductSection(
                title: 'New in',
                actionLabel: 'See all',
                products: productProvider.newArrivals,
                isLoading: productProvider.isLoading,
                hasError: hasLoadError,
                onRetry: _handleRefresh,
              ),
            ),

            // Lookbook
            SliverToBoxAdapter(child: _buildLookbook()),

            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),

            // Keeps the floating nav bar from covering the last row.
            SliverToBoxAdapter(
              child: SizedBox(height: NavBarClearance.of(context)),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Top bar — menu, wordmark, wishlist, bag. Pinned, so the delegate below
  // carries the status bar scrim.
  // ---------------------------------------------------------------------------

  Widget _buildTopBar() {
    final cart = Provider.of<CartProvider>(context);
    final wishlist = Provider.of<WishlistProvider>(context);

    // The bar is drawn by a sliver, not by Scaffold's `appBar:` slot, so the
    // status bar and notch are not reserved for us. The delegate's own top
    // inset is what keeps the row clear of the system clock. The menu, the
    // wordmark and the two action buttons are the same pieces every other tab
    // gets from `AlminaAppBar`, so the header does not change from screen to
    // screen.
    // A Row's Expanded only centres in the space left over between its
    // children, so with a single menu button on the left and two actions on
    // the right the wordmark sits ~21px left of the middle of the screen.
    // Centring it across the whole bar — with the buttons laid on top of that
    // same bar — keeps it on the true centre line.
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.xs,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // ALMINA wordmark, centred on the full width of the bar
          const Positioned.fill(
            child: Center(
              child: AppLogo(width: 104, showTagline: false),
            ),
          ),

          // Menu, and the wishlist and bag with their counts
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Menu
              Builder(
                builder: (scaffoldContext) => AppBarIconButton(
                  icon: Icons.menu_rounded,
                  iconSize: 20,
                  semanticLabel: 'Open menu',
                  onTap: () => Scaffold.of(scaffoldContext).openDrawer(),
                ),
              ),

              // Wishlist and bag, with their counts on the icon corners
              Row(
                children: [
                  AppBarIconButton(
                    icon: Icons.favorite_border_rounded,
                    semanticLabel: wishlist.itemCount > 0
                        ? 'Wishlist, ${wishlist.itemCount} items'
                        : 'Wishlist',
                    count: wishlist.itemCount,
                    badgeColor: AppColors.terracotta,
                    onTap: () => widget.onNavigateTab?.call(2),
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  AppBarIconButton(
                    icon: Icons.shopping_bag_outlined,
                    semanticLabel: cart.itemCount > 0
                        ? 'Bag, ${cart.itemCount} items'
                        : 'Bag',
                    count: cart.itemCount,
                    badgeColor: AppColors.primary,
                    onTap: () => widget.onNavigateTab?.call(3),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Search pill
  // ---------------------------------------------------------------------------

  Widget _buildSearchPill() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: SizedBox(
        height: 46 * AppTextScale.factorOf(context).clamp(1.0, 1.3),
        child: TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,
          onSubmitted: _handleSearch,
          style: AppTypography.bodyMedium.copyWith(color: AppColors.ink),
          decoration: InputDecoration(
            hintText: 'Search Almina',
            hintStyle: AppTypography.bodyMedium.copyWith(
              color: AppColors.textMuted,
            ),
            prefixIcon: const Icon(
              Icons.search,
              size: 20,
              color: AppColors.textMuted,
            ),
            filled: true,
            fillColor: AppColors.paper,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            border: const OutlineInputBorder(
              borderRadius: AppRadius.pillRadius,
              borderSide: BorderSide(color: AppColors.line),
            ),
            enabledBorder: const OutlineInputBorder(
              borderRadius: AppRadius.pillRadius,
              borderSide: BorderSide(color: AppColors.line),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: AppRadius.pillRadius,
              borderSide: BorderSide(color: AppColors.terracotta, width: 1.4),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Hero
  // ---------------------------------------------------------------------------

  Widget _buildHero() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: SizedBox(
        height: _heroHeight * AppTextScale.factorOf(context),
        child: ClipRRect(
          borderRadius: AppRadius.arch,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ArchImage(imageUrl: AppAssets.fallbackHeroImage),

              // Scrim so the serif headline reads over any frame
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.3, 1],
                    colors: [
                      Colors.transparent,
                      AppColors.ink.withValues(alpha: 0.82),
                    ],
                  ),
                ),
              ),

              Positioned(
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                bottom: AppSpacing.lg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'AUTUMN / WINTER 2026',
                      style: AppTypography.overline.copyWith(
                        color: AppColors.terracottaOnInk,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    // "Modern Silhouettes" — the accent word is italic and
                    // terracotta.
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Modern ',
                            style: AppTypography.displaySmall.copyWith(
                              color: AppColors.paper,
                              fontSize: 32,
                              height: 1.12,
                            ),
                          ),
                          TextSpan(
                            text: 'Silhouettes',
                            style: AppTypography.displaySmallItalic.copyWith(
                              color: AppColors.terracottaOnInk,
                              fontSize: 32,
                              height: 1.12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Ink pill CTA. The fill lives on the Material so the
                    // InkWell's splash is clipped to the pill instead of
                    // painting a dark circle over it.
                    Material(
                      color: AppColors.ink,
                      shape: const StadiumBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: widget.onNavigateToShop,
                        splashColor: AppColors.terracotta.withValues(
                          alpha: 0.45,
                        ),
                        highlightColor: Colors.transparent,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: 14,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  'Shop now',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.button.copyWith(
                                    color: AppColors.paper,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 16,
                                color: AppColors.paper,
                              ),
                            ],
                          ),
                        ),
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
  }

  // ---------------------------------------------------------------------------
  // Departments
  // ---------------------------------------------------------------------------

  Widget _buildDepartments() {
    const departments = <(String, String, String)>[
      ('Women', "Women's Collection", 'women'),
      ('Men', "Men's Collection", 'men'),
      ('Kids', "Kids' Collection", 'kids'),
    ];

    String imageFor(String key) {
      switch (key) {
        case 'women':
          return AppAssets.womenHeroImage;
        case 'men':
          return AppAssets.menHeroImage;
        case 'kids':
          return AppAssets.kidsHeroImage;
        default:
          return AppAssets.fallbackHeroImage;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: SectionHeader(
              overline: 'BROWSE',
              overlineColor: AppColors.terracotta,
              title: 'Shop by department',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (label, _, key) in departments) ...[
                  if (label != departments.first.$1) const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _handleDepartmentTap(label),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ArchImage(
                            imageUrl: imageFor(key),
                            width: double.infinity,
                            height: _thumbHeight,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            label,
                            style: AppTypography.titleSmall.copyWith(
                              fontSize: 13,
                              color: AppColors.ink,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Product carousels
  // ---------------------------------------------------------------------------

  Widget _buildProductSection({
    required String title,
    required List<ProductModel> products,
    required bool isLoading,
    String? overline,
    String? actionLabel,
    bool hasError = false,
    Future<void> Function()? onRetry,
  }) {
    // Nothing to show and nothing loading: either the load failed, in which
    // case the section says so and offers a retry, or there is genuinely
    // nothing to feature and the section is dropped.
    if (!isLoading && products.isEmpty) {
      if (!hasError || onRetry == null) return const SizedBox.shrink();
      return _buildFailedSection(
        overline: overline,
        title: title,
        isRetrying: false,
        onRetry: onRetry,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 32, 16, 14),
          child: SectionHeader(
            overline: overline,
            overlineColor: AppColors.terracotta,
            title: title,
            actionLabel: actionLabel,
            onAction: widget.onNavigateToShop,
          ),
        ),
        SizedBox(
          // Derived from the card's real height so it never clips.
          height: ProductCardMetrics.cardHeight(
            cellWidth: _carouselItemWidth,
            textScale: AppTextScale.factorOf(context),
          ),
          child: isLoading
              ? _buildSkeletonCarousel()
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: products.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return StaggeredCell(
                      index: index,
                      child: SizedBox(
                        width: _carouselItemWidth,
                        child: ProductCard(
                          product: product,
                          onTap: () => _openProduct(context, product),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  /// A section that could not be loaded: its heading stays, so the page keeps
  /// its shape, and the gap carries the reason and a retry.
  Widget _buildFailedSection({
    String? overline,
    required String title,
    required bool isRetrying,
    required Future<void> Function() onRetry,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 32, 16, 14),
          child: SectionHeader(
            overline: overline,
            overlineColor: AppColors.terracotta,
            title: title,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, AppSpacing.sm),
          child: Row(
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 16,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Could not load this section.',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textMuted,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              SecondaryButton(
                text: 'Retry',
                height: 40,
                isExpanded: false,
                isLoading: isRetrying,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSkeletonCarousel() {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 4,
      separatorBuilder: (context, index) => const SizedBox(width: 14),
      itemBuilder: (context, index) => const SizedBox(
        width: _carouselItemWidth,
        child: ProductCardSkeleton(),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Lookbook
  // ---------------------------------------------------------------------------

  Widget _buildLookbook() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.lg,
          ),
          child: StitchDivider(),
        ),
        // Full bleed: the banner runs edge to edge, so it carries the only
        // photograph on the page that is not inset by a gutter.
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: _lookbookHeight * AppTextScale.factorOf(context),
          ),
          // Sized to its own copy, so a longer headline or a larger system
          // text size grows the card rather than overflowing it.
          child: ClipRRect(
            borderRadius: AppRadius.cardRadius,
            child: Stack(
              children: [
                // The photograph fills whatever height the copy needs.
                Positioned.fill(
                  child: ArchImage(
                    imageUrl: AppAssets.fallbackAboutImage,
                    borderRadius: AppRadius.cardRadius,
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          AppColors.ink.withValues(alpha: 0.78),
                          AppColors.ink.withValues(alpha: 0.15),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  // The banner runs edge to edge, but its copy starts on the
                  // same gutter as the hero, departments and sections above.
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'THE LOOKBOOK',
                        style: AppTypography.overline.copyWith(
                          color: AppColors.terracottaOnInk,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'The season,\nstyled slowly',
                        style: AppTypography.displaySmall.copyWith(
                          color: AppColors.paper,
                          fontSize: 24,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'A considered edit of layers, knits and outerwear.',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.paper.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The pinned top bar: menu, wordmark and bag, plus the status bar scrim.
///
/// It is pinned rather than scrolled away so the way back to the menu and the
/// bag never disappears with the first flick. Because it stays put, the band
/// behind the system clock gets its own solid scrim — without it a full-bleed
/// photo scrolling underneath would swallow the clock and battery icons.
class _HomeTopBarDelegate extends SliverPersistentHeaderDelegate {
  /// Height of the system status bar on this device, reserved above the row.
  final double statusBarInset;

  /// The menu / wordmark / bag row.
  final Widget child;

  _HomeTopBarDelegate({required this.statusBarInset, required this.child});

  /// Vertical padding above and below the row itself.
  static const double _barPadding = 8;

  /// The bar has a fixed height, so its text stops growing well before the
  /// system size does.
  static const double _maxTextScale = 1.3;

  @override
  double get minExtent => statusBarInset + _barPadding * 2 + 40;

  @override
  double get maxExtent => minExtent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    // The bar fades in as it leaves its resting place: at rest the hero sits
    // directly beneath it, once scrolled something is always sliding under.
    final settled = (shrinkOffset / 28).clamp(0.0, 1.0);
    // Fraction of the bar given over to the status band, so the scrim always
    // covers the clock no matter how tall the row is.
    final scrimFraction = statusBarInset <= 0
        ? 0.5
        : (statusBarInset / maxExtent).clamp(0.1, 0.9);

    return DecoratedBox(
      decoration: BoxDecoration(
        // Solid behind the status bar, easing to a soft linen wash over the
        // row, then opaque again once the page has settled.
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, scrimFraction],
          colors: [
            AppColors.linen,
            AppColors.linen.withValues(alpha: 0.72 + 0.28 * settled),
          ],
        ),
        boxShadow: overlapsContent
            ? [
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: MediaQuery.withClampedTextScaling(
        minScaleFactor: 1.0,
        maxScaleFactor: _maxTextScale,
        child: Padding(
          padding: EdgeInsets.only(top: statusBarInset),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: _barPadding),
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_HomeTopBarDelegate oldDelegate) {
    return oldDelegate.statusBarInset != statusBarInset ||
        oldDelegate.child != child;
  }
}
