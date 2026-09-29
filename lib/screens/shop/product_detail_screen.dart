import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/product_model.dart';
import '../../models/review_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/luxury_badge.dart';
import '../../widgets/common/rating_stars.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../auth/login_screen.dart';
import '../checkout/checkout_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _selectedImageIndex = 0;
  int _quantity = 1;
  String _selectedSize = 'M';
  String _selectedColor = 'Default';
  bool _isAddingToBag = false;
  bool _isBuyingNow = false;

  List<ReviewModel> _reviews = [];
  bool _isLoadingReviews = false;

  // Review form
  double _userRating = 5.0;
  final _commentController = TextEditingController();
  bool _isSubmittingReview = false;

  @override
  void initState() {
    super.initState();
    if (widget.product.sizes.isNotEmpty) {
      _selectedSize = widget.product.sizes.first;
    }
    if (widget.product.colors.isNotEmpty) {
      _selectedColor = widget.product.colors.first;
    }
    _fetchReviews();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _fetchReviews() async {
    setState(() => _isLoadingReviews = true);
    try {
      final res = await ApiClient().get(ApiEndpoints.productReviews(widget.product.id));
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
            textColor: AppColors.accentGold,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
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
          'product_id': widget.product.id,
          'rating': _userRating.toInt(),
          'comment': _commentController.text.trim(),
        },
      );
      _commentController.clear();
      _userRating = 5.0;
      await _fetchReviews();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Review submitted! Thank you.'), backgroundColor: AppColors.success),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not submit review.'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmittingReview = false);
    }
  }

  void _handleAddToBag() async {
    if (widget.product.isSoldOut) return;

    setState(() => _isAddingToBag = true);
    final cart = Provider.of<CartProvider>(context, listen: false);
    final success = await cart.addProductToBag(
      product: widget.product,
      selectedSize: _selectedSize,
      selectedColor: _selectedColor,
      quantity: _quantity,
    );

    if (!mounted) return;
    setState(() => _isAddingToBag = false);

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${widget.product.title} (Size: $_selectedSize) added to Bag.',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  cart.errorMessage ?? 'Could not add product to bag. Please try again.',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _handleBuyItNow() async {
    if (widget.product.isSoldOut) return;

    setState(() => _isBuyingNow = true);
    final cart = Provider.of<CartProvider>(context, listen: false);
    final success = await cart.addProductToBag(
      product: widget.product,
      selectedSize: _selectedSize,
      selectedColor: _selectedColor,
      quantity: _quantity,
    );

    if (!mounted) return;
    setState(() => _isBuyingNow = false);

    if (success) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CheckoutScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  cart.errorMessage ?? 'Could not add item to bag. Please try again.',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _showSizeGuideModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Size Guide (Inches)', style: AppTypography.headingMedium),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Table(
                border: TableBorder.all(color: AppColors.border, width: 1),
                children: const [
                  TableRow(
                    decoration: BoxDecoration(color: AppColors.surface),
                    children: [
                      Padding(padding: EdgeInsets.all(8), child: Text('Size', style: TextStyle(fontWeight: FontWeight.bold))),
                      Padding(padding: EdgeInsets.all(8), child: Text('Chest', style: TextStyle(fontWeight: FontWeight.bold))),
                      Padding(padding: EdgeInsets.all(8), child: Text('Waist', style: TextStyle(fontWeight: FontWeight.bold))),
                      Padding(padding: EdgeInsets.all(8), child: Text('Length', style: TextStyle(fontWeight: FontWeight.bold))),
                    ],
                  ),
                  TableRow(children: [
                    Padding(padding: EdgeInsets.all(8), child: Text('XS')),
                    Padding(padding: EdgeInsets.all(8), child: Text('34-36"')),
                    Padding(padding: EdgeInsets.all(8), child: Text('28-30"')),
                    Padding(padding: EdgeInsets.all(8), child: Text('27"')),
                  ]),
                  TableRow(children: [
                    Padding(padding: EdgeInsets.all(8), child: Text('S')),
                    Padding(padding: EdgeInsets.all(8), child: Text('36-38"')),
                    Padding(padding: EdgeInsets.all(8), child: Text('30-32"')),
                    Padding(padding: EdgeInsets.all(8), child: Text('28"')),
                  ]),
                  TableRow(children: [
                    Padding(padding: EdgeInsets.all(8), child: Text('M')),
                    Padding(padding: EdgeInsets.all(8), child: Text('38-40"')),
                    Padding(padding: EdgeInsets.all(8), child: Text('32-34"')),
                    Padding(padding: EdgeInsets.all(8), child: Text('29"')),
                  ]),
                  TableRow(children: [
                    Padding(padding: EdgeInsets.all(8), child: Text('L')),
                    Padding(padding: EdgeInsets.all(8), child: Text('41-43"')),
                    Padding(padding: EdgeInsets.all(8), child: Text('35-37"')),
                    Padding(padding: EdgeInsets.all(8), child: Text('30"')),
                  ]),
                  TableRow(children: [
                    Padding(padding: EdgeInsets.all(8), child: Text('XL')),
                    Padding(padding: EdgeInsets.all(8), child: Text('44-46"')),
                    Padding(padding: EdgeInsets.all(8), child: Text('38-40"')),
                    Padding(padding: EdgeInsets.all(8), child: Text('31"')),
                  ]),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final images = product.allImages;
    final wishlist = Provider.of<WishlistProvider>(context);
    final isWishlisted = wishlist.isWishlisted(product.slug);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          product.department != null ? '${product.department} Collection' : 'Clothing',
          style: AppTypography.headingSmall.copyWith(fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isWishlisted ? Icons.favorite : Icons.favorite_border,
              color: isWishlisted ? AppColors.error : AppColors.textPrimary,
            ),
            onPressed: () => wishlist.toggleWishlist(product),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Gallery Hero
            Stack(
              children: [
                SizedBox(
                  height: 420,
                  width: double.infinity,
                  child: PageView.builder(
                    itemCount: images.length,
                    onPageChanged: (i) => setState(() => _selectedImageIndex = i),
                    itemBuilder: (context, index) {
                      return CachedNetworkImage(
                        imageUrl: images[index],
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const ShimmerLoading(
                          child: ShimmerBox(width: double.infinity, height: 420, borderRadius: 0),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppColors.surface,
                          child: const Icon(Icons.checkroom, size: 48, color: AppColors.textMuted),
                        ),
                      );
                    },
                  ),
                ),
                // Badge
                if (product.tag != null || product.hasDiscount)
                  Positioned(
                    top: 16,
                    left: 16,
                    child: LuxuryBadge(
                      label: product.tag ?? '-${product.discountPercentage}% OFF',
                      isSale: product.hasDiscount || product.tag == 'Sale',
                    ),
                  ),
                // Page Indicator Dots
                if (images.length > 1)
                  Positioned(
                    bottom: 16,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        images.length,
                        (index) => Container(
                          width: _selectedImageIndex == index ? 22 : 6,
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: _selectedImageIndex == index ? AppColors.primary : Colors.white.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // Product Details Content
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category & Rating
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        (product.categoryName ?? 'Apparel').toUpperCase(),
                        style: AppTypography.bodySmall.copyWith(
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accentGold,
                        ),
                      ),
                      Row(
                        children: [
                          RatingStars(rating: product.rating, size: 14),
                          const SizedBox(width: 6),
                          Text(
                            '${product.rating.toStringAsFixed(1)} (${product.reviewCount})',
                            style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Title
                  Text(
                    product.title,
                    style: AppTypography.displayMedium.copyWith(fontSize: 24, height: 1.2),
                  ),
                  const SizedBox(height: 12),

                  // Price
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        CurrencyFormatter.format(product.price),
                        style: AppTypography.headingLarge.copyWith(fontSize: 24, fontWeight: FontWeight.w700),
                      ),
                      if (product.hasDiscount) ...[
                        const SizedBox(width: 10),
                        Text(
                          CurrencyFormatter.format(product.originalPrice),
                          style: AppTypography.priceOriginal.copyWith(fontSize: 16),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Save ${product.discountPercentage}%',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Description
                  if (product.description != null)
                    Text(
                      product.description!,
                      style: AppTypography.bodyMedium.copyWith(height: 1.6),
                    ),
                  const SizedBox(height: 24),
                  const Divider(color: AppColors.borderLight),
                  const SizedBox(height: 16),

                  // Size Selection
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Select Size', style: AppTypography.headingSmall.copyWith(fontSize: 15)),
                      GestureDetector(
                        onTap: _showSizeGuideModal,
                        child: Text(
                          'Size Guide',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.primary,
                            decoration: TextDecoration.underline,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    children: product.sizes.map((size) {
                      final isSelected = _selectedSize == size;
                      return ChoiceChip(
                        label: Text(size),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) setState(() => _selectedSize = size);
                        },
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: isSelected ? AppColors.primary : AppColors.border,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Color Selection
                  if (product.colors.isNotEmpty) ...[
                    Text('Select Color', style: AppTypography.headingSmall.copyWith(fontSize: 15)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      children: product.colors.map((color) {
                        final isSelected = _selectedColor == color;
                        return ChoiceChip(
                          label: Text(color),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) setState(() => _selectedColor = color);
                          },
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                          ),
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                              color: isSelected ? AppColors.primary : AppColors.border,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Quantity Selector
                  Row(
                    children: [
                      Text('Quantity', style: AppTypography.headingSmall.copyWith(fontSize: 15)),
                      const Spacer(),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, size: 16),
                              onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Text('$_quantity', style: AppTypography.headingSmall.copyWith(fontSize: 15)),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add, size: 16),
                              onPressed: _quantity < product.stockQuantity
                                  ? () => setState(() => _quantity++)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Accordions: Fabric & Care & Fit
                  ExpansionTile(
                    title: Text('Fabric & Material', style: AppTypography.headingSmall.copyWith(fontSize: 15)),
                    childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    children: [
                      Text(
                        product.material ?? 'Premium quality tailored blend for supreme comfort and long-lasting durability.',
                        style: AppTypography.bodyMedium,
                      ),
                    ],
                  ),
                  ExpansionTile(
                    title: Text('Size & Fit Guide', style: AppTypography.headingSmall.copyWith(fontSize: 15)),
                    childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    children: [
                      Text(
                        product.fit ?? 'True to size. Tailored cut with structured proportions.',
                        style: AppTypography.bodyMedium,
                      ),
                    ],
                  ),
                  ExpansionTile(
                    title: Text('Care Instructions', style: AppTypography.headingSmall.copyWith(fontSize: 15)),
                    childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    children: [
                      Text(
                        product.care ?? 'Machine wash cold inside out with like colors. Line dry.',
                        style: AppTypography.bodyMedium,
                      ),
                    ],
                  ),
                  ExpansionTile(
                    title: Text('Free Shipping & Returns', style: AppTypography.headingSmall.copyWith(fontSize: 15)),
                    childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    children: [
                      Text(
                        'Complimentary standard shipping on all orders over \$150. Easy 30-day returns on unworn items.',
                        style: AppTypography.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // Customer Reviews Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Customer Reviews', style: AppTypography.headingMedium),
                      Text('${_reviews.length} reviews', style: AppTypography.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_isLoadingReviews)
                    const Center(child: CircularProgressIndicator())
                  else if (_reviews.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          'No reviews yet. Be the first to share your experience!',
                          style: AppTypography.bodyMedium,
                        ),
                      ),
                    )
                  else
                    ..._reviews.take(3).map((r) => Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(r.userName ?? 'Verified Buyer', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  RatingStars(rating: r.rating.toDouble(), size: 12),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(r.comment, style: AppTypography.bodyMedium),
                            ],
                          ),
                        )),

                  const SizedBox(height: 16),

                  // Write a Review Form
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Write a Review', style: AppTypography.headingSmall.copyWith(fontSize: 15)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Text('Rating: '),
                            ...List.generate(5, (index) {
                              return IconButton(
                                iconSize: 20,
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                icon: Icon(
                                  index < _userRating ? Icons.star : Icons.star_border,
                                  color: AppColors.accentGold,
                                ),
                                onPressed: () => setState(() => _userRating = (index + 1).toDouble()),
                              );
                            }),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _commentController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            hintText: 'How did this item fit? What did you love about it?',
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(borderSide: BorderSide(color: AppColors.border)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        CustomButton(
                          text: 'Submit Review',
                          isLoading: _isSubmittingReview,
                          onPressed: _submitReview,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),

      // Bottom Sticky Action Bar (Add to Bag / Buy It Now)
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Add to Bag',
                  isOutlined: true,
                  isLoading: _isAddingToBag,
                  onPressed: _handleAddToBag,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomButton(
                  text: 'Buy Now',
                  isLoading: _isBuyingNow,
                  onPressed: _handleBuyItNow,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
