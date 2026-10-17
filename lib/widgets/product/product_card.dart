import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/product_model.dart';
import '../../providers/wishlist_provider.dart';
import '../../providers/cart_provider.dart';
import '../common/app_button.dart';
import '../common/app_chip.dart';
import '../common/fabric_dot.dart';
import '../common/pressable_scale.dart';
import '../common/reveal.dart';
import '../common/shimmer_loading.dart';

/// The tile colours a card's imagery sits on, in rotation.
final _tileColors = <Color>[
  AppColors.tileRose,
  AppColors.tileSage,
  AppColors.tileSand,
];

/// Renders a title in sentence case: the first letter capitalised, the rest
/// lower-cased. Product feeds arrive in assorted casing, so the card
/// normalises rather than trusting the source.
String _sentenceCase(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) return trimmed;
  return trimmed[0].toUpperCase() + trimmed.substring(1).toLowerCase();
}

/// Product card: imagery on a rotating tile colour, name below, a hang-tag
/// price, and the colourway the model actually offers.
/// Hero tag shared with the product detail screen, so a card's photograph
/// flies into the gallery.
///
/// The tag lives with the widget that draws the hero: every surface that can
/// open a product — a grid, a carousel, a related-products rail — imports this
/// file anyway. One rule keeps it safe: the same product may appear at most
/// once per screen under the same tag, so a screen that shows it in several
/// places (the home page's spotlight and its rails) suffixes the tag per
/// section instead.
String productHeroTag(ProductModel product) => 'product-image-${product.slug}';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onTap;

  /// Long press opens a lightweight peek preview. The host decides what that
  /// looks like; the card only reports the gesture.
  final VoidCallback? onLongPress;

  /// When set, the image flies to a matching `Hero` on the detail screen.
  ///
  /// Only pass this where the same product is guaranteed to appear at most once
  /// on screen — two live heroes sharing a tag would throw.
  final String? heroTag;

  /// Overrides the tile colour; otherwise it rotates per product.
  final int? tileIndex;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onLongPress,
    this.heroTag,
    this.tileIndex,
  });

  /// Which tile colour this product sits on. Stable for a given product, so a
  /// rebuild never reshuffles it.
  Color get _tileColor {
    final index =
        tileIndex ?? (product.slug.hashCode.abs() % _tileColors.length);
    return _tileColors[index];
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<WishlistProvider, CartProvider>(
      builder: (context, wishlist, cart, _) {
        final isWishlisted = wishlist.isWishlisted(product.slug);

        return PressableScale(
          onTap: onTap,
          onLongPress: onLongPress,
          scaleDown: 0.95,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
        AspectRatio(
          aspectRatio: 3 / 4,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: AppRadius.xxlRadius,
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.5),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow.withValues(alpha: 0.18),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
                  borderRadius: AppRadius.xxlRadius,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Imagery sits on its tile colour, which shows through
                      // while loading and if the image fails.
                      ColoredBox(color: _tileColor),
                      if (heroTag != null)
                        Hero(tag: heroTag!, child: _buildImage())
                      else
                        _buildImage(),
                      if (product.isSoldOut) _buildSoldOutScrim(),

                      // Sale mark, top-left. A sold-out piece is dimmed with a
                      // centred badge instead, so no status pill competes with
                      // it.
                      if (!product.isSoldOut && product.hasDiscount)
                        Positioned(
                          top: 8,
                          left: 8,
                          child: _StatusPill(
                            label: 'Sale -${product.discountPercentage}%',
                            backgroundColor: AppColors.textLight,
                            textColor: AppColors.ink,
                          ),
                        ),

                      // Wishlist heart, top-right. 48x48 tap target.
                      Positioned(
                        top: 0,
                        right: 0,
                        child: _StitchHeart(
                          isWishlisted: isWishlisted,
                          onTap: () => wishlist.toggleWishlist(product),
                        ),
                      ),

                      // Quick add, bottom-right. 48x48 tap target.
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: _QuickAddButton(
                          isEnabled: !product.isSoldOut,
                          onTap: () => _openQuickAdd(context, cart),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ),
              const SizedBox(height: AppSpacing.sm),
              // The copy lands a beat after the imagery, so the card reads as
              // being built rather than appearing all at once.
              Reveal(
                delay: const Duration(milliseconds: 140),
                dy: 8,
                duration: AppMotion.base,
                child: _buildDetails(),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Parts
  // ---------------------------------------------------------------------------

  Widget _buildImage() {
    // The photograph settles down from a touch larger than its frame, which
    // is what makes a card of cards feel dealt onto the page.
    return Reveal(
      duration: AppMotion.slow,
      dy: 0,
      scale: 1.08,
      child: CachedNetworkImage(
        imageUrl: product.mainImage,
        fit: BoxFit.cover,
        memCacheWidth: 450,
        memCacheHeight: 600,
        placeholder: (context, url) =>
            const ShimmerLoading(child: ShimmerBox(borderRadius: 0)),
        errorWidget: (context, url, error) => Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            color: AppColors.textMuted,
            size: 28,
          ),
        ),
      ),
    );
  }

  /// Dim the image and centre a "Sold out" badge over it, so the state reads
  /// from the picture itself rather than a corner tag.
  Widget _buildSoldOutScrim() {
    return ColoredBox(
      color: AppColors.ink.withValues(alpha: 0.45),
      child: Center(
        child: _StatusPill(
          label: 'Sold out',
          backgroundColor: AppColors.textLight,
          textColor: AppColors.ink,
        ),
      ),
    );
  }

  Widget _buildDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _sentenceCase(product.title),
          style: AppTypography.titleSmall.copyWith(
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSpacing.xxs),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              CurrencyFormatter.format(product.price),
              style: AppTypography.price.copyWith(fontSize: 13.5),
            ),
            if (product.hasDiscount) ...[
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  CurrencyFormatter.format(product.originalPrice),
                  style: AppTypography.priceOriginal.copyWith(fontSize: 11.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
        // Only shown when the model actually offers colourways.
        if (product.colors.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          _buildColorway(),
        ],
      ],
    );
  }

  Widget _buildColorway() {
    final shown = product.colors.take(4).toList();
    return Row(
      children: [
        for (var i = 0; i < shown.length; i++)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: FabricDot(
              color: FabricDot.swatchFor(shown[i]),
              isSelected: i == 0,
              showCheck: false,
              size: 12,
              ringWidth: 1.5,
            ),
          ),
        if (product.colors.length > 4)
          Text(
            '+${product.colors.length - 4}',
            style: AppTypography.caption.copyWith(fontSize: 10),
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Quick add
  // ---------------------------------------------------------------------------

  /// Opens the size picker, or adds straight to the bag when the product has
  /// no sizes to choose from.
  void _openQuickAdd(BuildContext context, CartProvider cart) {
    if (product.sizes.isEmpty) {
      _addToBag(context, cart, null);
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.paper,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: _QuickAddSheet(
          product: product,
          onAdd: (size) => _addToBag(context, cart, size),
        ),
      ),
    );
  }

  Future<bool> _addToBag(
    BuildContext context,
    CartProvider cart,
    String? size,
  ) async {
    final ok = await cart.addProductToBag(
      product: product,
      selectedSize: size,
      quantity: 1,
    );

    if (!context.mounted) return ok;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    if (ok) {
      // Mirrors the size CartProvider.addProductToBag actually stores, so the
      // message matches what is now in the bag.
      final usedSize =
          size ?? (product.sizes.isNotEmpty ? product.sizes.first : 'M');
      messenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: AppColors.textLight,
                size: 18,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  '${product.title} ($usedSize) added to bag',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.ink,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.pillRadius),
          duration: const Duration(seconds: 2),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            cart.errorMessage ?? 'Could not add to bag',
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.pillRadius),
          duration: const Duration(seconds: 2),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      );
    }

    return ok;
  }
}

// ---------------------------------------------------------------------------
// Layout metrics
// ---------------------------------------------------------------------------

/// Layout metrics for [ProductCard] inside a grid cell.
///
/// Deriving the aspect ratio from the real content height keeps the 3:4 image
/// at its true ratio on any screen width and system text size.
class ProductCardMetrics {
  const ProductCardMetrics._();

  /// Image height as a multiple of the cell width (3:4 portrait).
  static const double imageRatio = 4 / 3;

  /// Gap + one-line title + price + colourway dots, below the image.
  static const double textBlockHeight = 96;

  /// Height a wishlist cell needs for its "Move to bag" row.
  static const double ctaHeight = 8 + 36;

  /// Height the card occupies for a given cell width.
  static double cardHeight({
    required double cellWidth,
    required double textScale,
    double extraHeight = 0,
  }) {
    return cellWidth * imageRatio + textBlockHeight * textScale + extraHeight;
  }

  /// Aspect ratio that fits a full card into a grid cell.
  static double aspectRatio({
    required double cellWidth,
    required double textScale,
    double extraHeight = 0,
  }) {
    if (cellWidth <= 0) return 0.58;
    return cellWidth /
        cardHeight(
          cellWidth: cellWidth,
          textScale: textScale,
          extraHeight: extraHeight,
        );
  }

  /// Width of one column in a two-column grid with the standard gutters.
  static double columnWidth(BuildContext context) {
    const spacing = 14.0;
    const gutters = 16.0 * 2;
    return (MediaQuery.sizeOf(context).width - gutters - spacing) / 2;
  }
}

// ---------------------------------------------------------------------------
// Image overlays
// ---------------------------------------------------------------------------

/// Small pill badge — "Sale -20%" or "Sold out".
class _StatusPill extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  const _StatusPill({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: AppTypography.badge.copyWith(
          color: textColor,
          fontSize: 9.5,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

/// Round paper heart. On toggle a dashed outline draws itself around the heart
/// and the fill follows, like a stitch being sewn.
class _StitchHeart extends StatefulWidget {
  final bool isWishlisted;
  final VoidCallback onTap;

  const _StitchHeart({required this.isWishlisted, required this.onTap});

  @override
  State<_StitchHeart> createState() => _StitchHeartState();
}

class _StitchHeartState extends State<_StitchHeart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.slow,
  );
  bool _played = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    widget.onTap();
    setState(() => _played = true);
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    // A gentle pulse while wishlisted so the saved state stays noticeable
    // without demanding attention.
    final pulse = widget.isWishlisted
        ? Curves.easeInOut.transform(
            (math.sin(DateTime.now().millisecondsSinceEpoch / 600) * 0.5 + 0.5)
                .clamp(0.0, 1.0),
          )
        : 1.0;

    return Semantics(
      button: true,
      label: widget.isWishlisted ? 'Remove from wishlist' : 'Add to wishlist',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _handleTap,
          customBorder: const CircleBorder(),
          child: Center(
            child: Transform.scale(
              scale: pulse,
              child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                // Before the first toggle the heart rests fully drawn, so it
                // reads as a control rather than an empty circle.
                final draw = _played ? _controller.value : 1.0;
                // 0 -> 0.62 draws the outline, the rest fills it.
                final outline = (draw / 0.62).clamp(0.0, 1.0);
                final fill = widget.isWishlisted && !_played
                    ? 1.0
                    : ((draw - 0.55) / 0.45).clamp(0.0, 1.0);
                return Container(
                  height: 34,
                  width: 34,
                  decoration: BoxDecoration(
                    color: AppColors.textLight.withValues(alpha: 0.94),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.line),
                  ),
                  alignment: Alignment.center,
                  child: CustomPaint(
                    painter: _HeartPainter(
                      isWishlisted: widget.isWishlisted,
                      outline: outline,
                      fill: fill,
                    ),
                    child: const SizedBox.expand(),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ),
    );
  }
}

class _HeartPainter extends CustomPainter {
  final bool isWishlisted;
  final double outline;
  final double fill;

  _HeartPainter({
    required this.isWishlisted,
    required this.outline,
    required this.fill,
  });

  static Path _heart(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(w * 0.5, h * 0.92)
      ..cubicTo(w * 0.06, h * 0.60, w * 0.16, h * 0.14, w * 0.5, h * 0.36)
      ..cubicTo(w * 0.84, h * 0.14, w * 0.94, h * 0.60, w * 0.5, h * 0.92)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final inset = size.width * 0.22;
    final box = Size(size.width - inset * 2, size.height - inset * 2);
    final path = _heart(box);
    final accent = AppColors.terracotta;

    canvas.save();
    canvas.translate(inset, inset);

    // Fill, once the outline is drawn.
    if (fill > 0) {
      canvas.drawPath(path, Paint()..color = accent.withValues(alpha: fill));
    }

    // A dashed stitch that draws itself around the heart.
    if (outline > 0) {
      final metrics = path.computeMetrics().first;
      final partial = metrics.extractPath(0, metrics.length * outline);
      canvas.drawPath(
        partial,
        Paint()
          ..color = isWishlisted ? accent : AppColors.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeartPainter oldDelegate) =>
      oldDelegate.isWishlisted != isWishlisted ||
      oldDelegate.outline != outline ||
      oldDelegate.fill != fill;
}

/// Circular "+" that opens the quick-add flow.
///
/// Tapping it answers back: the glyph spins a full turn while a ring expands
/// out from under it, so the tap is acknowledged even though a sheet may still
/// be sliding up.
class _QuickAddButton extends StatefulWidget {
  final bool isEnabled;
  final VoidCallback onTap;

  const _QuickAddButton({required this.isEnabled, required this.onTap});

  @override
  State<_QuickAddButton> createState() => _QuickAddButtonState();
}

class _QuickAddButtonState extends State<_QuickAddButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
  );

  /// The glyph pops 1 → 1.25 → 1 on a spring, then spins a full turn.
  late final Animation<double> _pop = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 1.25,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 30,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.25,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeOutBack)),
      weight: 70,
    ),
  ]).animate(_controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (!widget.isEnabled) return;
    HapticFeedback.selectionClick();
    _controller.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Add to bag',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _handleTap,
          customBorder: const CircleBorder(),
          splashColor: AppColors.terracotta.withValues(alpha: 0.35),
          highlightColor: Colors.transparent,
          child: Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return SizedBox(
                  height: 48,
                  width: 48,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // A ring that blooms outwards and fades as it goes.
                      if (_controller.value > 0 && _controller.value < 1)
                        Transform.scale(
                          scale: 1 + _controller.value * 0.9,
                          child: Container(
                            height: 32,
                            width: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.textPrimary.withValues(
                                  alpha: (1 - _controller.value) * 0.5,
                                ),
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      Transform.rotate(
                        angle: _controller.value * 6.28318,
                        child: Transform.scale(scale: _pop.value, child: child),
                      ),
                    ],
                  ),
                );
              },
              child: Container(
                height: 32,
                width: 32,
                decoration: BoxDecoration(
                  color: widget.isEnabled
                      ? AppColors.ink
                      : AppColors.paperSunken,
                  shape: BoxShape.circle,
                  border: widget.isEnabled
                      ? null
                      : Border.all(color: AppColors.lineSoft),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.add_rounded,
                  size: 18,
                  color: widget.isEnabled
                      ? AppColors.textLight
                      : AppColors.textMuted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Quick add sheet
// ---------------------------------------------------------------------------

class _QuickAddSheet extends StatefulWidget {
  final ProductModel product;
  final Future<bool> Function(String size) onAdd;

  const _QuickAddSheet({required this.product, required this.onAdd});

  @override
  State<_QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<_QuickAddSheet> {
  late String _selectedSize = widget.product.sizes.first;
  bool _isAdding = false;

  Future<void> _submit() async {
    if (_isAdding) return;
    setState(() => _isAdding = true);

    final ok = await widget.onAdd(_selectedSize);
    if (!mounted) return;

    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => _isAdding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product summary
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: AppRadius.xxlRadius,
                  child: SizedBox(
                    width: 56,
                    height: 74, // 3:4
                    child: CachedNetworkImage(
                      imageUrl: product.mainImage,
                      fit: BoxFit.cover,
                      // 56px in the quick-add sheet.
                      memCacheWidth: 168,
                      errorWidget: (context, url, error) => Container(
                        color: AppColors.paperDeep,
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'SELECT A SIZE',
                        style: AppTypography.overline.copyWith(
                          color: AppColors.terracotta,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        product.title,
                        style: AppTypography.titleMedium.copyWith(fontSize: 17),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        CurrencyFormatter.format(product.price),
                        style: AppTypography.price,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Size chips
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: product.sizes.map((size) {
                return AppChip(
                  label: size,
                  isSelected: _selectedSize == size,
                  onTap: () => setState(() => _selectedSize = size),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.lg),

            PrimaryButton(
              text: 'Add to bag',
              isLoading: _isAdding,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
