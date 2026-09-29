import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/cart/cart_item_tile.dart';
import '../../widgets/cart/free_shipping_progress.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/zeescents_app_bar.dart';
import '../../widgets/navigation/app_drawer.dart';
import '../checkout/checkout_screen.dart';

class CartScreen extends StatefulWidget {
  final VoidCallback onNavigateToShop;
  final Function(int)? onNavigateTab;

  const CartScreen({
    super.key,
    required this.onNavigateToShop,
    this.onNavigateTab,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _promoController = TextEditingController();

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _applyCoupon() async {
    final code = _promoController.text.trim();
    if (code.isEmpty) return;

    final cart = Provider.of<CartProvider>(context, listen: false);
    final success = await cart.applyPromo(code);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Promo code "$code" applied!'),
          backgroundColor: AppColors.success,
        ),
      );
      _promoController.clear();
    } else if (cart.promoError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(cart.promoError!),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final items = cart.items;

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: AppDrawer(onNavigateTab: widget.onNavigateTab),
      appBar: ZeeScentsAppBar(
        showLogo: true,
        showDrawerButton: true,
        onNavigateTab: widget.onNavigateTab,
      ),
      body: RefreshIndicator(
        color: AppColors.accentGold,
        backgroundColor: Colors.white,
        onRefresh: () => cart.fetchCart(),
        child: items.isEmpty
            ? CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              height: 80,
                              width: 80,
                              decoration: const BoxDecoration(
                                color: AppColors.surface,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.shopping_bag_outlined, size: 36, color: AppColors.textMuted),
                            ),
                            const SizedBox(height: 20),
                            Text('Your shopping bag is empty', style: AppTypography.headingMedium),
                            const SizedBox(height: 8),
                            Text(
                              'Explore our luxury clothing collection and discover timeless essentials for your wardrobe.',
                              style: AppTypography.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: widget.onNavigateToShop,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                              ),
                              child: const Text('Explore Collection'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Free Shipping Progress
                    FreeShippingProgress(currentSubtotal: cart.subtotal),
                    const SizedBox(height: 20),

                    // Items List with Real Image Cards
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: items.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return CartItemTile(
                          item: item,
                          onQuantityChanged: (q) => cart.updateQuantity(item.id, q),
                          onRemove: () => cart.removeItem(item.id),
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // Promo Code Section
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
                          Text('Have a promo code?', style: AppTypography.headingSmall.copyWith(fontSize: 14)),
                          const SizedBox(height: 10),
                          if (cart.appliedPromo != null) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.check_circle, color: AppColors.success, size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Code: ${cart.appliedPromo!.code}',
                                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.success),
                                    ),
                                  ],
                                ),
                                TextButton(
                                  onPressed: () => cart.removePromo(),
                                  child: const Text('Remove', style: TextStyle(color: AppColors.error)),
                                ),
                              ],
                            ),
                          ] else ...[
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _promoController,
                                    textCapitalization: TextCapitalization.characters,
                                    decoration: InputDecoration(
                                      hintText: 'Enter code (e.g. VELOUR10)',
                                      hintStyle: AppTypography.bodySmall,
                                      filled: true,
                                      fillColor: Colors.white,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(color: AppColors.border),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                ElevatedButton(
                                  onPressed: cart.isCheckingPromo ? null : _applyCoupon,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                  ),
                                  child: cart.isCheckingPromo
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                        )
                                      : const Text('Apply'),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Order Summary
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Order Summary', style: AppTypography.headingSmall),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Subtotal (${cart.itemCount} items)', style: AppTypography.bodyMedium),
                              Text(CurrencyFormatter.format(cart.subtotal), style: AppTypography.bodyMedium),
                            ],
                          ),
                          if (cart.discount > 0) ...[
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Discount (${cart.appliedPromo?.code ?? ""})', style: AppTypography.bodyMedium.copyWith(color: AppColors.success)),
                                Text('-${CurrencyFormatter.format(cart.discount)}', style: AppTypography.bodyMedium.copyWith(color: AppColors.success)),
                              ],
                            ),
                          ],
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Estimated Shipping', style: AppTypography.bodyMedium),
                              Text(
                                cart.shippingFee == 0 ? 'FREE' : CurrencyFormatter.format(cart.shippingFee),
                                style: AppTypography.bodyMedium.copyWith(
                                  color: cart.shippingFee == 0 ? AppColors.success : AppColors.textPrimary,
                                  fontWeight: cart.shippingFee == 0 ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(color: AppColors.borderLight),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Total', style: AppTypography.headingMedium),
                              Text(CurrencyFormatter.format(cart.grandTotal), style: AppTypography.headingMedium),
                            ],
                          ),
                          const SizedBox(height: 20),
                          CustomButton(
                            text: 'Proceed to Checkout',
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
      ),
    );
  }
}
