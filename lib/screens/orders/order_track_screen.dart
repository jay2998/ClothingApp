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

  @override
  Widget build(BuildContext context) {
    final shipment = order.shipment;
    final isCancelled = order.status.toLowerCase() == 'cancelled';

    return Scaffold(
      backgroundColor: AppColors.linen,
      appBar: const AlminaAppBar(
        showLogo: false,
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
                  ],
                ),
              ),
            ],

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
}
