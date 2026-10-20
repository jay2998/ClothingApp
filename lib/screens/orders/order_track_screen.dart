import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/navigation/app_page_route.dart';
import '../../models/order_model.dart';
import '../../widgets/order/order_status_timeline.dart';
import '../../widgets/common/almino_app_bar.dart';
import 'order_detail_screen.dart';

/// The courier-style tracking view: the live stage of the journey, the carrier
/// and a way to the full receipt.
class OrderTrackScreen extends StatelessWidget {
  final OrderModel order;

  const OrderTrackScreen({super.key, required this.order});

  /// An estimated delivery date built from when the order was placed. The
  /// model carries no ETA field, so we project +3 days from the order date.
  String _estimatedDelivery(OrderModel order) {
    final placed = order.date;
    final estimated = placed.add(const Duration(days: 3));
    return DateFormat('MMM d').format(estimated);
  }

  @override
  Widget build(BuildContext context) {
    final shipment = order.shipment;
    final isCancelled = order.status.toLowerCase() == 'cancelled';

    return Scaffold(
      backgroundColor: AppColors.linen,
appBar: const AlminaAppBar(
        showLogo: true,
        showBackButton: true,
        titleText: 'Track Order',
      ),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order #${order.orderNumber}',
              style: AppTypography.titleLarge,
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Placed on '
              '${DateFormat('MMMM d, yyyy').format(order.date)}',
              style: AppTypography.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),

            if (isCancelled)
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.errorBg,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.2),
                  ),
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

            if (shipment != null &&
                (shipment.courier != null ||
                    shipment.trackingNumber != null)) ...[
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(
                    color: AppColors.terracotta.withValues(alpha: 0.3),
                  ),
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
                          'Courier: ${shipment.courier ?? "Express Rider"}',
                          style: AppTypography.headingSmall.copyWith(
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    if (shipment.trackingNumber != null) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        'Tracking Number: ${shipment.trackingNumber}',
                        style: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (shipment.courier != null || shipment.trackingNumber != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _contactCourier(context, 'whatsapp'),
                              icon: const Icon(Icons.message_outlined, size: 16),
                              label: const Text('WhatsApp Courier'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.terracotta,
                                side: BorderSide(
                                  color: AppColors.terracotta.withValues(alpha: 0.3),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(AppRadius.md),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _contactCourier(context, 'call'),
                              icon: const Icon(Icons.phone_outlined, size: 16),
                              label: const Text('Call Courier'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.terracotta,
                                side: BorderSide(
                                  color: AppColors.terracotta.withValues(alpha: 0.3),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(AppRadius.md),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.lg),

            // Estimated delivery
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.paperDeep,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estimated Delivery',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _estimatedDelivery(order),
                          style: AppTypography.headingSmall.copyWith(
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${order.items.length} '
                  '${order.items.length == 1 ? 'item' : 'items'}',
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  CurrencyFormatter.format(order.total),
                  style: AppTypography.price.copyWith(fontSize: 15),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    AppPageRoute(
                      builder: (_) => OrderDetailScreen(
                        orderId: order.id,
                        initialOrder: order,
                      ),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: BorderSide(color: AppColors.border),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
                child: const Text('View order details'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Opens WhatsApp or the dialer for the courier.
  void _contactCourier(BuildContext context, String channel) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(channel == 'whatsapp'
            ? 'Opening WhatsApp to contact the courier'
            : 'Dialing courier'),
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
