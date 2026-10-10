// Step 9 — order parsing keeps working however a backend shapes its payload,
// and every failure mode is told apart from an offline moment.
//
// Run with: flutter test test/order_resilience_test.dart

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:e_commerce_app/models/order_model.dart';
import 'package:e_commerce_app/providers/order_provider.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _dio(DioExceptionType type, {int? statusCode}) {
  final options = RequestOptions(path: '/orders');
  return DioException(
    requestOptions: options,
    type: type,
    response: statusCode == null
        ? null
        : Response<dynamic>(
            requestOptions: options,
            statusCode: statusCode,
            statusMessage: 'boom',
          ),
  );
}

void main() {
  group('classifyLoadError', () {
    test('a dropped connection is a network problem', () {
      expect(
        classifyLoadError(_dio(DioExceptionType.connectionError)),
        OrderLoadError.network,
      );
    });

    test('a timeout is a network problem', () {
      expect(
        classifyLoadError(_dio(DioExceptionType.connectionTimeout)),
        OrderLoadError.network,
      );
    });

    test('a 500 is a server problem', () {
      expect(
        classifyLoadError(_dio(DioExceptionType.badResponse, statusCode: 500)),
        OrderLoadError.server,
      );
    });

    test('a 404 is a server problem once the request is made', () {
      expect(
        classifyLoadError(_dio(DioExceptionType.badResponse, statusCode: 404)),
        OrderLoadError.server,
      );
    });

    test('a plain exception is a server problem', () {
      expect(classifyLoadError(StateError('nope')), OrderLoadError.server);
    });
  });

  group('OrderModel.fromJson', () {
    test('parses an ISO-8601 created_at', () {
      final order = OrderModel.fromJson(<String, dynamic>{
        'created_at': '2026-03-14T10:00:00.000Z',
      });
      expect(order.date.year, 2026);
    });

    test('parses epoch seconds', () {
      final seconds = DateTime.parse('2026-03-14T10:00:00Z')
          .millisecondsSinceEpoch ~/
          1000;
      final order = OrderModel.fromJson(<String, dynamic>{
        'created_at': seconds,
      });
      expect(order.date.year, 2026);
    });

    test('parses epoch milliseconds', () {
      final ms = DateTime.parse('2026-03-14T10:00:00Z').millisecondsSinceEpoch;
      final order = OrderModel.fromJson(<String, dynamic>{
        'created_at': ms,
      });
      expect(order.date.year, 2026);
    });

    test('a missing date falls back instead of crashing', () {
      final order = OrderModel.fromJson(const <String, dynamic>{});
      expect(order.date, isA<DateTime>());
    });

    test('id falls back to order_number', () {
      final order = OrderModel.fromJson(<String, dynamic>{
        'order_number': 'ALM-2048',
      });
      expect(order.orderNumber, 'ALM-2048');
    });

    test('a missing id still yields a readable number', () {
      final order = OrderModel.fromJson(<String, dynamic>{
        'date': '2026-03-14T10:00:00Z',
      });
      expect(order.orderNumber, '20260314');
    });

    test('status is lowercased', () {
      final order = OrderModel.fromJson(<String, dynamic>{
        'status': 'Delivered',
      });
      expect(order.status, 'delivered');
    });

    test('total falls back to grand_total', () {
      final order = OrderModel.fromJson(<String, dynamic>{
        'grand_total': '249.50',
      });
      expect(order.total, 249.5);
    });

    test('items nested under product are merged in', () {
      final order = OrderModel.fromJson(jsonDecode('''
        {
          "id": "SRV-1",
          "status": "shipped",
          "items": [
            {
              "quantity": 2,
              "product_id": 11,
              "product": {
                "id": 11,
                "name": "Linen Overshirt",
                "price": 145,
                "image": "https://example.com/1.jpg"
              }
            },
            {
              "quantity": 1,
              "product": {
                "name": "Merino Overcoat",
                "price": 249.99,
                "primary_image": "https://example.com/2.jpg"
              }
            }
          ]
        }
      ''') as Map<String, dynamic>);

      expect(order.items, hasLength(2));
      expect(order.items.first.title, 'Linen Overshirt');
      expect(order.items.first.price, 145);
      expect(order.items.first.image, 'https://example.com/1.jpg');
      expect(order.items.first.itemTotal, 290);
      expect(order.items.last.title, 'Merino Overcoat');
      expect(order.items.last.resolvedImage, 'https://example.com/2.jpg');
    });

    test('bad line entries are skipped, healthy ones survive', () {
      final order = OrderModel.fromJson(<String, dynamic>{
        'items': [
          null,
          'not-a-map',
          {
            'product': {'name': 'Wool Crew Knit', 'price': 99},
          },
        ],
      });
      expect(order.items, hasLength(1));
      expect(order.items.single.title, 'Wool Crew Knit');
    });

    test('items wrapped in a data map are unwrapped', () {
      final order = OrderModel.fromJson(<String, dynamic>{
        'items': {
          'data': [
            {
              'name': 'Silk Scarf',
              'price': 60,
              'quantity': 1,
            },
          ],
        },
      });
      expect(order.items, hasLength(1));
      expect(order.items.single.title, 'Silk Scarf');
    });

    test('order items under the products key are read', () {
      final order = OrderModel.fromJson(<String, dynamic>{
        'products': [
          {'name': 'Knotted Belt', 'price': 35},
        ],
      });
      expect(order.items, hasLength(1));
      expect(order.items.single.title, 'Knotted Belt');
    });

    test('shipment nested under tracking is read', () {
      final order = OrderModel.fromJson(<String, dynamic>{
        'tracking': {
          'courier': 'TCS',
          'tracking_number': 'TCS-9988',
          'tracking_url': 'https://tcs.example.com/9988',
        },
      });
      expect(order.shipment?.courier, 'TCS');
      expect(order.shipment?.trackingNumber, 'TCS-9988');
      expect(order.shipment?.trackingUrl, 'https://tcs.example.com/9988');
    });

    test('shipping address under the underscore key is read', () {
      final order = OrderModel.fromJson(<String, dynamic>{
        'shipping_address': {
          'full_name': 'Amina Khan',
          'phone': '0300-1234567',
          'city': 'Lahore',
        },
      });
      expect(order.address?.fullName, 'Amina Khan');
      expect(order.address?.city, 'Lahore');
    });
  });
}