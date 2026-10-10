import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../core/services/storage_service.dart';
import '../models/order_model.dart';

/// What kind of failure a load ended in, so the screen can speak to it: an
/// offline connection deserves "You're offline", anything else is a server
/// problem and gets a support way out.
enum OrderLoadError { none, network, server }

/// Maps any thrown error to whether the shopper's connection was the problem.
/// Connection timeouts and DNS/transport failures are network issues; an HTTP
/// answer of any kind — 4xx or 5xx — is a server issue once the request was
/// made with a valid token.
OrderLoadError classifyLoadError(Object error) {
  if (error is! DioException) return OrderLoadError.server;
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.connectionError:
    case DioExceptionType.badCertificate:
      return OrderLoadError.network;
    case DioExceptionType.badResponse:
    case DioExceptionType.cancel:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.unknown:
      return OrderLoadError.server;
  }
}

class OrderProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient();

  List<OrderModel> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;
  OrderLoadError _loadError = OrderLoadError.none;
  bool _hasLoaded = false;

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  OrderLoadError get loadError => _loadError;
  bool get hasLoaded => _hasLoaded;

  OrderProvider() {
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    // A signed-out shopper has no token to fetch with; asking the server only
    // wastes a round-trip and logs a 401. Orders stay clean until the auth
    // gate is passed and the list is refreshed.
    if (StorageService.getToken() == null) {
      _isLoading = false;
      _hasLoaded = true;
      _loadError = OrderLoadError.none;
      _errorMessage = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    _loadError = OrderLoadError.none;
    notifyListeners();

    try {
      final response = await _api.get(ApiEndpoints.orders);
      final data = response.data;
      dynamic rows;
      if (data is List) {
        rows = data;
      } else if (data is Map) {
        rows = data['data'] ?? data['orders'] ?? data['results'];
        if (rows is Map) rows = rows['orders'] ?? rows['data'] ?? rows['results'];
      }

      _orders = rows is List
          ? rows
              .whereType<Map>()
              .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : <OrderModel>[];
      _isLoading = false;
      _hasLoaded = true;
      notifyListeners();
    } catch (e) {
      // The real cause is printed so a failing backend shows up in the
      // console instead of being swallowed by the friendly message.
      _loadError = classifyLoadError(e);
      _errorMessage = 'Unable to load orders history.';
      debugPrint('OrderProvider.fetchOrders failed: $_loadError');
      debugPrint('  $e');
      if (e is DioException) {
        debugPrint('  status=${e.response?.statusCode} '
            'body=${e.response?.data}');
      }
      _isLoading = false;
      _hasLoaded = true;
      notifyListeners();
    }
  }

  Future<OrderModel?> fetchOrderDetail(dynamic orderId) async {
    try {
      final response = await _api.get(ApiEndpoints.orderById(orderId));
      final data = response.data;
      dynamic raw = data;
      if (data is Map) raw = data['data'] ?? data['order'] ?? data;
      if (raw is Map<String, dynamic>) {
        return OrderModel.fromJson(raw);
      }
    } on DioException catch (e) {
      debugPrint('OrderProvider.fetchOrderDetail failed: '
          'status=${e.response?.statusCode} $e');
    } catch (e) {
      debugPrint('OrderProvider.fetchOrderDetail failed: $e');
    }
    return null;
  }
}