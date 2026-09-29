import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';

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
      'label': 'Order Placed',
      'icon': Icons.assignment_outlined,
      'desc': 'We have received your order and are reviewing it.',
    },
    {
      'key': 'processing',
      'label': 'Processing',
      'icon': Icons.inventory_2_outlined,
      'desc': 'Fragrance bottles are being carefully packed for shipment.',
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
      'desc': 'Your package has arrived. Enjoy your fragrance!',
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

  int _getCurrentStageIndex(String status) {
    final norm = status.toLowerCase();
    final idx = _statusFlow.indexWhere((s) => s['key'] == norm);
    return idx != -1 ? idx : 0;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    final order = _order;
    if (order == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
        body: const Center(child: Text('Order not found.')),
      );
    }

    final isCancelled = order.status.toLowerCase() == 'cancelled';
    final currentStage = _getCurrentStageIndex(order.status);
    final formattedDate = DateFormat('MMMM d, yyyy').format(order.date);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text('Order #${order.id}', style: AppTypography.headingMedium),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.accentGold,
        backgroundColor: Colors.white,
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
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(_statusFlow.length, (index) {
                    final stage = _statusFlow[index];
                    final isCompleted = index <= currentStage;
                    return Expanded(
                      child: Column(
                        children: [
                          Container(
                            height: 36,
                            width: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isCompleted ? AppColors.primary : Colors.black12,
                            ),
                            child: Icon(
                              stage['icon'] as IconData,
                              size: 18,
                              color: isCompleted ? Colors.white : Colors.black45,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            stage['label'] as String,
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 10,
                              fontWeight: isCompleted ? FontWeight.w700 : FontWeight.w400,
                              color: isCompleted ? AppColors.textPrimary : AppColors.textMuted,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }),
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
                  border: Border.all(color: AppColors.accentGold.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.local_shipping_outlined, color: AppColors.accentGold, size: 20),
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
              const SizedBox(height: 24),
            ],

            // Order Items
            Text('Items in Order', style: AppTypography.headingSmall),
            const SizedBox(height: 12),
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

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Paid', style: AppTypography.headingSmall),
                      Text(CurrencyFormatter.format(order.total), style: AppTypography.displayMedium.copyWith(fontSize: 18)),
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
}
