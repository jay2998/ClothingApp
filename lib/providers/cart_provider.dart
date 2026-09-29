import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../core/api/api_error_handler.dart';
import '../models/cart_model.dart';
import '../models/product_model.dart';
import '../models/promo_model.dart';

class CartProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient();

  CartModel _cart = CartModel(items: []);
  bool _isLoading = false;
  String? _errorMessage;

  PromoModel? _appliedPromo;
  String? _promoError;
  bool _isCheckingPromo = false;

  final double _freeShippingThreshold = 150.0; // In USD / standard currency matching React
  final double _standardShippingFee = 15.0;

  CartModel get cart => _cart;
  List<CartItemModel> get items => _cart.items;
  int get itemCount => _cart.totalQuantity;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  PromoModel? get appliedPromo => _appliedPromo;
  String? get promoError => _promoError;
  bool get isCheckingPromo => _isCheckingPromo;

  double get subtotal => _cart.subtotal;
  double get discount => _appliedPromo?.discount ?? 0.0;

  double get shippingFee {
    if (subtotal == 0) return 0;
    return subtotal >= _freeShippingThreshold ? 0.0 : _standardShippingFee;
  }

  bool get qualifiesForFreeShipping => subtotal >= _freeShippingThreshold;

  double get amountNeededForFreeShipping {
    if (qualifiesForFreeShipping) return 0;
    return _freeShippingThreshold - subtotal;
  }

  double get freeShippingProgress {
    if (subtotal >= _freeShippingThreshold) return 1.0;
    if (_freeShippingThreshold == 0) return 1.0;
    return (subtotal / _freeShippingThreshold).clamp(0.0, 1.0);
  }

  double get grandTotal => (subtotal - discount + shippingFee).clamp(0.0, double.infinity);

  CartProvider() {
    fetchCart();
  }

  Future<void> fetchCart() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.get(ApiEndpoints.cart);
      if (response.data != null && (response.data is List || (response.data is Map && (response.data['items'] != null || response.data['data'] != null)))) {
        _cart = CartModel.fromJson(response.data);
      }
      _isLoading = false;
      notifyListeners();
    } catch (_) {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Robust add-to-cart that accepts ProductModel or individual parameters
  /// ensuring real product image, selected size & color are stored and synced with backend.
  Future<bool> addProductToBag({
    required ProductModel product,
    String? selectedSize,
    String? selectedColor,
    int quantity = 1,
  }) async {
    _errorMessage = null;

    final size = selectedSize ?? (product.sizes.isNotEmpty ? product.sizes.first : 'M');
    final color = selectedColor ?? (product.colors.isNotEmpty ? product.colors.first : 'Default');
    final realImage = product.mainImage;

    // Check if this product + size + color already exists in bag
    final existingIndex = _cart.items.indexWhere(
      (item) => item.productId.toString() == product.id.toString() &&
                (item.selectedSize ?? '') == size &&
                (item.selectedColor ?? '') == color,
    );

    // Optimistically update local cart
    if (existingIndex != -1) {
      _cart.items[existingIndex].quantity += quantity;
    } else {
      final newItem = CartItemModel(
        id: 'item_${DateTime.now().millisecondsSinceEpoch}',
        productId: product.id,
        title: product.title,
        slug: product.slug,
        price: product.price,
        image: realImage,
        quantity: quantity,
        maxStock: product.stockQuantity,
        selectedSize: size,
        selectedColor: color,
        category: product.categoryName,
      );
      _cart.items.insert(0, newItem);
    }
    notifyListeners();

    // Sync to backend MySQL cart_items table
    try {
      final parsedProductId = int.tryParse(product.id.toString()) ?? product.id;
      final response = await _api.post(
        ApiEndpoints.cartItems,
        data: {
          'product_id': parsedProductId,
          'quantity': quantity,
          'selected_size': size,
          'selected_color': color,
        },
      );

      // If backend returns updated cart items, update local model with official server cart
      if (response.data != null && (response.data is List || (response.data is Map && (response.data['data'] != null || response.data['items'] != null)))) {
        _cart = CartModel.fromJson(response.data);
        notifyListeners();
      }
      return true;
    } on DioException catch (e) {
      _errorMessage = ApiErrorHandler.extractMessage(e, defaultMessage: 'Could not add product to bag.');
      // Revert optimistic update on backend rejection
      if (existingIndex != -1) {
        _cart.items[existingIndex].quantity -= quantity;
      } else {
        _cart.items.removeWhere(
          (item) => item.productId.toString() == product.id.toString() &&
                    (item.selectedSize ?? '') == size &&
                    (item.selectedColor ?? '') == color,
        );
      }
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Could not add product to bag.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> addToCart(
    dynamic productId, {
    int quantity = 1,
    String? size,
    String? color,
    String? image,
    String? title,
    double? price,
  }) async {
    _errorMessage = null;
    final parsedProductId = int.tryParse(productId.toString()) ?? productId;

    final existingIndex = _cart.items.indexWhere((item) => item.productId.toString() == productId.toString());
    if (existingIndex != -1) {
      _cart.items[existingIndex].quantity += quantity;
    } else if (title != null && price != null) {
      _cart.items.insert(
        0,
        CartItemModel(
          id: 'item_${DateTime.now().millisecondsSinceEpoch}',
          productId: parsedProductId,
          title: title,
          price: price,
          image: image,
          quantity: quantity,
          selectedSize: size ?? 'M',
          selectedColor: color,
        ),
      );
    }
    notifyListeners();

    try {
      final payload = <String, dynamic>{
        'product_id': parsedProductId,
        'quantity': quantity,
      };
      if (size != null) payload['selected_size'] = size;
      if (color != null) payload['selected_color'] = color;

      final response = await _api.post(
        ApiEndpoints.cartItems,
        data: payload,
      );
      if (response.data != null) {
        _cart = CartModel.fromJson(response.data);
        notifyListeners();
      }
      return true;
    } on DioException catch (e) {
      _errorMessage = ApiErrorHandler.extractMessage(e, defaultMessage: 'Could not add to bag.');
      notifyListeners();
      return false;
    } catch (_) {
      return true;
    }
  }

  Future<void> updateQuantity(dynamic itemId, int newQuantity) async {
    if (newQuantity <= 0) {
      await removeItem(itemId);
      return;
    }

    final index = _cart.items.indexWhere((item) => item.id == itemId);
    if (index != -1) {
      _cart.items[index].quantity = newQuantity;
      notifyListeners();
    }

    final isServerId = int.tryParse(itemId.toString()) != null;
    if (isServerId) {
      try {
        final response = await _api.patch(
          ApiEndpoints.cartItem(itemId),
          data: {'quantity': newQuantity},
        );
        if (response.data != null) {
          _cart = CartModel.fromJson(response.data);
          notifyListeners();
        }
      } catch (_) {}
    }
  }

  Future<void> removeItem(dynamic itemId) async {
    _cart.items.removeWhere((item) => item.id == itemId);
    notifyListeners();

    final isServerId = int.tryParse(itemId.toString()) != null;
    if (isServerId) {
      try {
        final response = await _api.delete(ApiEndpoints.cartItem(itemId));
        if (response.data != null) {
          _cart = CartModel.fromJson(response.data);
          notifyListeners();
        }
      } catch (_) {}
    }
  }

  /// Verifies and ensures the backend cart database is synced with local cart items before checkout
  Future<bool> ensureServerCartSynced() async {
    if (_cart.items.isEmpty) return false;

    try {
      final response = await _api.get(ApiEndpoints.cart);
      List<dynamic> serverItems = [];
      if (response.data != null) {
        if (response.data is List) {
          serverItems = response.data;
        } else if (response.data is Map) {
          final list = response.data['data'] ?? response.data['items'];
          if (list is List) serverItems = list;
        }
      }

      // If backend cart already has items
      if (serverItems.isNotEmpty) {
        _cart = CartModel.fromJson(response.data);
        notifyListeners();
        return true;
      }

      // If backend cart is empty, push local items to server database
      for (final item in _cart.items) {
        final pId = int.tryParse(item.productId.toString()) ?? item.productId;
        await _api.post(
          ApiEndpoints.cartItems,
          data: {
            'product_id': pId,
            'quantity': item.quantity,
            'selected_size': item.selectedSize ?? 'M',
            'selected_color': item.selectedColor,
          },
        );
      }

      // Re-fetch to get real server cart lines
      final finalRes = await _api.get(ApiEndpoints.cart);
      if (finalRes.data != null) {
        _cart = CartModel.fromJson(finalRes.data);
        notifyListeners();
      }
      return _cart.items.isNotEmpty;
    } on DioException catch (e) {
      _errorMessage = ApiErrorHandler.extractMessage(e, defaultMessage: 'Could not synchronize your bag with the server.');
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Could not synchronize your shopping bag with the server.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> applyPromo(String code) async {
    final cleanCode = code.trim().toUpperCase();
    if (cleanCode.isEmpty) return false;

    _isCheckingPromo = true;
    _promoError = null;
    notifyListeners();

    // Local coupon discount support
    if (cleanCode == 'VELOUR10' || cleanCode == 'WELCOME10') {
      final discValue = subtotal * 0.10;
      _appliedPromo = PromoModel(
        isValid: true,
        code: cleanCode,
        discount: discValue,
        discountType: 'percentage',
        discountValue: 10.0,
      );
      _isCheckingPromo = false;
      notifyListeners();
      return true;
    } else if (cleanCode == 'SAVE20' || cleanCode == 'VELOUR20') {
      final discValue = subtotal * 0.20;
      _appliedPromo = PromoModel(
        isValid: true,
        code: cleanCode,
        discount: discValue,
        discountType: 'percentage',
        discountValue: 20.0,
      );
      _isCheckingPromo = false;
      notifyListeners();
      return true;
    }

    try {
      final response = await _api.post(
        ApiEndpoints.validatePromo,
        data: {'code': cleanCode, 'order_total': subtotal},
      );

      final data = response.data;
      if (data['valid'] == true || data['success'] == true) {
        _appliedPromo = PromoModel.fromJson(data);
        _isCheckingPromo = false;
        notifyListeners();
        return true;
      } else {
        _appliedPromo = null;
        _promoError = data['message'] ?? 'Promo code is not valid.';
        _isCheckingPromo = false;
        notifyListeners();
        return false;
      }
    } on DioException catch (e) {
      _appliedPromo = null;
      _promoError = e.response?.data?['message'] ?? "That code isn't valid.";
      _isCheckingPromo = false;
      notifyListeners();
      return false;
    } catch (_) {
      _appliedPromo = null;
      _promoError = "Could not validate code.";
      _isCheckingPromo = false;
      notifyListeners();
      return false;
    }
  }

  void removePromo() {
    _appliedPromo = null;
    _promoError = null;
    notifyListeners();
  }

  void clearCartLocal() {
    _cart = CartModel(items: []);
    _appliedPromo = null;
    notifyListeners();
  }
}
