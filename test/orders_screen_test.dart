// Step 9 — My Orders: loading skeletons, offline and server failures, the
// empty history, and the enriched order cards with a timeline track view.
//
// Run with: flutter test test/orders_screen_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:e_commerce_app/models/cart_model.dart';
import 'package:e_commerce_app/models/category_model.dart';
import 'package:e_commerce_app/models/order_model.dart';
import 'package:e_commerce_app/models/product_model.dart';
import 'package:e_commerce_app/providers/auth_provider.dart';
import 'package:e_commerce_app/providers/cart_provider.dart';
import 'package:e_commerce_app/providers/cms_provider.dart';
import 'package:e_commerce_app/providers/order_provider.dart';
import 'package:e_commerce_app/providers/product_provider.dart';
import 'package:e_commerce_app/providers/wishlist_provider.dart';
import 'package:e_commerce_app/screens/info/contact_screen.dart';
import 'package:e_commerce_app/screens/orders/order_track_screen.dart';
import 'package:e_commerce_app/screens/orders/orders_screen.dart';
import 'package:e_commerce_app/widgets/common/empty_illustrations.dart';

// ---------------------------------------------------------------------------
// Harness
// ---------------------------------------------------------------------------

class _FakeAuth extends AuthProvider {
  _FakeAuth({required this.signedIn});
  final bool signedIn;
  @override
  bool get isAuthenticated => signedIn;
}

class _FakeOrders extends OrderProvider {
  _FakeOrders({
    this.items = const [],
    this.loading = false,
    this.error,
    this.errorKind = OrderLoadError.none,
  });

  final List<OrderModel> items;
  final bool loading;
  final String? error;
  final OrderLoadError errorKind;
  int fetchCount = 0;

  @override
  List<OrderModel> get orders => items;
  @override
  bool get isLoading => loading;
  @override
  String? get errorMessage => error;
  @override
  OrderLoadError get loadError => errorKind;

  @override
  Future<void> fetchOrders() async {
    fetchCount++;
  }
}

class _FakeProducts extends ProductProvider {
  _FakeProducts([this._items = const []]);
  final List<ProductModel> _items;

  @override
  List<ProductModel> get allProducts => _items;
  @override
  List<ProductModel> get filteredProducts => _items;
  @override
  List<ProductModel> get paginatedProducts => _items;
  @override
  List<ProductModel> get bestSellers => _items.take(6).toList();
  @override
  List<CategoryModel> get categories => const [];
  @override
  bool get isLoading => false;
  @override
  String? get errorMessage => null;
}

class _EmptyWishlist extends WishlistProvider {
  @override
  List<ProductModel> get wishlistItems => const [];
  @override
  int get itemCount => 0;
  @override
  bool get isLoading => false;
}

class _EmptyCart extends CartProvider {
  @override
  List<CartItemModel> get items => const [];
  @override
  int get itemCount => 0;
}

ProductModel _product(int i) => ProductModel(
      id: i,
      title: 'Merino Overcoat $i',
      slug: 'product-$i',
      price: 249.99,
      rating: 4.8,
      reviewCount: 12,
      image: 'https://example.com/$i.jpg',
      categoryName: 'Outerwear',
      stockQuantity: 5,
    );

CartItemModel _ci(int i) => CartItemModel(
      id: i,
      productId: i,
      title: 'Linen Overshirt $i',
      price: 145.0,
      quantity: 1,
      image: 'https://example.com/$i.jpg',
    );

OrderModel _order(int i, {String status = 'shipped'}) => OrderModel(
      id: 'ORD-$i',
      date: DateTime(2026, 3, 14),
      status: status,
      total: 145.0,
      subtotal: 145.0,
      paymentMethod: 'cod',
      items: List.generate(4, _ci),
    );

void _useTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _screen({
  required AuthProvider auth,
  required OrderProvider orders,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<ProductProvider>.value(
        value: _FakeProducts(List.generate(2, _product)),
      ),
      ChangeNotifierProvider<WishlistProvider>.value(value: _EmptyWishlist()),
      ChangeNotifierProvider<CartProvider>.value(value: _EmptyCart()),
      ChangeNotifierProvider<OrderProvider>.value(value: orders),
      ChangeNotifierProvider<AuthProvider>.value(value: auth),
      // Read only by ContactScreen, which the server-error state can push.
      ChangeNotifierProvider<CmsProvider>(create: (_) => CmsProvider()),
    ],
    child: MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: OrdersScreen(onBrowseCollection: () {}),
    ),
  );
}

// ---------------------------------------------------------------------------
// State tests
// ---------------------------------------------------------------------------

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('loading shows skeleton cards', (tester) async {
    _useTallViewport(tester);
    final orders = _FakeOrders(loading: true);
    await tester.pumpWidget(_screen(
      auth: _FakeAuth(signedIn: true),
      orders: orders,
    ));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byKey(const ValueKey('order-skeleton-card-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('order-skeleton-card-3')), findsOneWidget);
    expect(find.text('No orders yet'), findsNothing);
  });

  testWidgets('an empty history offers a way to shop', (tester) async {
    _useTallViewport(tester);
    await tester.pumpWidget(_screen(
      auth: _FakeAuth(signedIn: true),
      orders: _FakeOrders(),
    ));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(FoldedGarmentEmpty), findsOneWidget);
    expect(find.text('No orders yet'), findsOneWidget);
    expect(find.text('Start shopping'), findsOneWidget);
  });

  testWidgets('an offline load says so and skips the support link',
      (tester) async {
    _useTallViewport(tester);
    final orders = _FakeOrders(
      error: 'offline',
      errorKind: OrderLoadError.network,
    );
    await tester.pumpWidget(_screen(
      auth: _FakeAuth(signedIn: true),
      orders: orders,
    ));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(CloudOfflineEmpty), findsOneWidget);
    expect(find.text("You're offline"), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Contact support'), findsNothing);

    await tester.tap(find.text('Retry'));
    expect(orders.fetchCount, 2);
  });

  testWidgets('a server failure offers Retry and Contact support',
      (tester) async {
    _useTallViewport(tester);
    final orders = _FakeOrders(
      error: 'unreachable',
      errorKind: OrderLoadError.server,
    );
    await tester.pumpWidget(_screen(
      auth: _FakeAuth(signedIn: true),
      orders: orders,
    ));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(ParcelSnagEmpty), findsOneWidget);
    expect(find.text('Something went wrong on our side'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Contact support'), findsOneWidget);
  });

  testWidgets('Contact support opens the contact screen', (tester) async {
    _useTallViewport(tester);
    await tester.pumpWidget(_screen(
      auth: _FakeAuth(signedIn: true),
      orders: _FakeOrders(
        error: 'unreachable',
        errorKind: OrderLoadError.server,
      ),
    ));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Contact support'));
    await tester.pumpAndSettle();

    expect(find.byType(ContactScreen), findsOneWidget);
  });

  testWidgets('a signed-out shopper is asked to sign in', (tester) async {
    await tester.pumpWidget(_screen(
      auth: _FakeAuth(signedIn: false),
      orders: _FakeOrders(),
    ));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Sign in to view orders'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });

  group('order cards', () {
    testWidgets('render number, date, thumbnails, status and total',
        (tester) async {
      _useTallViewport(tester);
      final orders = _FakeOrders(items: [_order(1)]);
      await tester.pumpWidget(_screen(
        auth: _FakeAuth(signedIn: true),
        orders: orders,
      ));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Order #ORD-1'), findsOneWidget);
      expect(find.textContaining('Mar 14, 2026'), findsOneWidget);
      expect(find.textContaining('4 items'), findsOneWidget);
      // Three thumbnails shown, the fourth folded into a +1 chip.
      expect(find.text('+1'), findsOneWidget);
      expect(find.text('SHIPPED'), findsOneWidget);
      expect(find.text('Rs. 145'), findsOneWidget);
      expect(find.text('Track order'), findsOneWidget);
    });

    testWidgets('delivered orders wear the delivered chip', (tester) async {
      _useTallViewport(tester);
      await tester.pumpWidget(_screen(
        auth: _FakeAuth(signedIn: true),
        orders: _FakeOrders(items: [_order(2, status: 'delivered')]),
      ));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('DELIVERED'), findsOneWidget);
    });

    testWidgets('Track order opens the timeline view', (tester) async {
      _useTallViewport(tester);
      await tester.pumpWidget(_screen(
        auth: _FakeAuth(signedIn: true),
        orders: _FakeOrders(items: [_order(3)]),
      ));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.text('Track order'));
      await tester.pumpAndSettle();

      expect(find.byType(OrderTrackScreen), findsOneWidget);
      expect(find.text('Track Order'), findsOneWidget);
      expect(find.text('Order timeline'), findsOneWidget);
      for (final stage in [
        'Order placed',
        'Processing',
        'Shipped',
        'Delivered',
      ]) {
        expect(find.text(stage), findsOneWidget);
      }
      expect(find.text('View order details'), findsOneWidget);
    });
  });
}