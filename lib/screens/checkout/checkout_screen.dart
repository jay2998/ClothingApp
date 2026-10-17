import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/validators.dart';
import '../../core/navigation/app_page_route.dart';
import '../../models/order_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/checkout_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/almino_app_bar.dart';
import '../../widgets/common/stitch_divider.dart';
import '../../widgets/common/bottom_sheet_entrance.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const List<String> _steps = ['Shipping', 'Payment', 'Review'];

  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _postalController = TextEditingController();

  final _mobileController = TextEditingController();
  final _cnicController = TextEditingController();

  /// Which step of the indicator is current.
  int _step = 0;

  @override
  void dispose() {
    _scrollController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _postalController.dispose();
    _mobileController.dispose();
    _cnicController.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    setState(() => _step = step);

    // Bring the matching section into view.
    final target = switch (step) {
      0 => 0.0,
      1 =>
        _scrollController.hasClients
            ? (_scrollController.position.maxScrollExtent * 0.55)
            : 0.0,
      _ =>
        _scrollController.hasClients
            ? _scrollController.position.maxScrollExtent
            : 0.0,
    };

    _scrollController.animateTo(
      target.clamp(
        0.0,
        _scrollController.hasClients
            ? _scrollController.position.maxScrollExtent
            : 0.0,
      ),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.user != null) {
      _nameController.text = auth.user!.fullName;
      _emailController.text = auth.user!.email;
      if (auth.user!.phone != null) _phoneController.text = auth.user!.phone!;
    }
  }

  void _onReviewAndPlace() {
    if (!_formKey.currentState!.validate()) return;

    final checkout = Provider.of<CheckoutProvider>(context, listen: false);

    checkout.setAddressFields(
      fullName: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      street: _streetController.text,
      city: _cityController.text,
      postalCode: _postalController.text,
    );

    if (checkout.paymentMethod == 'jazzcash') {
      if (_mobileController.text.trim().isEmpty ||
          _cnicController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please enter your JazzCash account number and CNIC digits.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      checkout.setWalletFields(
        mobile: _mobileController.text,
        cnic: _cnicController.text,
      );
    }

    _showOrderReviewDialog();
  }

  void _showOrderReviewDialog() {
    final checkout = Provider.of<CheckoutProvider>(context, listen: false);
    final cart = Provider.of<CartProvider>(context, listen: false);

    setState(() => _step = 2);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final items = cart.items;
            return BottomSheetEntrance(
              child: Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 24,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Handle
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    height: 4,
                    width: 40,
                    decoration: BoxDecoration(
                      color: AppColors.lineStrong,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),

                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Review Your Order',
                              style: AppTypography.headingMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Please verify all details before confirming',
                              style: AppTypography.bodySmall,
                            ),
                          ],
                        ),
                        IconButton(
                          tooltip: 'Close order review',
                          icon: const Icon(Icons.close_rounded, size: 20),
                          onPressed: () => Navigator.pop(bottomSheetContext),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: AppColors.borderLight),

                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Items
                          Text(
                            'Items (${cart.itemCount})',
                            style: AppTypography.headingSmall.copyWith(
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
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
                              itemCount: items.length,
                              separatorBuilder: (context, index) =>
                                  Divider(
                                    height: 16,
                                    color: AppColors.borderLight,
                                  ),
                              itemBuilder: (context, index) {
                                final it = items[index];
                                return Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: Container(
                                        height: 44,
                                        width: 40,
                                        color: AppColors.paperDeep,
                                        child: CachedNetworkImage(
                                          imageUrl: it.resolvedImage,
                                          fit: BoxFit.cover,
                                          // A 40px row swatch must not hold
                                          // the full-size photograph.
                                          memCacheWidth: 120,
                                          errorWidget:
                                              (context, error, stackTrace) =>
                                                  const Icon(
                                                    Icons.broken_image,
                                                    size: 16,
                                                  ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            it.title,
                                            style: AppTypography.headingSmall
                                                .copyWith(fontSize: 12),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            'Qty: ${it.quantity} · Size: ${it.selectedSize ?? "M"}',
                                            style: AppTypography.bodySmall
                                                .copyWith(fontSize: 11),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      CurrencyFormatter.format(it.itemTotal),
                                      style: AppTypography.price.copyWith(
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),

                          const SizedBox(height: 18),

                          // Deliver to
                          Text(
                            'Shipping Address',
                            style: AppTypography.headingSmall.copyWith(
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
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
                                    _nameController.text,
                                    style: AppTypography.bodyMedium.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${_streetController.text}, ${_cityController.text} ${_postalController.text}',
                                    style: AppTypography.bodySmall,
                                  ),
                                  Text(
                                    'Phone: ${_phoneController.text} · ${_emailController.text}',
                                    style: AppTypography.bodySmall,
                                  ),
                                ],
                              ),
                            ),

                          const SizedBox(height: 18),

                          // Payment Method
                          Text(
                            'Payment Method',
                            style: AppTypography.headingSmall.copyWith(
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.borderLight),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  checkout.paymentMethod == 'jazzcash'
                                      ? Icons.account_balance_wallet_outlined
                                      : Icons.payments_outlined,
                                  color: AppColors.terracotta,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        checkout.paymentMethod == 'jazzcash'
                                            ? 'JazzCash Mobile Wallet'
                                            : 'Cash on Delivery (COD)',
                                        style: AppTypography.bodyMedium
                                            .copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      if (checkout.paymentMethod == 'jazzcash')
                                        Text(
                                          '${_mobileController.text} · CNIC ••••${_cnicController.text.length >= 2 ? _cnicController.text.substring(_cnicController.text.length - 2) : ""}',
                                          style: AppTypography.bodySmall,
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),

                          // Totals Summary
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceAlt,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Subtotal',
                                      style: AppTypography.bodySmall,
                                    ),
                                    Text(
                                      CurrencyFormatter.format(cart.subtotal),
                                      style: AppTypography.bodySmall,
                                    ),
                                  ],
                                ),
                                if (cart.discount > 0) ...[
                                  const SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Discount',
                                        style: AppTypography.bodySmall.copyWith(
                                          color: AppColors.success,
                                        ),
                                      ),
                                      Text(
                                        '-${CurrencyFormatter.format(cart.discount)}',
                                        style: AppTypography.bodySmall.copyWith(
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Shipping',
                                      style: AppTypography.bodySmall,
                                    ),
                                    Text(
                                      // FREE only when the provider says the
                                      // order qualifies for free shipping.
                                      cart.qualifiesForFreeShipping
                                          ? 'FREE'
                                          : CurrencyFormatter.format(
                                              cart.shippingFee,
                                            ),
                                      style: AppTypography.bodySmall,
                                    ),
                                  ],
                                ),
                                Divider(
                                  height: 16,
                                  color: AppColors.border,
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Total Payable',
                                      style: AppTypography.headingSmall,
                                    ),
                                    Text(
                                      CurrencyFormatter.format(cart.grandTotal),
                                      style: AppTypography.displayMedium
                                          .copyWith(fontSize: 16),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Action Button
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: CustomButton(
                      text: checkout.paymentMethod == 'cod'
                          ? 'Confirm & Place Order'
                          : 'Confirm & Pay ${CurrencyFormatter.format(cart.grandTotal)}',
                      isLoading: checkout.isLoading,
                      onPressed: () async {
                        Navigator.pop(bottomSheetContext);
                        _executeFinalOrderPlacement();
                      },
                    ),
                  ),
                ],
              ),
            ));
          },
        );
      },
    );
  }

  void _executeFinalOrderPlacement() async {
    final checkout = Provider.of<CheckoutProvider>(context, listen: false);
    final cart = Provider.of<CartProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    final order = await checkout.placeOrder(cartProvider: cart);

    if (!mounted) return;

    if (order != null) {
      // Refresh order list in background
      orderProvider.fetchOrders();

      if (checkout.paymentMethod == 'cod') {
        Navigator.pushReplacement(
          context,
          AppPageRoute(builder: (_) => OrderSuccessScreen(order: order)),
        );
      } else {
        // JazzCash flow
        if (checkout.jazzCashDemo) {
          _showJazzCashMpinDemoDialog(order);
        } else {
          _handleLiveJazzCashDebit(order);
        }
      }
    } else {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  checkout.errorMessage ?? 'Could not place order. Please check your details and try again.',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  void _handleLiveJazzCashDebit(OrderModel order) async {
    final checkout = Provider.of<CheckoutProvider>(context, listen: false);
    final success = await checkout.processJazzCashCharge(
      orderId: order.id,
      paymentToken: checkout.placedSession?.paymentToken,
      mobile: _mobileController.text,
      cnic: _cnicController.text,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pushReplacement(
        context,
        AppPageRoute(builder: (_) => OrderSuccessScreen(order: order)),
      );
    } else {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            checkout.errorMessage ?? 'JazzCash payment could not be completed.',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showJazzCashMpinDemoDialog(OrderModel order) {
    final checkout = Provider.of<CheckoutProvider>(context, listen: false);
    String enteredPin = '';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              contentPadding: EdgeInsets.zero,
              content: Container(
                width: 320,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      child: const Text(
                        'SIMULATED HANDSET · DEMO ONLY',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.jazzCashYellow,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      color: AppColors.jazzCashRed,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'JazzCash',
                                  style: TextStyle(
                                    color: AppColors.jazzCashRed,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Payment Request',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            _mobileController.text,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        children: [
                          Text(
                            'Order #${order.id}',
                            style: AppTypography.bodySmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            CurrencyFormatter.format(order.total),
                            style: AppTypography.displayMedium.copyWith(
                              fontSize: 22,
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Enter your 4-digit MPIN to approve',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(4, (i) {
                              return Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                height: 12,
                                width: 12,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: i < enteredPin.length
                                      ? Colors.black87
                                      : Colors.grey.shade300,
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Numeric keypad
                          GridView.count(
                            crossAxisCount: 3,
                            shrinkWrap: true,
                            childAspectRatio: 1.6,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: 6,
                            crossAxisSpacing: 6,
                            children: [
                              ...[
                                '1',
                                '2',
                                '3',
                                '4',
                                '5',
                                '6',
                                '7',
                                '8',
                                '9',
                              ].map((n) {
                                return InkWell(
                                  onTap: () async {
                                    if (enteredPin.length < 4) {
                                      setDialogState(() => enteredPin += n);
                                      if (enteredPin.length == 4) {
                                        final parentNavigator = Navigator.of(
                                          context,
                                        );
                                        Navigator.pop(dialogCtx);
                                        final approved = await checkout
                                            .approveDemoMpin(
                                              order.id,
                                              checkout
                                                  .placedSession
                                                  ?.paymentToken,
                                              enteredPin,
                                            );
                                        if (mounted && approved) {
                                          parentNavigator.pushReplacement(
                                            AppPageRoute(
                                              builder: (_) =>
                                                  OrderSuccessScreen(
                                                    order: order,
                                                  ),
                                            ),
                                          );
                                        }
                                      }
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceMuted,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      n,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              const SizedBox.shrink(),
                              InkWell(
                                onTap: () {
                                  if (enteredPin.length < 4) {
                                    setDialogState(() => enteredPin += '0');
                                  }
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceMuted,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  alignment: Alignment.center,
                                  child: const Text(
                                    '0',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  if (enteredPin.isNotEmpty) {
                                    setDialogState(
                                      () => enteredPin = enteredPin.substring(
                                        0,
                                        enteredPin.length - 1,
                                      ),
                                    );
                                  }
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceMuted,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.backspace_outlined,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(dialogCtx);
                              checkout.cancelDemoMpin(
                                order.id,
                                checkout.placedSession?.paymentToken,
                              );
                            },
                            child: const Text(
                              'Cancel Payment',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final checkout = Provider.of<CheckoutProvider>(context);
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.linen,
      appBar: const AlminaAppBar(
        showLogo: false,
        showBackButton: true,
        titleText: 'Checkout',
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step indicator
              _buildStepIndicator(),
              const SizedBox(height: AppSpacing.lg),

              if (checkout.errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.errorBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 18,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          checkout.errorMessage!,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Shipping Details Section
              const StitchDivider(),
              const SizedBox(height: AppSpacing.lg),
              Text('Shipping Address', style: AppTypography.titleLarge),
              const SizedBox(height: AppSpacing.md),

              CustomTextField(
                controller: _nameController,
                label: 'Full Name',
                hintText: 'Full name',
                validator: (v) => Validators.validateRequired(v, 'Full Name'),
                autovalidate: true,
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _emailController,
                      label: 'Email',
                      hintText: 'name@example.com',
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.validateEmail,
                      autovalidate: true,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: CustomTextField(
                      controller: _phoneController,
                      label: 'Phone Number',
                      hintText: '0300 1234567',
                      keyboardType: TextInputType.phone,
                      validator: Validators.validatePhone,
                      autovalidate: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              CustomTextField(
                controller: _streetController,
                label: 'Street Address',
                hintText: 'House #, Street, Area',
                validator: (v) =>
                    Validators.validateRequired(v, 'Street Address'),
                autovalidate: true,
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _cityController,
                      label: 'City',
                      hintText: 'Lahore, Karachi, Islamabad...',
                      validator: (v) => Validators.validateRequired(v, 'City'),
                      autovalidate: true,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: CustomTextField(
                      controller: _postalController,
                      label: 'Postal Code',
                      hintText: '54000',
                      validator: (v) =>
                          Validators.validateRequired(v, 'Postal Code'),
                      autovalidate: true,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),
              const StitchDivider(),
              const SizedBox(height: AppSpacing.lg),

              // Payment Method Section
              const StitchDivider(),
              const SizedBox(height: AppSpacing.lg),
              Text('Payment Method', style: AppTypography.titleLarge),
              const SizedBox(height: AppSpacing.md),

              // COD Option
              _paymentOption(
                id: 'cod',
                title: 'Cash on Delivery (COD)',
                subtitle: 'Pay with cash upon package arrival at your doorstep',
                icon: Icons.payments_outlined,
                selectedId: checkout.paymentMethod,
                onTap: () {
                  checkout.setPaymentMethod('cod');
                  setState(() => _step = 1);
                },
              ),
              const SizedBox(height: 10),

              // JazzCash Option
              _paymentOption(
                id: 'jazzcash',
                title: 'JazzCash Mobile Wallet',
                subtitle: checkout.jazzCashOnline
                    ? (checkout.jazzCashDemo
                          ? 'Simulated gateway — demo wallet available'
                          : 'Instant debit with mobile number and MPIN')
                    : 'Currently offline or under maintenance',
                icon: Icons.account_balance_wallet_outlined,
                selectedId: checkout.paymentMethod,
                disabled: !checkout.jazzCashOnline,
                onTap: () {
                  if (checkout.jazzCashOnline) {
                    checkout.setPaymentMethod('jazzcash');
                    setState(() => _step = 1);
                  }
                },
              ),

              if (checkout.paymentMethod == 'jazzcash') ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'JazzCash Account Details',
                            style: AppTypography.headingSmall.copyWith(
                              fontSize: 14,
                            ),
                          ),
                          if (checkout.demoMobile != null)
                            GestureDetector(
                              onTap: () {
                                _mobileController.text = checkout.demoMobile!;
                                if (checkout.demoCnic != null) {
                                  _cnicController.text = checkout.demoCnic!;
                                }
                                checkout.fillDemoWallet();
                              },
                              child: Text(
                                'Fill Demo Wallet',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.terracotta,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: _mobileController,
                        label: 'JazzCash Mobile Number',
                        hintText: '03001234567',
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: _cnicController,
                        label: 'Last 6 digits of CNIC',
                        hintText: '123456',
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.lg),
              const StitchDivider(),
              const SizedBox(height: AppSpacing.lg),

              // Collapsible order summary
              _buildOrderSummary(cart),

              const SizedBox(height: AppSpacing.lg),

              // Clear final total
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Total payable',
                            style: AppTypography.overline.copyWith(
                              color: AppColors.accentGold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Inclusive of all taxes',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textLight.withValues(alpha: 0.7),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        CurrencyFormatter.format(cart.grandTotal),
                        style: AppTypography.priceLarge.copyWith(
                          color: AppColors.textLight,
                          fontSize: 22,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              CustomButton(
                text:
                    'Review Order · ${CurrencyFormatter.format(cart.grandTotal)}',
                isLoading: checkout.isLoading,
                onPressed: _onReviewAndPlace,
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderSummary(CartProvider cart) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: false,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape: const Border(),
          collapsedShape: const Border(),
          iconColor: AppColors.textPrimary,
          collapsedIconColor: AppColors.textMuted,
          title: Text(
            'Order summary',
            style: AppTypography.titleSmall.copyWith(fontSize: 15),
          ),
          subtitle: Text(
            'Items (${cart.itemCount})',
            style: AppTypography.caption,
          ),
          trailing: IconTheme(
            data: IconThemeData(size: 20, color: AppColors.textMuted),
            child: Text(
              CurrencyFormatter.format(cart.subtotal),
              style: AppTypography.buttonSmall,
            ),
          ),
          children: [
            _summaryRow(
              'Items (${cart.itemCount})',
              CurrencyFormatter.format(cart.subtotal),
            ),
            if (cart.discount > 0)
              _summaryRow(
                'Promo Discount',
                '-${CurrencyFormatter.format(cart.discount)}',
                valueColor: AppColors.success,
              ),
            _summaryRow(
              'Shipping',
              // FREE only when the provider says the order qualifies; any
              // other zero fee still shows the amount.
              cart.qualifiesForFreeShipping
                  ? 'FREE'
                  : CurrencyFormatter.format(cart.shippingFee),
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(height: 1, color: AppColors.border),
            ),
            _summaryRow(
              'Total',
              CurrencyFormatter.format(cart.grandTotal),
              emphasise: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    Color? valueColor,
    bool emphasise = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: emphasise
                ? AppTypography.titleSmall.copyWith(fontSize: 14)
                : AppTypography.bodySmall,
          ),
          Text(
            value,
            style: emphasise
                ? AppTypography.price.copyWith(fontSize: 15)
                : AppTypography.bodySmall.copyWith(
                    color: valueColor ?? AppColors.textPrimary,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      children: [
        for (int i = 0; i < _steps.length; i++) ...[
          if (i > 0)
            Expanded(
              child: Container(
                height: 1,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                color: i <= _step ? AppColors.link : AppColors.borderLight,
              ),
            ),
          Flexible(
            child: GestureDetector(
              onTap: () => _goToStep(i),
              behavior: HitTestBehavior.opaque,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 26,
                    width: 26,
                    decoration: BoxDecoration(
                      color: i <= _step ? AppColors.cta : AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: i <= _step
                            ? AppColors.link
                            : AppColors.border,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: i < _step
                        ? const Icon(
                            Icons.check,
                            size: 14,
                            color: AppColors.textLight,
                          )
                        : Text(
                            '${i + 1}',
                            style: AppTypography.badge.copyWith(
                              fontSize: 11,
                              color: i == _step
                                  ? AppColors.textLight
                                  : AppColors.textMuted,
                            ),
                          ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _steps[i],
                    style: AppTypography.caption.copyWith(
                      fontSize: 11,
                      color: i == _step
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                      fontWeight: i == _step
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _paymentOption({
    required String id,
    required String title,
    required String subtitle,
    required IconData icon,
    required String selectedId,
    required VoidCallback onTap,
    bool disabled = false,
  }) {
    final isSelected = selectedId == id;

    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: disabled
              ? AppColors.surfaceAlt
              : (isSelected ? AppColors.accentGoldLight : Colors.white),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.terracotta : AppColors.border,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 24,
              color: disabled
                  ? AppColors.textMuted
                  : (isSelected ? AppColors.terracotta : AppColors.textPrimary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: disabled
                          ? AppColors.textMuted
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: disabled
                          ? AppColors.textMuted
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? AppColors.terracotta : AppColors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

