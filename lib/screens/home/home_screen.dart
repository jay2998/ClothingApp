import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/navigation/app_page_route.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../widgets/common/almino_app_bar.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_logo.dart';
import '../../widgets/common/arch_image.dart';
import '../../widgets/common/drifting_carousel.dart';
import '../../widgets/common/ken_burns.dart';
import '../../widgets/common/light_sweep.dart';
import '../../widgets/common/nav_bar_clearance.dart';
import '../../widgets/common/offline_banner.dart';
import '../../widgets/common/pressable_scale.dart';
import '../../widgets/common/reveal.dart';
import '../../widgets/common/scroll_parallax.dart';
import '../../widgets/common/scroll_visibility.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/common/staggered_cell.dart';
import '../../widgets/common/stitch_divider.dart';
import '../../widgets/common/app_refresh_indicator.dart';
import '../../widgets/product/product_card.dart';
import '../../widgets/product/product_card_skeleton.dart';
import '../../widgets/navigation/app_drawer.dart';
import '../shop/product_detail_screen.dart';
import '../shop/search_screen.dart';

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

  /// Width of a tile in the departments rail — wider than the three-up row
  /// this replaces, so the rail always shows a sliver of the next tile and
  /// reads as something to keep browsing.
  static const double _deptTileWidth = 156;

  /// The hero's arch, capped rather than left to resolve on its own.
  ///
  /// `AppRadius.arch` is a 999 pill: on a phone it resolves to half the
  /// frame's width — the full doorway dome the design wants — but on a wide
  /// or tall frame it grows as tall as the frame itself, and at a large
  /// system text size the curve then sweeps down through the copy block and
  /// cuts its first letters away. The cap sits above the phone's own radius,
  /// so phones draw exactly the dome they always have, while wide frames and
  /// large text sizes keep the curve clear of the text.
  static const BorderRadius _heroArch = BorderRadius.vertical(
    top: Radius.circular(240),
  );

  /// How far the page scrolls before the top bar is fully condensed.
  static const double _condenseOver = 90;

  late final ScrollController _scrollController;
  final TextEditingController _searchController = TextEditingController();

  /// The page's scroll offset in logical pixels, published from the page's own
  /// scroll notifications. Everything drifts against it — the hero, the
  /// featured card, the lookbook — and it drives the pinned bar's condensation.
  final ValueNotifier<double> _scrollOffset = ValueNotifier<double>(0);

  /// 0 with the page at rest, 1 once [condenseOver] pixels have scrolled past.
  /// Drives the pinned bar's own condensation: a tighter wordmark, a denser scrim
  /// and a shadow that lifts the bar off the content moving under it.
  final ValueNotifier<double> _condense = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollOffset.dispose();
    _condense.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Publishes the page's scroll offset for the parallax and the top bar.
  ///
  /// Only the outermost vertical scroll counts, so a carousel inside the page
  /// never nudges the hero or fades the bar.
  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    final pixels = notification.metrics.pixels;
    // An overscroll pull is a refresh gesture, not a scroll: nothing drifts.
    if (pixels <= 0) return false;
    _scrollOffset.value = pixels;

    final condense = (pixels / _condenseOver).clamp(0.0, 1.0);
    if ((condense - _condense.value).abs() > 0.02) _condense.value = condense;
    return false;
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

  void _openProduct(
    BuildContext context,
    ProductModel product, {
    String? heroTag,
  }) {
    Navigator.push(
      context,
      AppPageRoute(
        builder: (_) => ProductDetailScreen(product: product, heroTag: heroTag),
      ),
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

  /// Opens the full-screen search from the header action. A term the shopper
  /// applies is handed to the shop tab, the same as a typed search.
  Future<void> _openSearch() async {
    final applied = await Navigator.of(context)
        .push<String>(AppPageRoute(builder: (_) => const SearchScreen()));
    if (applied == null || applied.isEmpty || !mounted) return;
    final productProvider = Provider.of<ProductProvider>(
      context,
      listen: false,
    );
    productProvider.setSearchQuery(applied);
    widget.onNavigateTab?.call(1);
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    // A load that failed and has not been retried yet. Only true when the
    // provider is not already fetching again.
    final hasLoadError =
        productProvider.errorMessage != null && !productProvider.isLoading;

    return Scaffold(
      key: widget.scaffoldKey,
      backgroundColor: AppColors.linen,
      drawer: AppDrawer(onNavigateTab: widget.onNavigateTab),
      // The page's scroll feed doubles as the visibility signal: everything
      // below — reveals, sweeps, the Ken Burns loops — waits for its element
      // to actually arrive on screen before it starts.
      body: ScrollVisibilityScope(
        pixels: _scrollOffset,
        child: AppRefreshIndicator(
          color: AppColors.terracotta,
          backgroundColor: AppColors.paper,
          onRefresh: _handleRefresh,
          // The page publishes its own offset, so the parallax and the top bar
          // never have to reach into the scrollable's position.
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScrollNotification,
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

                // Featured spotlight — the one piece the edit is built around.
                SliverToBoxAdapter(child: _buildFeatured(productProvider)),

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
                    heroTagSuffix: '-best',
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
                    heroTagSuffix: '-new',
                  ),
                ),

                // Lookbook
                SliverToBoxAdapter(child: _buildLookbook()),

                const SliverToBoxAdapter(
                  child: SizedBox(height: AppSpacing.lg),
                ),

                // Keeps the floating nav bar from covering the last row.
                SliverToBoxAdapter(
                  child: SizedBox(height: NavBarClearance.of(context)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Top bar — menu, wordmark, search. Pinned, so the delegate below carries the
  // status bar scrim.
  // ---------------------------------------------------------------------------

  Widget _buildTopBar() {
    // The bar is drawn by a sliver, not by Scaffold's `appBar:` slot, so the
    // status bar and notch are not reserved for us. The delegate's own top
    // inset is what keeps the row clear of the system clock. The menu, the
    // wordmark and the search action are the same pieces every other tab gets
    // from `AlminaAppBar`, so the header does not change from screen to screen.
    // The wishlist and bag are deliberately left to the bottom navigation
    // rather than repeated here.
    // A Row's Expanded only centres in the space left over between its
    // children, so the wordmark would sit off-centre between a menu button and a
    // lone action. Centring it across the whole bar — with the buttons laid on
    // top of that same bar — keeps it on the true centre line.
    //
    // The wordmark also condenses as the page scrolls: it tightens toward the
    // bar rather than sitting full-size over moving content.
    return ValueListenableBuilder<double>(
      valueListenable: _condense,
      builder: (context, t, _) {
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
              Positioned.fill(
                child: Center(
                  child: AnimatedContainer(
                    duration: AppMotion.base,
                    curve: AppMotion.enter,
                    child: AppLogo(
                      width: 104 - 16 * t,
                      showTagline: false,
                      alignment: Alignment.center,
                    ),
                  ),
                ),
              ),

              // Menu on the left, search on the right
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Builder(
                    builder: (scaffoldContext) => AppBarIconButton(
                      icon: Icons.menu_rounded,
                      iconSize: 20,
                      semanticLabel: 'Open menu',
                      onTap: () => Scaffold.of(scaffoldContext).openDrawer(),
                    ),
                  ),
                  AppBarIconButton(
                    icon: Icons.search_rounded,
                    semanticLabel: 'Search',
                    onTap: _openSearch,
                  ),
                ],
              ),
            ],
          ),
        );
      },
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
      child: _SearchPill(
        controller: _searchController,
        onSubmitted: _handleSearch,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Hero
  // ---------------------------------------------------------------------------

  Widget _buildHero() {
    final textScale = AppTextScale.factorOf(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      // The card settles into place on the way in, so the page opens with the
      // hero arriving rather than already there.
      child: Reveal(
        duration: AppMotion.slow,
        dy: 0,
        scale: 0.97,
        child: Container(
          constraints: BoxConstraints(
            minHeight: (_heroHeight * textScale).clamp(425.0, 520.0),
          ),
          child: ClipRRect(
            borderRadius: _heroArch,
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                // The photograph drifts up more slowly than the page and fades
                // as the hero leaves, and breathes on its own the rest of the
                // time.
                Positioned.fill(
                  child: ScrollParallax(
                    offset: _scrollOffset,
                    speed: 0.22,
                    fadeOver: 420,
                    child: KenBurns(
                      child: ArchImage(imageUrl: AppAssets.heroBanner),
                    ),
                  ),
                ),

                // Multi-stop cinematic gradient scrim for high-end boutique depth
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.45, 1.0],
                        colors: [
                          Colors.black.withValues(alpha: 0.25),
                          Colors.transparent,
                          AppColors.ink.withValues(alpha: 0.92),
                        ],
                      ),
                    ),
                  ),
                ),

                // A band of light crossing the frame once the copy has landed.
                Positioned.fill(
                  child: LightSweep(
                    color: AppColors.textLight,
                    spread: 0.28,
                    angle: 0.6,
                  ),
                ),

                // Floating Boutique Editorial Badge. The arch cuts the hero's
                // corners away — the top-left corner is not drawn until 98px
                // down — so the badge is set into the keystone of the doorway
                // rather than tucked into a corner it would be clipped out of.
                Positioned(
                  top: AppSpacing.lg,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Reveal(
                      delay: const Duration(milliseconds: 120),
                      duration: AppMotion.base,
                      dy: -16,
                      scale: 0.9,
                      child: _HeroBadge(
                        label: 'FEATURED EDITORIAL',
                        icon: Icons.auto_awesome_rounded,
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 180),
                      // The overline sets itself: its tracking tightens from
                      // wide to resting as it fades up.
                      Reveal(
                        delay: const Duration(milliseconds: 160),
                        duration: AppMotion.base,
                        dy: 10,
                        child: _TrackingText(
                          text: 'AUTUMN / WINTER 2026',
                          style: AppTypography.overline.copyWith(
                            color: AppColors.terracottaOnInk,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      // "Modern Silhouettes" — the accent word is italic and
                      // terracotta.
                      Reveal(
                        delay: const Duration(milliseconds: 240),
                        duration: AppMotion.slow,
                        dy: 16,
                        scale: 0.98,
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Modern ',
                                style: AppTypography.displaySmall.copyWith(
                                  color: AppColors.textLight,
                                  fontSize: 32,
                                  height: 1.12,
                                ),
                              ),
                              TextSpan(
                                text: 'Silhouettes',
                                style: AppTypography.displaySmallItalic
                                    .copyWith(
                                      color: AppColors.terracottaOnInk,
                                      fontSize: 32,
                                      height: 1.12,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Ink pill CTA with luxury shadow
                      Reveal(
                        delay: const Duration(milliseconds: 340),
                        duration: AppMotion.base,
                        dy: 14,
                        child: _PillCta(
                          label: 'Shop now',
                          onTap: widget.onNavigateToShop,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Featured spotlight
  // ---------------------------------------------------------------------------

  /// The one piece the edit is built around, given a full-width editorial card.
  ///
  /// Taps through to the piece itself, and drifts with the page exactly the way
  /// the hero does, so the two read as one opening spread.
  Widget _buildFeatured(ProductProvider productProvider) {
    final products = productProvider.bestSellers;
    // Nothing to spotlight. A failed load is reported by the sections below, so
    // in either case the gap simply closes up.
    if (products.isEmpty) return const SizedBox.shrink();
    final product = products.first;
    // The spotlight and the Best Sellers rail both show this piece, so the
    // spotlight flies under a tag of its own.
    final heroTag = '${productHeroTag(product)}-featured';

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Reveal(
              duration: AppMotion.base,
              dy: 12,
              child: SectionHeader(
                overline: 'FEATURED',
                overlineColor: AppColors.terracotta,
                title: 'The piece to know',
                actionLabel: 'View all',
                onAction: widget.onNavigateToShop,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Reveal(
              delay: const Duration(milliseconds: 120),
              duration: AppMotion.slow,
              dy: 24,
              scale: 0.97,
              child: _FeaturedCard(
                product: product,
                heroTag: heroTag,
                scrollOffset: _scrollOffset,
                onTap: () => _openProduct(context, product, heroTag: heroTag),
              ),
            ),
          ),
        ],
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Reveal(
              duration: AppMotion.base,
              dy: 12,
              child: const SectionHeader(
                overline: 'BROWSE',
                overlineColor: AppColors.terracotta,
                title: 'Shop by department',
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Full bleed: the rail runs edge to edge and drifts on its own, so
          // the tiles clipped by each edge read as "there is more to browse".
          // The drift parks itself off screen and in inactive tabs, hands the
          // rail over the moment the shopper drags, and never runs when they
          // have asked for reduced motion.
          DriftingCarousel(
            height:
                _thumbHeight +
                AppSpacing.xs +
                24 * AppTextScale.factorOf(context),
            itemWidth: _deptTileWidth,
            itemGap: AppSpacing.sm,
            itemCount: departments.length,
            itemBuilder: (context, index) {
              final department = departments[index];
              // Each tile rises into place in turn, then answers a tap with
              // the same press the rest of the app uses.
              return Reveal(
                delay: Duration(milliseconds: 80 * index),
                duration: AppMotion.slow,
                dy: 18,
                scale: 0.96,
                child: PressableScale(
                  scaleDown: 0.95,
                  onTap: () => _handleDepartmentTap(department.$1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: _deptTileWidth,
                        height: _thumbHeight,
                        decoration: BoxDecoration(
                          borderRadius: AppRadius.xxlRadius,
                          border: Border.all(
                            color: AppColors.border.withValues(alpha: 0.5),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.shadow.withValues(alpha: 0.15),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: AppRadius.xxlRadius,
                          child: ArchImage(
                            imageUrl: imageFor(department.$3),
                            width: _deptTileWidth,
                            height: _thumbHeight,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        department.$1,
                        style: AppTypography.titleSmall.copyWith(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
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

    /// Suffix this rail's hero tags carry, so the same piece can sit in the
    /// spotlight and in a rail below it without two live heroes sharing a tag.
    String heroTagSuffix = '',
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
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Reveal(
            duration: AppMotion.base,
            dy: 14,
            child: SectionHeader(
              overline: overline,
              overlineColor: AppColors.terracotta,
              title: title,
              actionLabel: actionLabel,
              onAction: widget.onNavigateToShop,
            ),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  itemCount: products.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final product = products[index];
                    // One hero tag per rail: the photograph flies into the
                    // gallery under the tag it was opened with.
                    final tag = '${productHeroTag(product)}$heroTagSuffix';
                    // Dealt in from the right, one card behind the last, and
                    // each settling down from a touch smaller than its frame.
                    return StaggeredCell(
                      index: index,
                      dx: 26,
                      dy: 6,
                      scale: 0.94,
                      duration: AppMotion.slow,
                      child: SizedBox(
                        width: _carouselItemWidth,
                        child: ProductCard(
                          product: product,
                          heroTag: tag,
                          onTap: () =>
                              _openProduct(context, product, heroTag: tag),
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
              Icon(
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
          // text size grows the card rather than overflowing it — but
          // anchored to the full width, since the banner is meant to run edge
          // to edge rather than stop where its copy happens to end.
          child: SizedBox(
            width: double.infinity,
            child: PressableScale(
              scaleDown: 0.98,
              onTap: widget.onNavigateToShop,
              child: ClipRRect(
                borderRadius: AppRadius.cardRadius,
                child: Stack(
                  children: [
                    // The photograph fills whatever height the copy needs, and
                    // trails the page as it goes.
                    Positioned.fill(
                      child: ScrollParallax(
                        offset: _scrollOffset,
                        speed: 0.16,
                        overscan: true,
                        child: ArchImage(
                          imageUrl: AppAssets.fallbackAboutImage,
                          borderRadius: AppRadius.cardRadius,
                        ),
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
                    Positioned.fill(
                      child: LightSweep(
                        delay: Duration(milliseconds: 900),
                        color: AppColors.textLight,
                        spread: 0.22,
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
                          Reveal(
                            duration: AppMotion.base,
                            dy: 10,
                            child: _TrackingText(
                              text: 'THE LOOKBOOK',
                              style: AppTypography.overline.copyWith(
                                color: AppColors.terracottaOnInk,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Reveal(
                            delay: const Duration(milliseconds: 70),
                            duration: AppMotion.slow,
                            dy: 14,
                            child: Text(
                              'The season,\nstyled slowly',
                              style: AppTypography.displaySmall.copyWith(
                                color: AppColors.textLight,
                                fontSize: 24,
                                height: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Reveal(
                            delay: const Duration(milliseconds: 150),
                            duration: AppMotion.base,
                            dy: 10,
                            child: Text(
                              'A considered edit of layers, knits and outerwear.',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textLight.withValues(alpha: 0.8),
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

    return AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.enter,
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
        // A 1px hairline in place of the old lifted shadow. It fades in the
        // moment anything slides underneath the bar and stays transparent at
        // rest, so an idle page reads as one continuous surface.
        border: Border(
          bottom: BorderSide(
            color: AppColors.border.withValues(alpha: overlapsContent ? 1 : 0),
          ),
        ),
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

/// The search field under the pinned bar.
///
/// Focusing it warms the hairline and lifts the field a hair, so typing reads as
/// an act rather than a box that happened to be there.
class _SearchPill extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;

  const _SearchPill({required this.controller, required this.onSubmitted});

  @override
  State<_SearchPill> createState() => _SearchPillState();
}

class _SearchPillState extends State<_SearchPill> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChanged);
  }

  void _handleFocusChanged() {
    if (!mounted) return;
    setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = AppTextScale.factorOf(context).clamp(1.0, 1.3);

    return AnimatedSlide(
      duration: AppMotion.fast,
      curve: AppMotion.enter,
      offset: Offset(0, _focused ? -0.02 : 0),
      child: AnimatedContainer(
        duration: AppMotion.fast,
        curve: AppMotion.enter,
        height: 46 * scale,
        decoration: BoxDecoration(
          borderRadius: AppRadius.pillRadius,
          boxShadow: [
            if (_focused)
              BoxShadow(
                color: AppColors.terracotta.withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: TextField(
          controller: widget.controller,
          focusNode: _focusNode,
          textInputAction: TextInputAction.search,
          onSubmitted: widget.onSubmitted,
          style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Search Almina',
            hintStyle: AppTypography.bodyMedium.copyWith(
              color: AppColors.textMuted,
            ),
            prefixIcon: Icon(
              Icons.search,
              size: 20,
              color: AppColors.textMuted,
            ),
            filled: true,
            fillColor: AppColors.paper,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            border: OutlineInputBorder(
              borderRadius: AppRadius.pillRadius,
              borderSide: BorderSide(color: AppColors.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.pillRadius,
              borderSide: BorderSide(
                color: _focused ? AppColors.terracotta : AppColors.line,
                width: _focused ? 1.4 : 1,
              ),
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
}

/// The paper pill badge that floats on the hero.
class _HeroBadge extends StatelessWidget {
  final String label;
  final IconData icon;

  const _HeroBadge({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.paper.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.terracotta.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.terracotta),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTypography.badge.copyWith(
              color: AppColors.textPrimary,
              fontSize: 10,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// An ink pill action, with the arrow nudging on to say there is somewhere to
/// go. Shared by the hero and the featured card.
class _PillCta extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PillCta({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.ink,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      elevation: 4,
      shadowColor: AppColors.terracotta.withValues(alpha: 0.4),
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.terracotta.withValues(alpha: 0.45),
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
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.button.copyWith(color: AppColors.textLight),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              _Nudge(
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small endless sideways nudge — the cue on a call to action.
class _Nudge extends StatefulWidget {
  final Widget child;

  /// Distance travelled, and the time for one leg of the loop.
  static const double distance = 3;
  static const Duration _duration = Duration(milliseconds: 1200);

  const _Nudge({required this.child});

  @override
  State<_Nudge> createState() => _NudgeState();
}

class _NudgeState extends State<_Nudge> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _Nudge._duration,
  );

  /// Set once the loop has been considered, so a later dependency change never
  /// restarts it.
  bool _looping = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduced motion: the arrow stays put. It is a cue, not information. Read
    // here rather than in initState, where the MediaQuery is not yet available
    // to depend on.
    if (_looping) return;
    _looping = true;
    if (!AppMotion.isReduced(context)) _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => Transform.translate(
        offset: Offset(
          _Nudge.distance * Curves.easeInOutSine.transform(_controller.value),
          0,
        ),
        child: child,
      ),
    );
  }
}

/// An overline that sets itself: its tracking tightens from wide to resting as
/// the text fades up, the way a caption is set on a printed page.
class _TrackingText extends StatefulWidget {
  final String text;
  final TextStyle style;

  /// How far wider the tracking starts before it settles.
  static const double settle = 2.2;

  const _TrackingText({required this.text, required this.style});

  @override
  State<_TrackingText> createState() => _TrackingTextState();
}

class _TrackingTextState extends State<_TrackingText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  /// Set once the reveal has been started, so a later dependency change never
  /// restarts it.
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (AppMotion.isReduced(context)) {
      _controller.value = 1;
      return;
    }
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resting = widget.style.letterSpacing ?? 0;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeOutCubic.transform(_controller.value);
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Text(
            widget.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: widget.style.copyWith(
              letterSpacing: resting + _TrackingText.settle * (1 - t),
            ),
          ),
        );
      },
    );
  }
}

/// The featured spotlight: an arch-topped photograph with the copy set over its
/// lower half, drifting with the page the way the hero does.
class _FeaturedCard extends StatelessWidget {
  /// The spotlight's arch, capped rather than fully rounded.
  ///
  /// `AppRadius.arch` is a pill across the top, which on a card this wide
  /// resolves to a curve as tall as the card itself: its left edge sweeps
  /// through the copy block and cuts the overline's first letters away. A
  /// fixed radius keeps the doorway shape while holding the curve clear of
  /// the text at every system text size.
  static const BorderRadius _arch = BorderRadius.vertical(
    top: Radius.circular(180),
  );

  final ProductModel product;

  /// The tag this card's photograph flies under; must be the tag the detail
  /// screen is opened with, or the flight has nothing to match.
  final String heroTag;

  /// The page's scroll offset, for the drift.
  final ValueNotifier<double> scrollOffset;
  final VoidCallback onTap;

  const _FeaturedCard({
    required this.product,
    required this.heroTag,
    required this.scrollOffset,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textScale = AppTextScale.factorOf(context);

    return Semantics(
      button: true,
      label: '${product.title}, ${CurrencyFormatter.format(product.price)}',
      child: PressableScale(
        scaleDown: 0.97,
        onTap: onTap,
        child: ClipRRect(
          borderRadius: _arch,
          child: Container(
            // The spotlight runs the full width of the page, the way the hero
            // above it does — sized to its own copy it would stop short half
            // way across a wide screen.
            width: double.infinity,
            height: (340 * textScale).clamp(330.0, 410.0),
            decoration: BoxDecoration(
              color: AppColors.paperDeep,
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.4),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow.withValues(alpha: 0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned.fill(
                  // The whole frame is the flight: the photograph — parallax,
                  // breath and arch together — lifts out of the card and lands
                  // in the detail gallery, and back again on pop.
                  child: Hero(
                    tag: heroTag,
                    child: ScrollParallax(
                      offset: scrollOffset,
                      speed: 0.14,
                      // No fade: the card sits below the hero, so a page-based
                      // fade would wash the photograph out long before the card
                      // ever reached the middle of the screen.
                      overscan: true,
                      child: KenBurns(
                        from: 1.02,
                        to: 1.12,
                        drift: const Offset(0, -6),
                        child: ArchImage(
                          imageUrl: product.mainImage,
                          borderRadius: _arch,
                        ),
                      ),
                    ),
                  ),
                ),

                // Scrim, so the copy always has something to sit on. The
                // bottom half carries the whole copy block, so it darkens
                // early: a pale overline over a bright photograph would
                // otherwise read as paper on paper.
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.34, 1.0],
                        colors: [
                          Colors.transparent,
                          AppColors.ink.withValues(alpha: 0.72),
                          AppColors.ink.withValues(alpha: 0.95),
                        ],
                      ),
                    ),
                  ),
                ),

                Positioned.fill(
                  child: LightSweep(
                    delay: Duration(milliseconds: 700),
                    color: AppColors.textLight,
                    spread: 0.3,
                  ),
                ),

                // The arch also cuts the featured card's own corners away, so
                // the price travels with the copy at the bottom rather than
                // floating into a corner it would be clipped out of.
                Positioned(
                  // Pinned across the base of the card, so the copy starts on
                  // the hero's own gutter instead of riding a block centred on
                  // the width of its own text.
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Reveal(
                          delay: const Duration(milliseconds: 160),
                          duration: AppMotion.base,
                          dy: 10,
                          child: _TrackingText(
                            text: 'FEATURED SELECTION',
                            style: AppTypography.overline.copyWith(
                              color: AppColors.terracottaOnInk,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Reveal(
                          delay: const Duration(milliseconds: 180),
                          duration: AppMotion.base,
                          dy: 10,
                          child: _FeaturedPriceTag(product: product),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Reveal(
                          delay: const Duration(milliseconds: 240),
                          duration: AppMotion.slow,
                          dy: 16,
                          child: Text(
                            product.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.displaySmall.copyWith(
                              color: AppColors.textLight,
                              fontSize: 25,
                              height: 1.16,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Reveal(
                          delay: const Duration(milliseconds: 320),
                          duration: AppMotion.base,
                          dy: 12,
                          child: _PillCta(label: 'View piece', onTap: onTap),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The featured piece's price, on a paper tag over the photograph.
class _FeaturedPriceTag extends StatelessWidget {
  final ProductModel product;

  const _FeaturedPriceTag({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.paper.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.terracotta.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            CurrencyFormatter.format(product.price),
            style: AppTypography.price.copyWith(fontSize: 14),
          ),
          if (product.hasDiscount) ...[
            const SizedBox(width: AppSpacing.xs),
            Text(
              CurrencyFormatter.format(product.originalPrice),
              style: AppTypography.priceOriginal.copyWith(fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }
}


