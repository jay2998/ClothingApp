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
import '../../widgets/common/almino_app_bar.dart';
import '../../widgets/common/stitch_divider.dart';
import '../../widgets/common/app_loading_line.dart';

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

  final List<Map<String, dynamic>> _statusFlow = [
    {
      'key': 'pending',
      'label': 'Order placed',
      'icon': Icons.assignment_outlined,
      'desc': 'We have received your order and are reviewing it.',
    },
    {
      'key': 'processing',
      'label': 'Processing',
      'icon': Icons.inventory_2_outlined,
      'desc': 'Your pieces are being carefully packed for shipment.',
    },
    {
      'key': 'shipped',
      'label': 'Shipped',
      'icon': Icons.local_shipping_outlined,
      'desc': 'Your order has left our facility and is on its way.',
    },
    {
      'key': 'delivered',
      'label': 'Delivered',
      'icon': Icons.check_circle_outline_rounded,
      'desc': 'Your package has arrived. Enjoy your new pieces!',
    },
  ];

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

  /// One dot-and-connector row of the order timeline.
  Widget _buildTimelineStep({
    required Map<String, dynamic> stage,
    required bool isCurrent,
    required bool isCompleted,
    required bool isLast,
  }) {
    final isDone = isCompleted || isCurrent;
    final dotColor = isDone ? AppColors.primary : AppColors.border;
    final iconColor = isDone ? AppColors.textLight : AppColors.textMuted;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Rail
          Column(
            children: [
              Container(
                height: 28,
                width: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dotColor,
                  border: isCurrent
                      ? Border.all(color: AppColors.terracotta, width: 2)
                      : null,
                ),
                alignment: Alignment.center,
                child: Icon(
                  isCompleted
                      ? Icons.check_rounded
                      : stage['icon'] as IconData,
                  size: 15,
                  color: iconColor,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1.5,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: isCompleted
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    stage['label'] as String,
                    style: AppTypography.titleSmall.copyWith(
                      fontSize: 14,
                      color: isDone
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isCurrent
                        ? (stage['desc'] as String)
                        : isCompleted
                            ? 'Completed'
                            : 'Pending',
                    style: AppTypography.caption.copyWith(
                      color: isDone
                          ? AppColors.textSecondary
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  int _getCurrentStageIndex(String status) {
    final norm = status.toLowerCase();
    final idx = _statusFlow.indexWhere((s) => s['key'] == norm);
    return idx != -1 ? idx : 0;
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
              Text(
                'Loading your order',
                style: AppTypography.caption,
              ),
            ],
          ),
        ),
      );
    }

    final order = _order;
    if (order == null) {
      return Scaffold(
        backgroundColor: AppColors.linen,
        appBar: const AlminaAppBar(
          showLogo: false,
          showBackButton: true,
          showWishlistBadge: false,
          showCartBadge: false,
          showDivider: false,
        ),
        body: const Center(child: Text('Order not found.')),
      );
    }

    final isCancelled = order.status.toLowerCase() == 'cancelled';
    final currentStage = _getCurrentStageIndex(order.status);
    final formattedDate = DateFormat('MMMM d, yyyy').format(order.date);

    return Scaffold(
      backgroundColor: AppColors.linen,
      appBar: AlminaAppBar(
        showLogo: false,
        showBackButton: true,
        showWishlistBadge: false,
        showCartBadge: false,
        titleText: 'Order #${order.id}',
      ),
      body: RefreshIndicator(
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
            const SizedBox(height: 24),

            // Status Progress Bar
            if (isCancelled)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.errorBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.cancel_outlined, color: AppColors.error, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'This order has been cancelled.',
                        style: AppTypography.bodyMedium.copyWith(color: AppColors.error, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order timeline', style: AppTypography.titleLarge),
                    const SizedBox(height: AppSpacing.md),
                    for (int i = 0; i < _statusFlow.length; i++)
                      _buildTimelineStep(
                        stage: _statusFlow[i],
                        isCurrent: i == currentStage,
                        isCompleted: i < currentStage,
                        isLast: i == _statusFlow.length - 1,
                      ),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            // Courier Tracking Action
            if (order.shipment != null && order.shipment!.trackingNumber != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.terracotta.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.local_shipping_outlined, color: AppColors.terracotta, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Courier: ${order.shipment!.courier ?? "Express Rider"}',
                          style: AppTypography.headingSmall.copyWith(fontSize: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tracking Number: ${order.shipment!.trackingNumber}',
                      style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600),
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
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: order.items.length,
                separatorBuilder: (context, index) => const Divider(height: 20, color: AppColors.border),
                itemBuilder: (context, index) {
                  final item = order.items[index];
                  return Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          height: 54,
                          width: 48,
                          color: Colors.white,
                          child: CachedNetworkImage(
                            imageUrl: item.resolvedImage,
                            fit: BoxFit.cover,
                            errorWidget: (context, error, stackTrace) => const Icon(Icons.broken_image_outlined, size: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.title, style: AppTypography.headingSmall.copyWith(fontSize: 13)),
                            Text('Quantity: ${item.quantity}', style: AppTypography.bodySmall),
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

            const SizedBox(height: 24),

            // Shipping Address & Payment Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Delivery Address', style: AppTypography.headingSmall.copyWith(fontSize: 14)),
                  const SizedBox(height: 6),
                  if (order.address != null) ...[
                    Text(order.address!.fullName, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                    Text(order.address!.phone, style: AppTypography.bodySmall),
                    Text('${order.address!.street}, ${order.address!.city} ${order.address!.postalCode}', style: AppTypography.bodySmall),
                    Text(order.address!.country, style: AppTypography.bodySmall),
                  ] else
                    Text('Standard Shipping', style: AppTypography.bodySmall),

                  const Divider(height: 24, color: AppColors.border),

                  Text('Payment Method', style: AppTypography.headingSmall.copyWith(fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(
                    order.paymentMethod == 'cod' ? 'Cash on Delivery (COD)' : 'JazzCash Mobile Wallet',
                    style: AppTypography.bodySmall,
                  ),

const Divider(height: 24, color: AppColors.border),

                  Text('Payment Summary', style: AppTypography.headingSmall.copyWith(fontSize: 14)),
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
                  const Divider(height: 16, color: AppColors.borderLight),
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
            const SizedBox(height: 30),
          ],
        ),
      ),
    ),
  );
}

/// One label-and-value line in the payment summary.
  Widget _summaryLine(
    String label,
    String value, {
    Color? valueColor,
  }) {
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
}
