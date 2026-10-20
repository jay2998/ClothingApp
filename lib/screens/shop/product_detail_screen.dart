import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/navigation/app_page_route.dart';
import '../../models/product_model.dart';
import '../../models/review_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/cart/free_shipping_copy.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/fabric_dot.dart';
import '../../widgets/common/hang_tag.dart';
import '../../widgets/common/luxury_badge.dart';
import '../../widgets/common/rating_stars.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/common/size_ruler.dart';
import '../../widgets/common/stitch_divider.dart';
import '../../widgets/common/app_loading_line.dart';
import '../../widgets/product/product_card.dart';
import '../auth/login_screen.dart';
import '../cart/cart_screen.dart';
import '../checkout/checkout_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;
  final String? heroTag;

  const ProductDetailScreen({super.key, required this.product, this.heroTag});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen>
    with TickerProviderStateMixin {
  static const double _galleryHeight = 440;

  /// The sheet's resting height, as a fraction of the body.
  static const double _sheetInitialSize = 0.56;

  final PageController _galleryController = PageController();

  int _selectedImageIndex = 0;
  int _quantity = 1;
  String _selectedSize = '';
  String _selectedColor = 'Default';
  bool _isAddingToBag = false;
  bool _isBuyingNow = false;
  bool _isFlying = false;
  bool _showSizeMessage = false;

  final DraggableScrollableController _sheetController =
      DraggableScrollableController();

  late final AnimationController _shakeController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  late final AnimationController _flightController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );

  List<ReviewModel> _reviews = [];
  bool _isLoadingReviews = false;

  // Review form
  double _userRating = 5.0;
  final _commentController = TextEditingController();
  bool _isSubmittingReview = false;

  @override
  void initState() {
    super.initState();
    if (widget.product.colors.isNotEmpty) {
      _selectedColor = widget.product.colors.first;
    }
    _fetchReviews();
  }

  @override
  void dispose() {
    _galleryController.dispose();
    _commentController.dispose();
    _sheetController.dispose();
    _shakeController.dispose();
    _flightController.dispose();
    super.dispose();
  }

  ProductModel get _product => widget.product;

  bool get _sizesAreDisabled => _product.isSoldOut;

  bool get _canAddToBag =>
      !_product.isSoldOut && _selectedSize.isNotEmpty && !_isAddingToBag;

  /// Buy it now needs the same prerequisites as add to bag, but is never busy
  /// with the add-to-bag request, so it is judged on its own.
  bool get _canBuyItNow =>
      !_product.isSoldOut && _selectedSize.isNotEmpty && !_isBuyingNow;

  String get _addButtonLabel {
    if (_product.isSoldOut) return 'Sold out';
    if (_selectedSize.isEmpty) return 'Choose size';
    return 'Add to bag';
  }

  String get _statusCaption {
    if (_product.isSoldOut) return 'Currently unavailable';
    if (_selectedSize.isEmpty) return 'Choose a size to continue';
    return 'In stock';
  }

  // ---------------------------------------------------------------------------
  // Reviews (unchanged logic)
  // ---------------------------------------------------------------------------

  Future<void> _fetchReviews() async {
    setState(() => _isLoadingReviews = true);
    try {
      final res = await ApiClient().get(
        ApiEndpoints.productReviews(_product.id),
      );
      final data = res.data;
      List rawList = [];
      if (data is Map && data['data'] is List) {
        rawList = data['data'];
      } else if (data is List) {
        rawList = data;
      }
      if (mounted) {
        setState(() {
          _reviews = rawList
              .map((r) => ReviewModel.fromJson(r as Map<String, dynamic>))
              .toList();
        });
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isLoadingReviews = false);
    }
  }

  void _submitReview() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please sign in to share your product review.'),
          action: SnackBarAction(
            label: 'SIGN IN',
            textColor: AppColors.terracotta,
            onPressed: () {
              Navigator.push(
                context,
                AppPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ),
      );
      return;
    }

    if (_commentController.text.trim().isEmpty) return;

    setState(() => _isSubmittingReview = true);
    try {
      await ApiClient().post(
        ApiEndpoints.reviews,
        data: {
          'product_id': _product.id,
          'rating': _userRating.toInt(),
          'comment': _commentController.text.trim(),
        },
      );
      _commentController.clear();
      _userRating = 5.0;
      await _fetchReviews();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Review submitted! Thank you.'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not submit review.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmittingReview = false);
    }
  }

  // ---------------------------------------------------------------------------
  // Cart
  // ---------------------------------------------------------------------------

  Future<bool> _addToBag() async {
    final cart = Provider.of<CartProvider>(context, listen: false);
    return cart.addProductToBag(
      product: _product,
      selectedSize: _selectedSize,
      selectedColor: _selectedColor,
      quantity: _quantity,
    );
  }

  void _handleAddToBag() async {
    if (!_canAddToBag) return;

    HapticFeedback.lightImpact();
    setState(() => _isAddingToBag = true);

    final success = await _addToBag();

    if (!mounted) return;
    setState(() => _isAddingToBag = false);

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    if (success) {
      _flyImageToBag();
      messenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.textLight,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${_product.title} ($_selectedSize) added to bag',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.medium),
          action: SnackBarAction(
            label: 'View bag',
            textColor: AppColors.terracotta,
            onPressed: _openBag,
          ),
        ),
      );
    } else {
      final cart = Provider.of<CartProvider>(context, listen: false);
      messenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.error_outline,
                color: AppColors.textLight,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  cart.errorMessage ??
                      'Could not add product to bag. Please try again.',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.medium),
        ),
      );
    }
  }

  void _handleBuyItNow() async {
    if (_product.isSoldOut || _selectedSize.isEmpty) return;

    HapticFeedback.lightImpact();
    setState(() => _isBuyingNow = true);

    final success = await _addToBag();

    if (!mounted) return;
    setState(() => _isBuyingNow = false);

    if (success) {
      Navigator.push(
        context,
        AppPageRoute(builder: (_) => const CheckoutScreen()),
      );
    } else {
      final cart = Provider.of<CartProvider>(context, listen: false);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.error_outline,
                color: AppColors.textLight,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  cart.errorMessage ??
                      'Could not add item to bag. Please try again.',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.medium),
        ),
      );
    }
  }

  /// Shares the product — name, price and a link to the piece — through the
  /// platform share sheet.
  Future<void> _shareProduct() async {
    final link = 'https://alminaclothing.com/products/${_product.slug}';
    final message = '${_product.title}\n${CurrencyFormatter.format(_product.price)}\n$link';
    final url = 'https://api.whatsapp.com/send?text=${Uri.encodeComponent(message)}';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }

  /// Opens the bag as a pushed route. Tab switching isn't reachable from here,
  /// so the bag's own callbacks simply return to the previous screen.
  void _openBag() {
    Navigator.push(
      context,
      AppPageRoute(
        builder: (_) => CartScreen(
          onNavigateToShop: () => Navigator.pop(context),
          onNavigateTab: (_) => Navigator.pop(context),
          // Pushed as its own route, so there is no floating nav bar to clear.
          hasFloatingNav: false,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Overlays
  // ---------------------------------------------------------------------------

  void _openZoomViewer() {
    showDialog<void>(
      context: context,
      barrierColor: AppColors.primary,
      builder: (_) => _ZoomViewer(
        images: _product.allImages,
        initialIndex: _selectedImageIndex,
      ),
    );
  }

  void _showSizeGuideModal() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Size guide', style: AppTypography.titleMedium),
                IconButton(
                  tooltip: 'Close size guide',
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(sheetContext),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Table(
              border: TableBorder.all(color: AppColors.border, width: 1),
              children: [
                TableRow(
                  decoration: BoxDecoration(color: AppColors.surfaceAlt),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text(
                        'Size',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text(
                        'Chest',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text(
                        'Waist',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text(
                        'Length',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('XS'),
                    ),
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('34-36"'),
                    ),
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('28-30"'),
                    ),
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('27"'),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('S'),
                    ),
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('36-38"'),
                    ),
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('30-32"'),
                    ),
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('28"'),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('M'),
                    ),
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('38-40"'),
                    ),
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('32-34"'),
                    ),
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('29"'),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('L'),
                    ),
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('41-43"'),
                    ),
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('35-37"'),
                    ),
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('30"'),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('XL'),
                    ),
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('44-46"'),
                    ),
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('38-40"'),
                    ),
                    Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: Text('31"'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Build

  // ---------------------------------------------------------------------------
  // Nudge: called when Add to bag is pressed with no size chosen
  // ---------------------------------------------------------------------------

  void _nudgeForMissingSize() {
    setState(() => _showSizeMessage = true);
    _shakeController.forward(from: 0);
  }

  /// A thumbnail of the piece flies from the gallery to the bag, confirming
  /// the add before the snackbar lands.
  void _flyImageToBag() {
    if (_isFlying) return;
    final overlay = Overlay.of(context);
    if (!overlay.mounted) return;

    final size = MediaQuery.sizeOf(context);
    final from = Offset(size.width * 0.5, _galleryHeight * 0.42);
    final to = Offset(size.width - 64, size.height - 56);

    setState(() => _isFlying = true);
    _flightController.forward(from: 0);

    final entry = OverlayEntry(
      builder: (context) => AnimatedBuilder(
        animation: _flightController,
        builder: (context, child) {
          final t = Curves.easeInCubic.transform(_flightController.value);
          final position = Offset.lerp(from, to, t)!;
          return Positioned(
            left: position.dx - 30,
            top: position.dy - 38,
            child: Opacity(
              opacity: 1 - t * 0.5,
              child: Transform.scale(scale: 1 - 0.55 * t, child: child),
            ),
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: SizedBox(
            height: 76,
            width: 60,
            child: CachedNetworkImage(
              imageUrl: _product.mainImage,
              fit: BoxFit.cover,
              // The flight thumbnail is 60x76, so the full-size gallery
              // asset would be decoded just to be scaled back down. The URL
              // is untouched — only the decode size is hinted.
              memCacheWidth: 200,
              errorWidget: (context, url, error) => Container(
                color: AppColors.paperDeep,
                child: Icon(
                  Icons.checkroom_outlined,
                  color: AppColors.textMuted,
                  size: 20,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(entry);
    _flightController.forward().whenComplete(() {
      entry.remove();
      if (mounted) setState(() => _isFlying = false);
    });
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final wishlist = Provider.of<WishlistProvider>(context);
    final isWishlisted = wishlist.isWishlisted(_product.slug);

    return Scaffold(
      backgroundColor: AppColors.ink,
      body: LayoutBuilder(
        builder: (context, constraints) {
          // The sheet's top edge at its collapsed size. Gallery markers are
          // anchored just above it so they are never hidden behind the paper.
          final sheetTop = constraints.maxHeight * (1 - _sheetInitialSize);

          return Stack(
            // Expand so the sheet anchors to the bottom of the body rather
            // than to whatever height the gallery happens to be.
            fit: StackFit.expand,
            children: [
              // Full-bleed gallery behind the sheet. It fills the whole area
              // rather than stopping at a fixed height, so there is never an
              // ink strip between the last image and the paper.
              _buildGallery(
                isWishlisted: isWishlisted,
                onToggleWishlist: () => wishlist.toggleWishlist(_product),
                markerBottom: math.max(16, sheetTop - 24),
                soldOutBottom: math.max(52, sheetTop - 56),
              ),
              // Paper sheet, overlapping the gallery
              Positioned.fill(
                child: DraggableScrollableSheet(
                  controller: _sheetController,
                  initialChildSize: _sheetInitialSize,
                  minChildSize: 0.45,
                  maxChildSize: 0.94,
                  snap: true,
                  snapSizes: const [_sheetInitialSize, 0.94],
                  expand: false,
                  builder: (context, scrollController) =>
                      _buildSheet(scrollController),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: _buildStickyBar(),
    );
  }

  // ---------------------------------------------------------------------------
  // Gallery
  // ---------------------------------------------------------------------------

  Widget _buildGallery({
    required bool isWishlisted,
    required VoidCallback onToggleWishlist,
    required double markerBottom,
    required double soldOutBottom,
  }) {
    final images = _product.allImages;
    final heroTag = widget.heroTag ?? productHeroTag(_product);

    return SizedBox.expand(
      child: DecoratedBox(
        // A neutral base rather than the scaffold's ink, so the frame behind a
        // slow or missing image reads as paper instead of a dark strip.
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.paperDeep,
              AppColors.paperDeep.withValues(alpha: 0.95),
            ],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _galleryController,
              itemCount: images.length,
              onPageChanged: (i) => setState(() => _selectedImageIndex = i),
              itemBuilder: (context, index) {
                final image = GestureDetector(
                  onTap: _openZoomViewer,
                  child: CachedNetworkImage(
                    imageUrl: images[index],
                    // Cover, not contain: the frame is filled edge to edge.
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    // The frame is one screen; the source need not be the
                    // whole of the photograph it is scaled down into.
                    memCacheWidth: 1600,
                    placeholder: (context, url) => ShimmerLoading(
                      child: ShimmerBox(
                        borderRadius: 0,
                        color: AppColors.paperDeep,
                      ),
                    ),
                    errorWidget: (context, url, error) => ColoredBox(
                      color: AppColors.paperDeep,
                      child: Center(
                        child: Icon(
                          Icons.checkroom,
                          size: 48,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                );

                // Only the visible page carries the Hero, so adjacent pages
                // in the PageView can never collide on the same tag.
                if (index == _selectedImageIndex) {
                  return Hero(tag: heroTag, child: image);
                }
                return image;
              },
            ),

            if (_product.isSoldOut)
              Positioned(
                left: AppSpacing.md,
                bottom: soldOutBottom,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    'SOLD OUT',
                    style: AppTypography.badge.copyWith(
                      color: AppColors.textLight,
                      fontSize: 9.5,
                    ),
                  ),
                ),
              ),

            // Dot indicators
            if (images.length > 1)
              Positioned(
                bottom: markerBottom,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    images.length,
                    (i) => AnimatedContainer(
                      duration: AppMotion.base,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: 6,
                      width: _selectedImageIndex == i ? 22 : 6,
                      decoration: BoxDecoration(
                        color: _selectedImageIndex == i
                            ? AppColors.textLight
                            : AppColors.textLight.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),

            // Floating back and wishlist
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _ImageOverlayButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        semanticLabel: 'Back',
                        onTap: () => Navigator.pop(context),
                      ),
                      _ImageOverlayButton(
                        icon: isWishlisted
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        iconColor: isWishlisted
                            ? AppColors.terracotta
                            : AppColors.textPrimary,
                        semanticLabel: isWishlisted
                            ? 'Remove from wishlist'
                            : 'Add to wishlist',
                        onTap: onToggleWishlist,
                      ),
                      _ImageOverlayButton(
                        icon: Icons.share_rounded,
                        iconColor: AppColors.textPrimary,
                        semanticLabel: 'Share',
                        onTap: _shareProduct,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Draggable sheet
  // ---------------------------------------------------------------------------

  Widget _buildSheet(ScrollController controller) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.card),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          // Grab handle
          Center(
            child: Container(
              height: 4,
              width: 36,
              decoration: BoxDecoration(
                color: AppColors.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          _buildSheetHeader(),
          const SizedBox(height: AppSpacing.lg),

          _buildSizePicker(),
          const SizedBox(height: AppSpacing.lg),

          _buildQuantity(),

          const SizedBox(height: AppSpacing.md),
          const StitchDivider(),
          const SizedBox(height: AppSpacing.md),

          _buildDescriptionSection(),
          _buildDetailsSection(),
          _buildShippingSection(),
          _buildReviewsSection(),

          const SizedBox(height: AppSpacing.lg),
          _buildRelatedProducts(),
        ],
      ),
    );
  }

  Widget _buildSheetHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_product.title, style: AppTypography.displaySmall),
        const SizedBox(height: AppSpacing.sm),

        // Price as a hang tag
        Row(
          children: [
            Flexible(
              child: HangTag(
                price: CurrencyFormatter.format(_product.price),
                height: 36,
                fontSize: 15,
              ),
            ),
            if (_product.hasDiscount) ...[
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  CurrencyFormatter.format(_product.originalPrice),
                  style: AppTypography.priceOriginal.copyWith(fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              LuxuryBadge(
                label: 'Sale -${_product.discountPercentage}%',
                isSale: true,
                isSmall: true,
              ),
            ],
          ],
        ),

        // Rating, only when the model carries reviews
        if (_product.reviewCount > 0) ...[
          const SizedBox(height: AppSpacing.sm),
          // Stars, score and count wrap as one unit: pinned to a single row
          // the count was the first thing pushed off the edge at 1.5x+.
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              RatingStars(rating: _product.rating, size: 14),
              Text(
                _product.rating.toStringAsFixed(1),
                style: AppTypography.caption.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '· ${_product.reviewCount} '
                '${_product.reviewCount == 1 ? 'review' : 'reviews'}',
                style: AppTypography.caption,
              ),
            ],
          ),
        ],

        // Colourways, only when the model offers them
        if (_product.colors.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text('Color', style: AppTypography.caption),
          const SizedBox(height: AppSpacing.xs),
          // Wraps rather than running off the edge, and each caption is given
          // two lines so a long name such as "Deep Teal" reads in full at a
          // 1.5x-2x system size.
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.sm,
            children: [
              for (final name in _product.colors)
                FabricDot(
                  color: FabricDot.swatchFor(name),
                  isSelected: _selectedColor == name,
                  label: name,
                  labelMaxLines: 2,
                  labelWidth: 64,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedColor = name);
                  },
                ),
            ],
          ),
        ],

        // Model & Fit guidance badge
        _buildModelFitIndicator(),
      ],
    );
  }

  Widget _buildModelFitIndicator() {
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.md),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.paperDeep,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.lineSoft),
      ),
      child: Row(
        children: [
          const Icon(Icons.straighten_rounded, size: 16, color: AppColors.terracotta),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Model is 178 cm / 5\'10" wearing size S (True to size)',
              style: AppTypography.caption.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The size ruler, which nudges when Add to bag is pressed with no choice.
  Widget _buildSizePicker() {
    final ruler = SizeRuler(
      sizes: _product.sizes,
      selected: _selectedSize,
      // Only what the model reports: a sold-out piece has nothing to pick.
      unavailable: _sizesAreDisabled ? _product.sizes.toSet() : const {},
      onChanged: (size) {
        HapticFeedback.selectionClick();
        setState(() {
          _selectedSize = size;
          _showSizeMessage = false;
        });
      },
    );

    if (_product.sizes.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Size', style: AppTypography.caption),
            GestureDetector(
              onTap: _showSizeGuideModal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Size guide',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.terracotta,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  const Icon(
                    Icons.open_in_new,
                    size: 12,
                    color: AppColors.terracotta,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AnimatedBuilder(
          animation: _shakeController,
          builder: (context, child) {
            // A short left-right nudge, decaying to rest.
            final t = _shakeController.value;
            final offset = t == 0
                ? 0.0
                : 7 * (1 - t) * math.sin(t * 3 * math.pi);
            return Transform.translate(offset: Offset(offset, 0), child: child);
          },
          child: ruler,
        ),
        if (_showSizeMessage)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 14,
                  color: AppColors.terracotta,
                ),
                const SizedBox(width: 6),
                Text(
                  _sizesAreDisabled
                      ? 'This piece is sold out.'
                      : 'Please choose a size first.',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.terracotta,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Collapsible sections
  // ---------------------------------------------------------------------------

  Widget _buildDescriptionSection() {
    if ((_product.description ?? '').isEmpty) {
      return const SizedBox.shrink();
    }
    return _CollapsibleSection(
      title: 'Description',
      initiallyExpanded: true,
      child: Text(
        _product.description!,
        style: AppTypography.bodyMedium.copyWith(height: 1.6),
      ),
    );
  }

  Widget _buildDetailsSection() {
    final rows = <(String, String)>[
      if ((_product.material ?? '').isNotEmpty)
        ('Material', _product.material!),
      if ((_product.fit ?? '').isNotEmpty) ('Fit', _product.fit!),
      if ((_product.care ?? '').isNotEmpty) ('Care', _product.care!),
    ];

    return _CollapsibleSection(
      title: 'Details & care',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 72,
                    child: Text(label, style: AppTypography.caption),
                  ),
                  Expanded(child: Text(value, style: AppTypography.bodyMedium)),
                ],
              ),
            ),
          if (rows.isEmpty)
            Text(
              'Premium quality tailored blend for supreme comfort and '
              'long-lasting durability.',
              style: AppTypography.bodyMedium,
            ),
        ],
      ),
    );
  }

  Widget _buildShippingSection() {
    // The amount comes from the bag's own threshold, formatted with the app's
    // currency formatter, so this copy cannot drift from what is charged.
    final cart = Provider.of<CartProvider>(context);

    return _CollapsibleSection(
      title: 'Shipping & returns',
      child: Text(freeShippingCopyFor(cart), style: AppTypography.bodyMedium),
    );
  }

  Widget _buildReviewsSection() {
    return _CollapsibleSection(
      title: 'Reviews',
      trailing: _isLoadingReviews
          ? SizedBox(
              height: 2,
              width: 24,
              child: AppLoadingLine(color: AppColors.textPrimary),
            )
          : Text('${_reviews.length}', style: AppTypography.caption),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_reviews.isEmpty && !_isLoadingReviews)
            Text(
              'No reviews yet. Be the first to share your experience!',
              style: AppTypography.bodyMedium,
            )
          else
                    ..._reviews
                .take(3)
                .map(
                  (r) => Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.paperDeep,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(
                        color: AppColors.border.withValues(alpha: 0.4),
                        width: 1,
                      ),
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              r.userName ?? 'Verified Buyer',
                              style: AppTypography.buttonSmall,
                            ),
                            RatingStars(rating: r.rating.toDouble(), size: 12),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(r.comment, style: AppTypography.bodyMedium),
                      ],
                    ),
                  ),
                ),
          const SizedBox(height: AppSpacing.md),
          _buildReviewForm(),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Related products
  // ---------------------------------------------------------------------------

  List<ProductModel> _relatedProducts(ProductProvider provider) {
    final others = provider.allProducts
        .where((p) => p.id != _product.id)
        .toList();
    if (others.isEmpty) return const [];

    final sameCategory = others
        .where((p) => p.categoryName == _product.categoryName)
        .toList();
    final rest = others.where((p) => !sameCategory.contains(p)).toList();

    return [...sameCategory, ...rest].take(6).toList();
  }

  Widget _buildRelatedProducts() {
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        final related = _relatedProducts(provider);
        if (related.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: 'You may also like'),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: ProductCardMetrics.cardHeight(
                cellWidth: 172,
                textScale: AppTextScale.factorOf(context),
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: related.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final product = related[index];
                  // The rail carries its own heroes, tagged the plain way:
                  // `_relatedProducts` excludes the piece on screen, so the
                  // gallery's tag and every card's tag stay distinct.
                  final tag = productHeroTag(product);
                  return SizedBox(
                    width: 172,
                    child: ProductCard(
                      product: product,
                      heroTag: tag,
                      onTap: () {
                        Navigator.push(
                          context,
                          AppPageRoute(
                            builder: (_) => ProductDetailScreen(
                              product: product,
                              heroTag: tag,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuantity() {
    return Row(
      children: [
        Text(
          'Quantity',
          style: AppTypography.titleSmall.copyWith(fontSize: 14),
        ),
        const Spacer(),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Decrease quantity',
                icon: const Icon(Icons.remove, size: 16),
                onPressed: _quantity > 1
                    ? () => setState(() => _quantity--)
                    : null,
              ),
              Text('$_quantity', style: AppTypography.buttonSmall),
              IconButton(
                tooltip: 'Increase quantity',
                icon: const Icon(Icons.add, size: 16),
                onPressed: _quantity < _product.stockQuantity
                    ? () => setState(() => _quantity++)
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReviewForm() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Write a review',
            style: AppTypography.titleSmall.copyWith(fontSize: 14),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Text('Your rating', style: AppTypography.caption),
              const SizedBox(width: AppSpacing.xs),
              ...List.generate(5, (index) {
                return Semantics(
                  button: true,
                  label: 'Rate ${index + 1} out of 5',
                  child: IconButton(
                    iconSize: 20,
                    onPressed: () =>
                        setState(() => _userRating = (index + 1).toDouble()),
                    icon: Icon(
                      index < _userRating ? Icons.star : Icons.star_border,
                      color: AppColors.warning,
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: _commentController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'How did this item fit? What did you love about it?',
              filled: true,
              fillColor: AppColors.paperDeep,
              border: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.border),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            text: 'Submit review',
            isLoading: _isSubmittingReview,
            onPressed: _submitReview,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Sticky bar
  // ---------------------------------------------------------------------------

  Widget _buildStickyBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.paper,
        border: Border(top: BorderSide(color: AppColors.line)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          // Price and caption sit above a full-width button instead of sharing
          // a row with it. Side by side they each got a narrow column, and at
          // a 1.5x-2x system size the longer labels were clipped.
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    CurrencyFormatter.format(_product.price),
                    style: AppTypography.priceLarge.copyWith(fontSize: 19),
                  ),
                  Text(
                    _statusCaption,
                    style: AppTypography.caption.copyWith(fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),

              // One row of actions. Stacking a second full-width button under
              // the first made the bar tall enough to cover the quantity row;
              // here the secondary action sits beside the primary, so the bar
              // costs one row whatever the state.
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        text: _addButtonLabel,
                        isLoading: _isAddingToBag,
                        onPressed: () {
                          if (_canAddToBag) {
                            _handleAddToBag();
                          } else {
                            _nudgeForMissingSize();
                            // Bring the picker into view.
                            if (_sheetController.isAttached) {
                              _sheetController.animateTo(
                                0.56,
                                duration: AppMotion.base,
                                curve: AppMotion.enterDecelerate,
                              );
                            }
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    if (_product.isSoldOut)
                      _NotifyMeButton()
                    else
                      _BuyItNowButton(
                        isLoading: _isBuyingNow,
                        onPressed: _canBuyItNow ? _handleBuyItNow : null,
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
}

/// The compact secondary action: buy now, beside the primary button.
///
/// Wrapped in a scaling box rather than an ellipsised label, so a long system
/// text size shrinks the word instead of cutting it.
class _BuyItNowButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback? onPressed;

  const _BuyItNowButton({required this.isLoading, this.onPressed});

  /// Matches the primary button's resting height; both grow together because
  /// the row they sit in is intrinsic.
  static const double _height = 52;

  /// Ceiling on the label. A Row hands non-flexible children an unbounded
  /// width, so without a cap the scaling box has nothing to scale against and
  /// the label would push the primary button off the bar.
  static const double _maxWidth = 132;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;

    return Semantics(
      button: true,
      label: 'Buy it now',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: _height,
              maxWidth: _maxWidth,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: enabled ? AppColors.borderStrong : AppColors.borderLight,
                width: 1.2,
              ),
            ),
            child: isLoading
                ? SizedBox(
                    height: 14,
                    width: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.8,
                      color: AppColors.textSecondary,
                    ),
                  )
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Buy it now',
                      maxLines: 1,
                      softWrap: false,
                      style: AppTypography.buttonSmall.copyWith(
                        fontSize: 13,
                        color: enabled
                            ? AppColors.textPrimary
                            : AppColors.textDisabled,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Outlined secondary action shown in place of "Buy it now" when the product
/// is sold out. Tapping confirms the shopper will be alerted on restock.
class _NotifyMeButton extends StatelessWidget {
  const _NotifyMeButton();

  static const double _height = 52;
  static const double _maxWidth = 132;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Notify me when available',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _notifyMe(context),
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: _height,
              maxWidth: _maxWidth,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: AppColors.borderStrong,
                width: 1.2,
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Notify me',
                maxLines: 1,
                softWrap: false,
                style: AppTypography.buttonSmall.copyWith(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _notifyMe(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('We will notify you when this is back in stock.'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.pillRadius,
        ),
      ),
    );
  }
}

class _ImageOverlayButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;
  final String semanticLabel;

  const _ImageOverlayButton({
    required this.icon,
    required this.onTap,
    this.iconColor = AppColors.textLight,
    required this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Center(
            child: Container(
              height: 38,
              width: 38,
              decoration: BoxDecoration(
                color: AppColors.link.withValues(alpha: 0.45),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 18, color: iconColor),
            ),
          ),
        ),
      ),
    );
  }
}

/// Editorial collapsible block.
class _CollapsibleSection extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;
  final bool initiallyExpanded;

  const _CollapsibleSection({
    required this.title,
    required this.child,
    this.trailing,
    this.initiallyExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: AppSpacing.md),
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: AppColors.textPrimary,
        collapsedIconColor: AppColors.textMuted,
        title: Text(
          title,
          style: AppTypography.titleSmall.copyWith(fontSize: 15),
        ),
        trailing: trailing,
        children: [child],
      ),
    );
  }
}

/// Full-screen pinch-to-zoom image viewer.
class _ZoomViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const _ZoomViewer({required this.images, required this.initialIndex});

  @override
  State<_ZoomViewer> createState() => _ZoomViewerState();
}

class _ZoomViewerState extends State<_ZoomViewer> {
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: AppColors.primary,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.images.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, index) {
              return InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(
                  child: CachedNetworkImage(
                    imageUrl: widget.images[index],
                    fit: BoxFit.contain,
                    // One screen at up to 4x zoom still cannot show more than
                    // this; the source need not be held in full.
                    memCacheWidth: 1600,
                    errorWidget: (context, url, error) => Icon(
                      Icons.checkroom,
                      size: 48,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              );
            },
          ),

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: 'Close image viewer',
                    icon: const Icon(Icons.close, color: AppColors.textLight),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ),

          if (widget.images.length > 1)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      widget.images.length,
                      (i) => Container(
                        width: _index == i ? 18 : 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: _index == i
                              ? AppColors.textLight
                              : AppColors.textLight.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

