import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../core/api/api_error_handler.dart';
import '../models/order_model.dart';
import 'cart_provider.dart';

class PlacedOrderSession {
  final dynamic orderId;
  final String? paymentToken;
  final double total;

  PlacedOrderSession({
    required this.orderId,
    this.paymentToken,
    required this.total,
  });
}

class CheckoutProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient();

  bool _isLoading = false;
  String? _errorMessage;

  String _paymentMethod = 'cod'; // 'cod' or 'jazzcash'
  bool _jazzCashOnline = false;
  bool _jazzCashDemo = false;
  String? _demoMobile;
  String? _demoCnic;

  // JazzCash payment phase: 'idle', 'approving', 'confirming'
  String _paymentPhase = 'idle';

  // Placed order waiting for payment settlement
  PlacedOrderSession? _placedSession;

  // Wallet details for JazzCash
  String _mobileNumber = '';
  String _cnicLast6 = '';

  // Form Fields
  String _fullName = '';
  String _phone = '';
  String _email = '';
  String _street = '';
  String _city = '';
  String _postalCode = '';
  String _country = 'Pakistan';

  // Current session idempotency key
  late String _idempotencyKey;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get paymentMethod => _paymentMethod;
  bool get jazzCashOnline => _jazzCashOnline;
  bool get jazzCashDemo => _jazzCashDemo;
  String? get demoMobile => _demoMobile;
  String? get demoCnic => _demoCnic;
  String get paymentPhase => _paymentPhase;
  PlacedOrderSession? get placedSession => _placedSession;

  String get fullName => _fullName;
  String get phone => _phone;
  String get email => _email;
  String get street => _street;
  String get city => _city;
  String get postalCode => _postalCode;
  String get country => _country;
  String get mobileNumber => _mobileNumber;
  String get cnicLast6 => _cnicLast6;

  CheckoutProvider() {
    _initIdempotencyKey();
    checkPaymentAccounts();
  }

  void _initIdempotencyKey() {
    _idempotencyKey = const Uuid().v4();
  }

  void resetIdempotencyKey() {
    _initIdempotencyKey();
    _placedSession = null;
    _paymentPhase = 'idle';
    _errorMessage = null;
  }

  void setPaymentMethod(String method) {
    _paymentMethod = method;
    notifyListeners();
  }

  void setAddressFields({
    required String fullName,
    required String phone,
    required String email,
    required String street,
    required String city,
    required String postalCode,
    String country = 'Pakistan',
  }) {
    _fullName = fullName;
    _phone = phone;
    _email = email;
    _street = street;
    _city = city;
    _postalCode = postalCode;
    _country = country;
    notifyListeners();
  }

  void setWalletFields({required String mobile, required String cnic}) {
    _mobileNumber = mobile;
    _cnicLast6 = cnic;
    notifyListeners();
  }

  void fillDemoWallet() {
    if (_demoMobile != null) _mobileNumber = _demoMobile!;
    if (_demoCnic != null) _cnicLast6 = _demoCnic!;
    notifyListeners();
  }

  Future<void> checkPaymentAccounts() async {
    try {
      final response = await _api.get(ApiEndpoints.paymentAccounts);
      final data = response.data;
      if (data is Map && data['data'] != null) {
        final accounts = data['data'];
        final jz = accounts['jazzcash'];
        if (jz is Map) {
          _jazzCashOnline = jz['online'] == true;
          _jazzCashDemo = jz['demo'] == true;
          _demoMobile = jz['demoMobile']?.toString();
          _demoCnic = jz['demoCnic']?.toString();
        }
      }
      notifyListeners();
    } catch (_) {
      _jazzCashOnline = false;
      notifyListeners();
    }
  }

  Future<OrderModel?> placeOrder({
    required CartProvider cartProvider,
  }) async {
    if (cartProvider.items.isEmpty && _placedSession == null) {
      _errorMessage = 'Your shopping bag is empty.';
      notifyListeners();
      return null;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Ensure backend MySQL cart_items table is populated before calling checkout
      final synced = await cartProvider.ensureServerCartSynced();
      if (!synced && _placedSession == null) {
        _errorMessage = cartProvider.errorMessage ?? 'Could not synchronize your shopping bag with the server.';
        _isLoading = false;
        notifyListeners();
        return null;
      }

      final total = cartProvider.grandTotal;

      final payload = {
        'email': _email.trim(),
        'customer_email': _email.trim(),
        'payment_method': _paymentMethod,
        'shipping_address': {
          'fullName': _fullName.trim(),
          'phone': _phone.trim(),
          'street': _street.trim(),
          'city': _city.trim(),
          'postalCode': _postalCode.trim(),
          'country': _country,
        },
        'items': cartProvider.items
            .map((item) => {
                  'id': item.id,
                  'product_id': item.productId,
                  'name': item.title,
                  'title': item.title,
                  'quantity': item.quantity,
                  'price': item.price,
                  'selected_size': item.selectedSize,
                  'selected_color': item.selectedColor,
                  'image_url': item.image,
                })
            .toList(),
        'promo_code': cartProvider.appliedPromo?.code,
        'clientOrder': {
          'date': DateTime.now().toIso8601String(),
          'status': 'Processing',
          'items': cartProvider.items.map((i) => i.toJson()).toList(),
          'contact': {'email': _email.trim()},
          'address': {
            'fullName': _fullName.trim(),
            'phone': _phone.trim(),
            'street': _street.trim(),
            'city': _city.trim(),
            'postalCode': _postalCode.trim(),
            'country': _country,
          },
          'shippingMethod': 'standard',
          'paymentMethod': _paymentMethod,
          'total': total,
        }
      };

      final response = await _api.post(
        ApiEndpoints.checkout,
        data: payload,
        options: Options(headers: {'Idempotency-Key': _idempotencyKey}),
      );

      final data = response.data;
      final rawOrder = (data is Map && (data['data'] != null || data['order'] != null))
          ? (data['data'] ?? data['order'])
          : (data is Map ? data : <String, dynamic>{});
      final order = OrderModel.fromJson(rawOrder as Map<String, dynamic>);
      final orderId = order.id ?? (data is Map ? data['orderId'] : null);
      final paymentToken = data is Map ? (data['payment']?['token'] ?? data['paymentToken']) : null;

      // Clear local bag upon successful order creation
      cartProvider.clearCartLocal();

      if (_paymentMethod == 'jazzcash') {
        _placedSession = PlacedOrderSession(
          orderId: orderId,
          paymentToken: paymentToken,
          total: total,
        );
      }

      _isLoading = false;
      notifyListeners();
      return order;
    } catch (e) {
      if (e is DioException && e.response?.data is Map && e.response?.data['orderId'] != null) {
        final orderId = e.response!.data['orderId'];
        _isLoading = false;
        notifyListeners();
        return OrderModel(
          id: orderId,
          date: DateTime.now(),
          status: 'pending',
          total: cartProvider.grandTotal,
          subtotal: cartProvider.subtotal,
          shippingFee: cartProvider.shippingFee,
          discount: cartProvider.discount,
          paymentMethod: _paymentMethod,
          items: List.from(cartProvider.items),
        );
      }
      _errorMessage = ApiErrorHandler.extractMessage(e, defaultMessage: 'Could not complete order. Please try again.');
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Process JazzCash Mobile Debit charge flow
  Future<bool> processJazzCashCharge({
    required dynamic orderId,
    required String? paymentToken,
    required String mobile,
    required String cnic,
  }) async {
    _paymentPhase = 'approving';
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _api.post(
        ApiEndpoints.jazzCashPay(orderId),
        data: {
          'payment_token': paymentToken,
          'mobile': mobile.trim(),
          'cnic': cnic.trim(),
        },
      );

      final result = response.data['data'] ?? response.data;
      final status = result['status']?.toString().toLowerCase();

      if (status == 'paid' || status == 'success') {
        _paymentPhase = 'idle';
        _placedSession = null;
        _initIdempotencyKey();
        notifyListeners();
        return true;
      }

      if (status == 'processing' || status == 'pending') {
        return await _pollJazzCashStatus(orderId, paymentToken);
      }

      _paymentPhase = 'idle';
      _errorMessage = result['message'] ?? 'JazzCash payment was not approved.';
      notifyListeners();
      return false;
    } catch (e) {
      _paymentPhase = 'idle';
      _errorMessage = ApiErrorHandler.extractMessage(e, defaultMessage: 'JazzCash payment failed. Please try again.');
      notifyListeners();
      return false;
    }
  }

  Future<bool> _pollJazzCashStatus(dynamic orderId, String? paymentToken) async {
    _paymentPhase = 'confirming';
    notifyListeners();

    const maxAttempts = 6;
    for (int i = 0; i < maxAttempts; i++) {
      await Future.delayed(const Duration(seconds: 4));
      try {
        final response = await _api.get(
          ApiEndpoints.jazzCashStatus(orderId),
          queryParameters: {'token': paymentToken},
        );
        final result = response.data['data'] ?? response.data;
        final status = result['status']?.toString().toLowerCase();

        if (status == 'paid' || status == 'success') {
          _paymentPhase = 'idle';
          _placedSession = null;
          _initIdempotencyKey();
          notifyListeners();
          return true;
        } else if (status != 'processing' && status != 'pending') {
          _paymentPhase = 'idle';
          _errorMessage = result['message'] ?? 'Payment could not be confirmed.';
          notifyListeners();
          return false;
        }
      } catch (_) {}
    }

    _paymentPhase = 'idle';
    _errorMessage = 'Payment confirmation timed out. If amount was deducted, please contact support with Order #$orderId.';
    notifyListeners();
    return false;
  }

  /// In demo mode, simulate user entering MPIN
  Future<bool> approveDemoMpin(dynamic orderId, String? paymentToken, String mpin) async {
    try {
      final response = await _api.post(
        '/payments/$orderId/jazzcash/demo-approve',
        data: {
          'payment_token': paymentToken,
          'mpin': mpin,
          'decline': false,
        },
      );
      final result = response.data['data'] ?? response.data;
      if (result['status'] == 'paid' || response.statusCode == 200) {
        _paymentPhase = 'idle';
        _placedSession = null;
        _initIdempotencyKey();
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = ApiErrorHandler.extractMessage(e, defaultMessage: 'Invalid MPIN or demo failure.');
      notifyListeners();
      return false;
    }
  }

  Future<void> cancelDemoMpin(dynamic orderId, String? paymentToken) async {
    try {
      await _api.post(
        '/payments/$orderId/jazzcash/demo-approve',
        data: {
          'payment_token': paymentToken,
          'decline': true,
        },
      );
    } catch (_) {}
    _paymentPhase = 'idle';
    _errorMessage = 'Payment cancelled. You can try again.';
    notifyListeners();
  }
}
