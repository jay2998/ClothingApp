import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/data/clothing_data.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../widgets/product/product_card.dart';
import '../../widgets/product/product_card_skeleton.dart';
import '../../widgets/common/almino_app_bar.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_chip.dart';
import '../../widgets/common/arch_image.dart';
import '../../widgets/common/nav_bar_clearance.dart';
import '../../widgets/common/scroll_visibility.dart';
import '../../widgets/common/segmented_control.dart';
import '../../widgets/common/staggered_cell.dart';
import '../../widgets/common/trending_carousel.dart';
import '../../widgets/navigation/app_drawer.dart';
import 'product_detail_screen.dart';
import 'search_screen.dart';

class ShopScreen extends StatefulWidget {
  final Function(int)? onNavigateTab;
  final bool isActive;

  /// Lets the host observe this screen's drawer so it can layer its floating
  /// nav bar behind it. Only the visible tab should pass a key.
  final GlobalKey<ScaffoldState>? scaffoldKey;

  const ShopScreen({
    super.key,
    this.onNavigateTab,
    this.isActive = true,
    this.scaffoldKey,
  });

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  static const List<String> _departments = ['All', 'Men', 'Women', 'Kids'];

  /// Gap between the two columns of the grid.
  static const double _gridGap = 14;

  /// Gap between grid rows.
  static const double _rowGap = 22;

  late final ScrollController _scrollController;
  final TextEditingController _searchController = TextEditingController();

  /// The page's scroll offset, published for scroll-triggered reveals: cells
  /// below the fold deal themselves in as the shopper scrolls to them.
  final ValueNotifier<double> _scrollPixels = ValueNotifier<double>(0);

  /// The term currently applied to the provider. Owned by the full-screen
  /// search, mirrored here so the field can show it.
  String _searchText = '';

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollPixels.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    _scrollPixels.value = _scrollController.position.pixels;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 250) {
      final productProvider = Provider.of<ProductProvider>(
        context,
        listen: false,
      );
      if (productProvider.canLoadMore && !productProvider.isLoadingMore) {
        productProvider.loadMore();
      }
    }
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

  // ---------------------------------------------------------------------------
  // Search
  // ---------------------------------------------------------------------------

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchText = '');
    final productProvider = Provider.of<ProductProvider>(
      context,
      listen: false,
    );
    productProvider.setSearchQuery('');
  }

  /// Opens the full-screen search. The term comes back already applied to the
  /// provider, so the list behind this screen is filtered by the time the route
  /// closes.
  Future<void> _openSearch() async {
    FocusScope.of(context).unfocus();
    final applied = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => SearchScreen(initialQuery: _searchText),
      ),
    );
    if (applied == null || !mounted) return;

    _searchController
      ..text = applied
      ..selection = TextSelection.collapsed(offset: applied.length);
    setState(() => _searchText = applied);
  }

  // ---------------------------------------------------------------------------
  // Bottom sheets
  // ---------------------------------------------------------------------------

  /// Sorts on Apply. Reset restores the default sort straight away.
  void _showSortSheet(ProductProvider provider) {
    var staged = provider.selectedSort;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSheetTitle('Sort collection'),
                const SizedBox(height: AppSpacing.md),
                ...SortOption.values.map(
                  (option) => _buildSheetOption(
                    label: option.label,
                    isSelected: staged == option,
                    onTap: () => setSheetState(() => staged = option),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _buildSheetActions(
                  onReset: () {
                    provider.setSelectedSort(SortOption.featured);
                    Navigator.pop(ctx);
                  },
                  onApply: () {
                    provider.setSelectedSort(staged);
                    Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Department + category. Everything is staged until Apply; Reset restores
  /// the defaults on the spot.
  void _showFilterSheet(ProductProvider provider) {
    var stagedDepartment = provider.selectedDepartment;
    var stagedCategory = provider.selectedCategory;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSheetTitle('Filter collection'),
                  const SizedBox(height: AppSpacing.lg),

                  Text('DEPARTMENT', style: AppTypography.overline),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: _departments.map((dept) {
                      return AppChip(
                        label: dept,
                        isSelected: stagedDepartment == dept,
                        onTap: () =>
                            setSheetState(() => stagedDepartment = dept),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  if (ClothingData.categories.isNotEmpty) ...[
                    Text('CATEGORY', style: AppTypography.overline),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: ClothingData.categories.map((cat) {
                        final isSelected = stagedCategory == cat.name;
                        return AppChip(
                          label: cat.name,
                          isSelected: isSelected,
                          onTap: () => setSheetState(
                            () => stagedCategory = isSelected
                                ? 'All Products'
                                : cat.name,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  _buildSheetActions(
                    onReset: () {
                      provider.setSelectedDepartment('All');
                      provider.setSelectedCategory('All Products');
                      Navigator.pop(ctx);
                    },
                    onApply: () {
                      provider.setSelectedDepartment(stagedDepartment);
                      provider.setSelectedCategory(stagedCategory);
                      Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSheetTitle(String title) {
    return Text(title, style: AppTypography.titleMedium);
  }

  Widget _buildSheetOption({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.small,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodyLarge.copyWith(
                  fontSize: 15,
                  color: isSelected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_rounded,
                color: AppColors.primary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSheetActions({
    required VoidCallback onReset,
    required VoidCallback onApply,
  }) {
    return Row(
      children: [
        Expanded(
          child: SecondaryButton(text: 'Reset', height: 48, onPressed: onReset),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: PrimaryButton(text: 'Apply', height: 48, onPressed: onApply),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final products = productProvider.paginatedProducts;
    final matchCount = productProvider.filteredProducts.length;

    final hasError =
        productProvider.errorMessage != null &&
        !productProvider.isLoading &&
        products.isEmpty;

    return ScrollUnderScaffold(
      scaffoldKey: widget.scaffoldKey,
      backgroundColor: AppColors.linen,
      drawer: AppDrawer(onNavigateTab: widget.onNavigateTab),
      appBar: (scrollUnder) => AlminaAppBar(
        showLogo: true,
        showDrawerButton: true,
        showSearchButton: true,
        onSearch: _openSearch,
        scrollUnder: scrollUnder,
      ),
      // A fixed header above the scroll view, rather than a pinned sliver.
      // A pinned SliverPersistentHeader asserts whenever the remaining paint
      // extent drops below its minExtent, which happens on short result sets.
      // The scope below publishes the scroll feed so grid cells reveal as the
      // shopper reaches them.
      body: ScrollVisibilityScope(
        pixels: _scrollPixels,
        child: Column(
          children: [
            _buildStickyTop(productProvider),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.accentGold,
                backgroundColor: AppColors.linen,
                onRefresh: _handleRefresh,
                child: CustomScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // Result count + Sort / Filter
                    SliverToBoxAdapter(
                      child: _buildToolbar(productProvider, matchCount),
                    ),

                    // Content
                    if (productProvider.isLoading)
                      _buildSkeletonGrid()
                    else if (hasError) ...[
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _buildErrorState(productProvider),
                      ),
                      SliverToBoxAdapter(
                        child: SizedBox(height: NavBarClearance.of(context)),
                      ),
                    ] else if (products.isEmpty) ...[
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _buildEmptyState(productProvider),
                      ),
                      // Best sellers from the same loaded list the shop is
                      // showing, so a filter that matches nothing still leads
                      // somewhere.
                      SliverToBoxAdapter(
                        child: TrendingCarousel(onOpen: _openTrending),
                      ),
                      SliverToBoxAdapter(
                        child: SizedBox(height: NavBarClearance.of(context)),
                      ),
                    ] else
                      _buildProductGrid(products),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Sticky top
  // ---------------------------------------------------------------------------

  double _searchHeight(double scale) => 46 * scale;

  double _chipRowHeight(double scale) => 36 * scale;

  double _segmentHeight(double scale) => 40 * scale;

  Widget _buildStickyTop(ProductProvider provider) {
    final scale = AppTextScale.factorOf(context);

    return Container(
      color: AppColors.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              0,
            ),
            child: SizedBox(
              height: _searchHeight(scale),
              // Opens the full-screen search rather than filtering as you
              // type: recent terms and category chips need the whole page.
              child: TextField(
                controller: _searchController,
                readOnly: true,
                showCursor: false,
                onTap: _openSearch,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Search Almina',
                  hintStyle: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textMuted,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                  suffixIcon: _searchText.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close, size: 18),
                          color: AppColors.textMuted,
                          onPressed: _clearSearch,
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.surface,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.sm,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.medium,
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppRadius.medium,
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: AppRadius.medium,
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.2,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Gender tabs — a single segmented control instead of a chip row.
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: SegmentedControl(
              height: _segmentHeight(scale),
              segments: _departments,
              value: provider.selectedDepartment,
              onChanged: provider.setSelectedDepartment,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          // One category row at a time — the clothing categories. Tapping the
          // active chip again clears the filter.
          SizedBox(
            height: _chipRowHeight(scale),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              itemCount: ClothingData.categories.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(width: AppSpacing.xs),
              itemBuilder: (context, index) {
                final category = ClothingData.categories[index];
                final isSelected = provider.selectedCategory == category.name;
                return AppChip(
                  label: category.name,
                  isSelected: isSelected,
                  selectedColor: AppColors.ink,
                  selectedTextColor: AppColors.paper,
                  selectedBorderColor: AppColors.ink,
                  unselectedColor: AppColors.paper,
                  unselectedBorderColor: AppColors.border,
                  unselectedTextColor: AppColors.textSecondary,
                  onTap: () => provider.setSelectedCategory(
                    isSelected ? 'All Products' : category.name,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Toolbar
  // ---------------------------------------------------------------------------

  Widget _buildToolbar(ProductProvider provider, int matchCount) {
    final hasDepartmentFilter = provider.selectedDepartment != 'All';

    // A strip of values: the count, then the two controls. It wraps instead of
    // fighting for one line, so a 1.5x-2x system size pushes the buttons onto
    // a second row rather than squeezing them off the edge.
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          Text(
            matchCount == 1 ? '1 product' : '$matchCount products',
            style: AppTypography.caption.copyWith(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
          _buildToolbarButton(
            icon: Icons.swap_vert_rounded,
            label: 'Sort',
            onTap: () => _showSortSheet(provider),
          ),
          _buildToolbarButton(
            icon: Icons.tune_rounded,
            label: 'Filter',
            showDot: hasDepartmentFilter,
            onTap: () => _showFilterSheet(provider),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbarButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool showDot = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: AppColors.textPrimary),
              const SizedBox(width: 5),
              Text(
                label,
                style: AppTypography.buttonSmall.copyWith(fontSize: 12),
              ),
              if (showDot) ...[
                const SizedBox(width: 5),
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.accentGold,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Grid
  // ---------------------------------------------------------------------------

  /// Opens the detail screen for a product — the shared tap behaviour.
  void _openProduct(ProductModel product) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)),
    );
  }

  /// Opens a best seller from the trending rail.
  void _openTrending(ProductModel product) => _openProduct(product);

  /// A small preview on long press: image, name, price and a way through.
  void _showPeekPreview(ProductModel product) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _PeekPreview(
        product: product,
        onView: () {
          Navigator.pop(dialogContext);
          _openProduct(product);
        },
      ),
    );
  }

  /// A uniform two-column grid of product cards.
  ///
  /// The page used to lead every group of three with a full-bleed feature
  /// card, which at a 4:5 ratio made a single product taller than the whole
  /// screen. Everything is now a standard card, so the grid stays readable
  /// whatever the result count and nothing has to be scrolled past twice.
  Widget _buildProductGrid(List<ProductModel> products) {
    final width = MediaQuery.sizeOf(context).width;
    final gutter = AppSpacing.md;
    final gap = _gridGap;
    final cellWidth = (width - gutter * 2 - gap) / 2;

    final rows = <Widget>[];
    var group = 0;

    for (var index = 0; index < products.length; index += 2) {
      final pair = products.sublist(
        index,
        (index + 2).clamp(0, products.length),
      );

      rows.add(
        StaggeredCell(
          index: group++,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < pair.length; i++) ...[
                if (i > 0) SizedBox(width: gap),
                SizedBox(
                  width: cellWidth,
                  child: ProductCard(
                    product: pair[i],
                    heroTag: productHeroTag(pair[i]),
                    onTap: () => _openProduct(pair[i]),
                    onLongPress: () => _showPeekPreview(pair[i]),
                  ),
                ),
              ],
              // A lone product in the last row still holds the left column.
              if (pair.length == 1) const Spacer(),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        gutter,
        0,
        gutter,
        NavBarClearance.of(context),
      ),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) SizedBox(height: _rowGap),
            rows[i],
          ],
        ]),
      ),
    );
  }

  Widget _buildSkeletonGrid() {
    final width = MediaQuery.sizeOf(context).width;
    final cellWidth = (width - AppSpacing.md * 2 - _gridGap) / 2;

    // Mirrors the real rhythm so the page does not jump when data lands.
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        NavBarClearance.of(context),
      ),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          for (var row = 0; row < 2; row++) ...[
            if (row > 0) const SizedBox(height: _rowGap),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < 2; i++) ...[
                  if (i > 0) const SizedBox(width: _gridGap),
                  SizedBox(
                    width: cellWidth,
                    child: const ProductCardSkeleton(),
                  ),
                ],
              ],
            ),
          ],
        ]),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Peek preview
  // States
  // ---------------------------------------------------------------------------

  Widget _buildEmptyState(ProductProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.checkroom_outlined,
              size: 56,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'No products match your filters',
              style: AppTypography.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Try clearing your filters or search with another term.',
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            SecondaryButton(
              text: 'Clear filters',
              isExpanded: false,
              height: 44,
              onPressed: () {
                _clearSearch();
                provider.clearFilters();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(ProductProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 56,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              "Couldn't load the collection",
              style: AppTypography.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              provider.errorMessage ?? 'Something went wrong.',
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              text: 'Retry',
              isExpanded: false,
              height: 44,
              onPressed: provider.loadProducts,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Supporting widgets
// ---------------------------------------------------------------------------

/// The small long-press preview.
class _PeekPreview extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onView;

  const _PeekPreview({required this.product, required this.onView});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.paper,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 40),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 4 / 5,
              child: ArchImage(
                imageUrl: product.mainImage,
                semanticLabel: product.title,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              product.title,
              style: AppTypography.titleSmall.copyWith(
                fontSize: 14,
                color: AppColors.ink,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              CurrencyFormatter.format(product.price),
              style: AppTypography.price,
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(text: 'View', height: 44, onPressed: onView),
            ),
          ],
        ),
      ),
    );
  }
}
