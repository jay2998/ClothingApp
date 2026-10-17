import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/navigation/app_page_route.dart';
import '../../models/cart_model.dart';
import '../../models/order_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/common/almino_app_bar.dart';
import '../../widgets/common/empty_illustrations.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/trending_carousel.dart';
import '../../widgets/common/app_refresh_indicator.dart';
import '../auth/login_screen.dart';
import '../info/contact_screen.dart';
import '../shop/product_detail_screen.dart';
import 'order_detail_screen.dart';
import 'order_track_screen.dart';

class OrdersScreen extends StatelessWidget {
  /// Sends the shopper to the collection from an empty order history. When
  /// null, the empty state simply offers no way out.
  final VoidCallback? onBrowseCollection;

  const OrdersScreen({super.key, this.onBrowseCollection});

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
          titleText: 'My Orders',
        ),
        body: EmptyState(
          illustration: const FoldedGarmentEmpty(),
          title: 'Sign in to view orders',
          message: 'Access your order history, receipts and real-time courier tracking.',
          actionLabel: 'Sign in',
          onAction: () {
            Navigator.push(
              context,
              AppPageRoute(builder: (_) => const LoginScreen()),
            );
          },
        ),
      );
    }

    final orders = orderProvider.orders;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AlminaAppBar(
        showLogo: false,
        showBackButton: true,
        titleText: 'My Orders',
      ),
      // Skeleton while loading, then a failure with Retry, and only an empty
      // state once a load has actually come back with nothing.
      body: AppRefreshIndicator(
        color: AppColors.terracotta,
        backgroundColor: AppColors.surface,
        onRefresh: () => orderProvider.fetchOrders(),
        child: orderProvider.isLoading
            ? _buildSkeletonList()
            : orderProvider.loadError != OrderLoadError.none ||
                  orderProvider.errorMessage != null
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

  /// Placeholder cards shown while the first load is in flight.
  Widget _buildSkeletonList() {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: 4,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) => Container(
        key: ValueKey('order-skeleton-card-$index'),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _skeletonBlock(width: 110, height: 14),
                _skeletonBlock(width: 72, height: 20, radius: AppRadius.pill),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            _skeletonBlock(width: 150, height: 10),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                _skeletonBlock(width: 46, height: 46, radius: AppRadius.sm),
                const SizedBox(width: 6),
                _skeletonBlock(width: 46, height: 46, radius: AppRadius.sm),
                const SizedBox(width: 6),
                _skeletonBlock(width: 46, height: 46, radius: AppRadius.sm),
              ],
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Divider(height: 1, color: AppColors.borderLight),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _skeletonBlock(width: 70, height: 14),
                _skeletonBlock(width: 92, height: 32, radius: AppRadius.pill),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _skeletonBlock({
    required double width,
    required double height,
    double radius = AppRadius.sm,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.skeleton,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  /// A failed load, reading as either an offline moment or a server hiccup.
  Widget _buildErrorState(BuildContext context, OrderProvider provider) {
    final isNetwork = provider.loadError == OrderLoadError.network;
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            illustration: isNetwork
                ? const CloudOfflineEmpty()
                : const ParcelSnagEmpty(),
            title: isNetwork
                ? "You're offline"
                : 'Something went wrong on our side',
            message: isNetwork
                ? "We couldn't reach our servers to load your orders. "
                      'Check your connection and try again.'
                : "We couldn't load your order history. "
                      'Please try again in a moment.',
            actionLabel: 'Retry',
            onAction: () => provider.fetchOrders(),
            secondaryLabel: isNetwork ? null : 'Contact support',
            onSecondary: isNetwork
                ? null
                : () {
                    Navigator.push(
                      context,
                      AppPageRoute(builder: (_) => const ContactScreen()),
                    );
                  },
          ),
        ),
      ],
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    final statusColor = _statusColor(order.status);
    final formattedDate = DateFormat('MMM d, yyyy').format(order.date);
    final items = order.items;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () {
          Navigator.push(
            context,
            AppPageRoute(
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
                  Expanded(
                    child: Text(
                      'Order #${order.orderNumber}',
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleSmall.copyWith(fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  _StatusPill(label: order.status, color: statusColor),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '$formattedDate · ${items.length} '
                '${items.length == 1 ? 'item' : 'items'}',
                style: AppTypography.caption,
              ),
              if (items.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                _ThumbnailStrip(items: items),
              ],
              Padding(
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
                  SizedBox(
                    height: 34,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          AppPageRoute(
                            builder: (_) => OrderTrackScreen(order: order),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Track order',
                        style: AppTypography.buttonSmall,
                      ),
                    ),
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
          child: EmptyState(
            illustration: const FoldedGarmentEmpty(),
            title: 'No orders yet',
            message: 'When you place an order it will appear here with live tracking.',
            actionLabel: onBrowseCollection == null ? null : 'Start shopping',
            onAction: onBrowseCollection,
          ),
        ),
        SliverToBoxAdapter(
          child: TrendingCarousel(
            onOpen: (product) {
              Navigator.push(
                context,
                AppPageRoute(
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

/// A row of the first few line-item thumbnails, with a count for the rest.
class _ThumbnailStrip extends StatelessWidget {
  final List<CartItemModel> items;

  const _ThumbnailStrip({required this.items});

  @override
  Widget build(BuildContext context) {
    final shown = items.take(3).toList();
    final extra = items.length - shown.length;

    return Row(
      children: [
        for (final item in shown) ...[
          _Thumb(item: item),
          if (item != shown.last) const SizedBox(width: 6),
        ],
        if (extra > 0) ...[
          const SizedBox(width: 6),
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.paperDeep,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(
              '+$extra',
              style: AppTypography.caption.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// One 46px square thumbnail; bundled fallbacks stay out of the network cache.
class _Thumb extends StatelessWidget {
  final CartItemModel item;

  const _Thumb({required this.item});

  @override
  Widget build(BuildContext context) {
    final url = item.resolvedImage;
    final fallback = Container(
      width: 46,
      height: 46,
      color: AppColors.paperDeep,
      alignment: Alignment.center,
      child: Icon(
        Icons.checkroom_outlined,
        size: 18,
        color: AppColors.textMuted,
      ),
    );

    final child = url.startsWith('http')
        ? CachedNetworkImage(
            imageUrl: url,
            width: 46,
            height: 46,
            fit: BoxFit.cover,
            // A 46px thumbnail in a list of them — decoded at thumbnail size,
            // not at the size the photograph was uploaded.
            memCacheWidth: 138,
            errorWidget: (context, url, error) => fallback,
          )
        : fallback;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: child,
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


