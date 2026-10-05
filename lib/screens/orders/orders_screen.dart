import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../widgets/common/almino_app_bar.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/atelier_empty_state.dart';
import '../../widgets/common/trending_carousel.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';
import '../shop/product_detail_screen.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  static Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return AppColors.success;
      case 'shipped':
        return AppColors.info;
      case 'processing':
        return AppColors.warning;
      case 'cancelled':
        return AppColors.error;
      case 'pending':
        return AppColors.accentGoldDark;
      default:
        return AppColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);

    if (!auth.isAuthenticated) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        appBar: const AlminaAppBar(
          showLogo: false,
          showBackButton: true,
          showWishlistBadge: false,
          showCartBadge: false,
          titleText: 'My Orders',
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  size: 48,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Sign in to view orders', style: AppTypography.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Access your order history, receipts and real-time courier tracking.',
                  style: AppTypography.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  text: 'Sign in',
                  isExpanded: false,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }

    final orders = orderProvider.orders;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AlminaAppBar(
        showLogo: false,
        showBackButton: true,
        showWishlistBadge: false,
        showCartBadge: false,
        titleText: 'My Orders',
      ),
      body: RefreshIndicator(
        color: AppColors.terracotta,
        backgroundColor: AppColors.surface,
        onRefresh: () => orderProvider.fetchOrders(),
        // Skeleton while loading, then a real error with Retry, and only an
        // empty state once a load has actually come back with nothing.
        child: orderProvider.isLoading
            ? _buildSkeletonList()
            : orderProvider.errorMessage != null
                ? _buildErrorState(context, orderProvider)
                : orders.isEmpty
                    ? _buildEmptyState(context)
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(AppSpacing.md),
                        itemCount: orders.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          return _buildOrderCard(context, order);
                        },
                      ),
      ),
    );
  }

  /// Placeholder rows shown while the first load is in flight.
  Widget _buildSkeletonList() {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: 4,
      separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) => Container(
        height: 124,
        decoration: BoxDecoration(
          color: AppColors.skeleton,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
    );
  }

  /// Shown when the load failed, with a way to try again.
  Widget _buildErrorState(BuildContext context, OrderProvider provider) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        SizedBox(height: MediaQuery.sizeOf(context).height * 0.2),
        AtelierEmptyState(
          title: 'Could not load your orders',
          message: provider.errorMessage ??
              'Something went wrong while fetching your orders.',
          actionLabel: 'Retry',
          onAction: () => provider.fetchOrders(),
        ),
      ],
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    final statusColor = _statusColor(order.status);
    final formattedDate = DateFormat('MMMM d, yyyy').format(order.date);

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  OrderDetailScreen(orderId: order.id, initialOrder: order),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Order #${order.id}',
                    style: AppTypography.titleSmall.copyWith(fontSize: 14),
                  ),
                  _StatusPill(
                    label: order.status,
                    color: statusColor,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '$formattedDate · ${order.items.length} '
                '${order.items.length == 1 ? 'item' : 'items'}',
                style: AppTypography.caption,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Divider(height: 1, color: AppColors.borderLight),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    CurrencyFormatter.format(order.total),
                    style: AppTypography.price.copyWith(fontSize: 15),
                  ),
                  Row(
                    children: [
                      Text(
                        'View details',
                        style: AppTypography.buttonSmall.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 16,
                        color: AppColors.textPrimary,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: AtelierEmptyState(
            title: 'No orders yet',
            message:
                'When you place an order it will appear here with live tracking.',
          ),
        ),
        SliverToBoxAdapter(
          child: TrendingCarousel(
            onOpen: (product) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductDetailScreen(product: product),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Colour-coded status pill: a dot plus the status name.
class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 6,
            width: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label.toUpperCase(),
            style: AppTypography.badge.copyWith(color: color, fontSize: 9.5),
          ),
        ],
      ),
    );
  }
}
