import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/almino_app_bar.dart';
import '../../widgets/common/stitch_divider.dart';
import '../../widgets/common/app_loading_line.dart';
import '../../widgets/common/app_refresh_indicator.dart';
import '../../widgets/order/order_status_timeline.dart';

class OrderDetailScreen extends StatefulWidget {
  final dynamic orderId;
  final OrderModel? initialOrder;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
    this.initialOrder,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  OrderModel? _order;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _order = widget.initialOrder;
    _fetchDetails();
  }

  void _fetchDetails() async {
    if (_order == null) setState(() => _isLoading = true);
    final provider = Provider.of<OrderProvider>(context, listen: false);
    final fetched = await provider.fetchOrderDetail(widget.orderId);
    if (mounted) {
      setState(() {
        if (fetched != null) _order = fetched;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 120,
                child: AppLoadingLine(color: AppColors.primary),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Loading your order', style: AppTypography.caption),
            ],
          ),
        ),
      );
    }

    final order = _order;
    if (order == null) {
      return Scaffold(
        backgroundColor: AppColors.linen,
appBar: const AlminaAppBar(showLogo: true, showBackButton: true),
        body: const Center(child: Text('Order not found.')),
      );
    }

    final isCancelled = order.status.toLowerCase() == 'cancelled';
    final formattedDate = DateFormat('MMMM d, yyyy').format(order.date);

    return Scaffold(
      backgroundColor: AppColors.linen,
appBar: AlminaAppBar(
        showLogo: true,
        showBackButton: true,
        titleText: 'Order #${order.id}',
      ),
      body: AppRefreshIndicator(
        color: AppColors.terracotta,
        backgroundColor: AppColors.linen,
        onRefresh: () async => _fetchDetails(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Placed on $formattedDate', style: AppTypography.bodySmall),
              const SizedBox(height: AppSpacing.lg),

              // Status Progress Bar
              if (isCancelled)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.errorBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.2),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.cancel_outlined,
                        color: AppColors.error,
                        size: 24,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'This order has been cancelled.',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                OrderStatusTimeline(
                  status: order.status,
                  confirmedAt: order.confirmedAt,
                  shippedAt: order.shippedAt,
                  deliveredAt: order.deliveredAt,
                ),

              const SizedBox(height: AppSpacing.lg),

              // Courier Tracking Action
              if (order.shipment != null &&
                  order.shipment!.trackingNumber != null) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(
                      color: AppColors.terracotta.withValues(alpha: 0.3),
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
                        children: [
                          const Icon(
                            Icons.local_shipping_outlined,
                            color: AppColors.terracotta,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            'Courier: ${order.shipment!.courier ?? "Express Rider"}',
                            style: AppTypography.headingSmall.copyWith(
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        'Tracking Number: ${order.shipment!.trackingNumber}',
                        style: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (order.shipment!.trackingUrl != null) ...[
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: () async {
                            final uri = Uri.parse(order.shipment!.trackingUrl!);
                            if (await canLaunchUrl(uri)) launchUrl(uri);
                          },
                          icon: const Icon(Icons.open_in_new_rounded, size: 16),
                          label: const Text('Track Courier Parcel'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.cta,
                            foregroundColor: AppColors.textLight,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              const StitchDivider(),
              const SizedBox(height: AppSpacing.lg),

              // Order Items
              Text('Items in Order', style: AppTypography.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.borderLight),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: order.items.length,
                  separatorBuilder: (context, index) =>
                      Divider(height: 20, color: AppColors.border),
                  itemBuilder: (context, index) {
                    final item = order.items[index];
                    return Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          child: Container(
                            height: 54,
                            width: 48,
                            color: AppColors.paperDeep,
                            child: CachedNetworkImage(
                              imageUrl: item.resolvedImage,
                              fit: BoxFit.cover,
                              // 48px in the row, so a thumbnail-sized decode.
                              memCacheWidth: 144,
                              errorWidget: (context, error, stackTrace) =>
                                  const Icon(
                                    Icons.broken_image_outlined,
                                    size: 20,
                                  ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: AppTypography.headingSmall.copyWith(
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                'Quantity: ${item.quantity}',
                                style: AppTypography.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(item.itemTotal),
                          style: AppTypography.price.copyWith(fontSize: 14),
                        ),
                      ],
                    );
                  },
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Shipping Address & Payment Summary
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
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
                    Text(
                      'Delivery Address',
                      style: AppTypography.headingSmall.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 6),
                    if (order.address != null) ...[
                      Text(
                        order.address!.fullName,
                        style: AppTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        order.address!.phone,
                        style: AppTypography.bodySmall,
                      ),
                      Text(
                        '${order.address!.street}, ${order.address!.city} ${order.address!.postalCode}',
                        style: AppTypography.bodySmall,
                      ),
                      Text(
                        order.address!.country,
                        style: AppTypography.bodySmall,
                      ),
                    ] else
                      Text('Standard Shipping', style: AppTypography.bodySmall),

                    Divider(height: 24, color: AppColors.border),

                    Text(
                      'Payment Method',
                      style: AppTypography.headingSmall.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      order.paymentMethod == 'cod'
                          ? 'Cash on Delivery (COD)'
                          : 'JazzCash Mobile Wallet',
                      style: AppTypography.bodySmall,
                    ),

                    Divider(height: 24, color: AppColors.border),

                    Text(
                      'Payment Summary',
                      style: AppTypography.headingSmall.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 10),

                    // Each line is a value the order itself carries, so the
                    // figures a shopper sees here are the ones that were
                    // charged: subtotal, what was taken off, shipping, then the
                    // total. A server-side delivery charge that the bag never
                    // showed is visible on its own line for exactly that reason.
                    _summaryLine(
                      'Subtotal',
                      CurrencyFormatter.format(order.subtotal),
                    ),
                    if (order.discount > 0)
                      _summaryLine(
                        'Discount',
                        '-${CurrencyFormatter.format(order.discount)}',
                        valueColor: AppColors.success,
                      ),
                    _summaryLine(
                      'Shipping',
                      CurrencyFormatter.format(order.shippingFee),
                    ),
                    Divider(height: 16, color: AppColors.borderLight),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Paid', style: AppTypography.headingSmall),
                        Text(
                          CurrencyFormatter.format(order.total),
                          style: AppTypography.displayMedium.copyWith(
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Reorder button — re-adds every item to the bag at once.
              SizedBox(
                width: double.infinity,
                height: 52,
                child: PrimaryButton(
                  text: 'Reorder',
                  isExpanded: false,
                  onPressed: isCancelled || order.items.isEmpty
                      ? null
                      : () => _reorderAll(context, order),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  /// One label-and-value line in the payment summary.
  Widget _summaryLine(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodySmall),
          Text(
            value,
            style: AppTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  /// Re-adds every item from this order to the bag.
  Future<void> _reorderAll(BuildContext context, OrderModel order) async {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);

    int added = 0;
    for (final item in order.items) {
      final success = await cart.addToCart(
        item.productId,
        quantity: item.quantity,
        size: item.selectedSize,
        color: item.selectedColor,
        image: item.image,
        title: item.title,
        price: item.price,
      );
      if (success) added++;
    }

    if (!context.mounted) return;

    if (added == order.items.length) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('All ${order.items.length} items added to bag'),
          action: SnackBarAction(
            label: 'VIEW BAG',
            textColor: AppColors.terracotta,
            onPressed: () => Navigator.of(context).popUntil(
              (route) => route.settings.name == '/main',
            ),
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.pillRadius,
          ),
        ),
      );
    } else if (added > 0) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('$added of ${order.items.length} items added to bag'),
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
          content: Text(cart.errorMessage ?? 'Could not add items to bag'),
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
}

