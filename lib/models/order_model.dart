import 'cart_model.dart';

class OrderAddress {
  final String fullName;
  final String phone;
  final String street;
  final String city;
  final String postalCode;
  final String country;

  OrderAddress({
    required this.fullName,
    required this.phone,
    required this.street,
    required this.city,
    required this.postalCode,
    this.country = 'Pakistan',
  });

  factory OrderAddress.fromJson(Map<String, dynamic> json) {
    return OrderAddress(
      fullName: json['fullName'] ?? json['full_name'] ?? json['name'] ?? '',
      phone: json['phone'] ?? '',
      street: json['street'] ?? json['address'] ?? '',
      city: json['city'] ?? '',
      postalCode: json['postalCode'] ?? json['postal_code'] ?? '',
      country: json['country'] ?? 'Pakistan',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'phone': phone,
      'street': street,
      'city': city,
      'postalCode': postalCode,
      'country': country,
    };
  }
}

class ShipmentModel {
  final String? courier;
  final String? trackingNumber;
  final String? trackingUrl;

  ShipmentModel({
    this.courier,
    this.trackingNumber,
    this.trackingUrl,
  });

  factory ShipmentModel.fromJson(Map<String, dynamic> json) {
    return ShipmentModel(
      courier: json['courier'],
      trackingNumber: json['tracking_number'] ?? json['trackingNumber'],
      trackingUrl: json['tracking_url'] ?? json['trackingUrl'],
    );
  }
}

class OrderModel {
  final dynamic id;
  final DateTime date;
  final String status;
  final double total;
  final double subtotal;
  final double shippingFee;
  final double discount;
  final String paymentMethod;
  final OrderAddress? address;
  final List<CartItemModel> items;
  final ShipmentModel? shipment;
  final DateTime? confirmedAt;
  final DateTime? shippedAt;
  final DateTime? deliveredAt;

  OrderModel({
    required this.id,
    required this.date,
    required this.status,
    required this.total,
    required this.subtotal,
    this.shippingFee = 0.0,
    this.discount = 0.0,
    required this.paymentMethod,
    this.address,
    this.items = const [],
    this.shipment,
    this.confirmedAt,
    this.shippedAt,
    this.deliveredAt,
  });

  /// The number a shopper sees stamped on a card and the courier, surviving
  /// backends that only return the database id and those that call it `id`,
  /// `order_id`, `orderId`, `order_number` or `reference`.
  String get orderNumber {
    if (id != null) return id.toString();
    final d = date;
    return '${d.year}${d.month.toString().padLeft(2, '0')}'
        '${d.day.toString().padLeft(2, '0')}';
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] ??
          json['order_id'] ??
          json['orderId'] ??
          json['order_number'] ??
          json['orderNumber'] ??
          json['reference'],
      date: _parseOrderDate(json),
      status: (json['status'] ?? 'pending').toString().toLowerCase(),
      total: _parseMoney(
        json['total'] ??
            json['totalAmount'] ??
            json['grand_total'] ??
            json['final_total'] ??
            _nested(json, 'summary', 'total'),
      ),
      subtotal: _parseMoney(
        json['subtotal'] ??
            _nested(json, 'summary', 'subtotal') ??
            json['total'] ??
            json['grand_total'] ??
            '0',
      ),
      shippingFee: _parseMoney(
        json['shipping_fee'] ??
            json['shipping'] ??
            _nested(json, 'summary', 'shipping') ??
            '0',
      ),
      discount: _parseMoney(
        json['discount'] ??
            _nested(json, 'summary', 'discount') ??
            '0',
      ),
      paymentMethod: (json['payment_method'] ??
              json['paymentMethod'] ??
              _nested(json, 'payment', 'method') ??
              'cod')
          .toString(),
      address: _parseAddress(json),
      items: _parseOrderItems(json),
      shipment: _parseShipment(json),
      confirmedAt: _parseStamp(json['confirmed_at'] ?? json['confirmedAt']),
      shippedAt: _parseStamp(json['shipped_at'] ?? json['shippedAt']),
      deliveredAt: _parseStamp(json['delivered_at'] ?? json['deliveredAt']),
    );
  }
}

/// The creation moment, read from `date`, `created_at` or `createdAt`. Both
/// ISO-8601 strings and epoch seconds/milliseconds are accepted so a Laravel or
/// Node backend both parse. A missing stamp falls back to [DateTime.now] rather
/// than crashing the whole history.
DateTime _parseOrderDate(Map<String, dynamic> json) {
  final raw = json['date'] ?? json['created_at'] ?? json['createdAt'];
  if (raw is num) {
    if (raw.abs() > 1000000000000) {
      return DateTime.fromMillisecondsSinceEpoch(raw.round());
    }
    return DateTime.fromMillisecondsSinceEpoch(raw.round() * 1000);
  }
  if (raw != null) {
    final parsed = DateTime.tryParse(raw.toString());
    if (parsed != null) return parsed;
  }
  return DateTime.now();
}

DateTime? _parseStamp(dynamic raw) {
  if (raw is num) {
    if (raw.abs() > 1000000000000) {
      return DateTime.fromMillisecondsSinceEpoch(raw.round());
    }
    return DateTime.fromMillisecondsSinceEpoch(raw.round() * 1000);
  }
  return raw != null ? DateTime.tryParse(raw.toString()) : null;
}

double _parseMoney(dynamic raw) {
  return double.tryParse(raw?.toString() ?? '') ?? 0.0;
}

dynamic _nested(Map<String, dynamic> json, String key, String field) {
  final node = json[key];
  if (node is Map && node[field] != null) return node[field];
  return null;
}

OrderAddress? _parseAddress(Map<String, dynamic> json) {
  final raw = json['address'] ?? json['shipping_address'] ?? json['delivery'];
  if (raw is Map<String, dynamic>) return OrderAddress.fromJson(raw);
  if (raw is Map) return OrderAddress.fromJson(Map<String, dynamic>.from(raw));
  return null;
}

ShipmentModel? _parseShipment(Map<String, dynamic> json) {
  final raw = json['shipment'] ?? json['tracking'];
  if (raw is Map<String, dynamic>) return ShipmentModel.fromJson(raw);
  if (raw is Map) return ShipmentModel.fromJson(Map<String, dynamic>.from(raw));
  return null;
}

/// Line items arrive as `items`, `line_items` or a bare `products` list, and
/// can be wrapped (`{"data": [...]}`). Each entry is parsed defensively and a
/// single malformed row is skipped instead of losing the whole history.
List<CartItemModel> _parseOrderItems(Map<String, dynamic> json) {
  dynamic items = json['items'] ?? json['line_items'] ?? json['products'];
  if (items is Map) {
    items = items['data'] ?? items['items'] ?? items['products'];
  }
  if (items is! List) return const [];

  final resolved = <CartItemModel>[];
  for (final entry in items) {
    final parsed = _parseOrderItem(entry);
    if (parsed != null) resolved.add(parsed);
  }
  return resolved;
}

CartItemModel? _parseOrderItem(dynamic entry) {
  if (entry is! Map) return null;
  final line = Map<String, dynamic>.from(entry);

  // A common backend shape nests the product beneath `product`; merge those
  // fields in so the title, price and image surface, with explicit line-level
  // values winning.
  final product = entry['product'] ?? entry['product_data'] ?? entry['item'];
  if (product is Map) {
    final productMap = Map<String, dynamic>.from(product);
    final merged = <String, dynamic>{...productMap, ...line};
    try {
      return CartItemModel.fromJson(merged);
    } catch (_) {
      return null;
    }
  }
  try {
    return CartItemModel.fromJson(line);
  } catch (_) {
    return null;
  }
}
