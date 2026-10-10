import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:e_commerce_app/models/cart_model.dart';
import 'package:e_commerce_app/models/category_model.dart';
import 'package:e_commerce_app/models/order_model.dart';
import 'package:e_commerce_app/models/product_model.dart';
import 'package:e_commerce_app/providers/auth_provider.dart';
import 'package:e_commerce_app/providers/cart_provider.dart';
import 'package:e_commerce_app/providers/checkout_provider.dart';
import 'package:e_commerce_app/providers/cms_provider.dart';
import 'package:e_commerce_app/providers/order_provider.dart';
import 'package:e_commerce_app/providers/product_provider.dart';
import 'package:e_commerce_app/providers/settings_provider.dart';
import 'package:e_commerce_app/providers/wishlist_provider.dart';
import 'package:e_commerce_app/screens/auth/forgot_password_screen.dart';
import 'package:e_commerce_app/screens/auth/login_screen.dart';
import 'package:e_commerce_app/screens/auth/signup_screen.dart';
import 'package:e_commerce_app/screens/cart/cart_screen.dart';
import 'package:e_commerce_app/screens/checkout/checkout_screen.dart';
import 'package:e_commerce_app/screens/home/home_screen.dart';
import 'package:e_commerce_app/screens/info/about_screen.dart';
import 'package:e_commerce_app/screens/info/contact_screen.dart';
import 'package:e_commerce_app/screens/main_navigation_screen.dart';
import 'package:e_commerce_app/screens/orders/orders_screen.dart';
import 'package:e_commerce_app/screens/profile/profile_screen.dart';
import 'package:e_commerce_app/screens/shop/shop_screen.dart';
import 'package:e_commerce_app/screens/wishlist/wishlist_screen.dart';

class FakeProductProvider extends ProductProvider {
  FakeProductProvider(this._items, this._cats);
  final List<ProductModel> _items;
  final List<CategoryModel> _cats;
  @override
  List<ProductModel> get allProducts => _items;
  @override
  List<ProductModel> get filteredProducts => _items;
  @override
  List<ProductModel> get paginatedProducts => _items;
  @override
  List<ProductModel> get bestSellers => _items.take(6).toList();
  @override
  List<ProductModel> get newArrivals => _items.skip(2).take(6).toList();
  @override
  List<CategoryModel> get categories => _cats;
  @override
  bool get isLoading => false;
}

class FakeWishlistProvider extends WishlistProvider {
  FakeWishlistProvider(this._items);
  final List<ProductModel> _items;
  @override
  List<ProductModel> get wishlistItems => _items;
  @override
  int get itemCount => _items.length;
  @override
  bool get isLoading => false;
}

class FakeCartProvider extends CartProvider {
  FakeCartProvider(this._items);
  final List<CartItemModel> _items;
  @override
  List<CartItemModel> get items => _items;
  @override
  int get itemCount => _items.length;
}

class FakeOrderProvider extends OrderProvider {
  FakeOrderProvider(this._orders);
  final List<OrderModel> _orders;
  @override
  List<OrderModel> get orders => _orders;
  @override
  bool get isLoading => false;
}

ProductModel _p(int i) => ProductModel(
      id: i,
      title: 'Merino Wool Overcoat With Long Name $i',
      slug: 'product-$i',
      price: 249.99,
      originalPrice: 399.99,
      rating: 4.8,
      reviewCount: 24,
      image: 'https://example.com/$i.jpg',
      categoryName: 'Outerwear',
      stockQuantity: 5,
    );

CartItemModel _ci(int i) => CartItemModel(
      id: 'c$i',
      productId: i,
      title: 'Merino Wool Overcoat With Long Name $i',
      price: 249.99,
      quantity: 2,
      image: 'https://example.com/$i.jpg',
      selectedSize: 'M',
      selectedColor: 'Black',
    );

OrderModel _o(int i) => OrderModel(
      id: i,
      date: DateTime(2026, 1, 1),
      status: i.isEven ? 'shipped' : 'processing',
      subtotal: 1249.99,
      total: 1249.99,
      paymentMethod: 'cod',
      items: [_ci(i)],
    );

Widget _app(Widget home, Size size, double scale) {
  final products = List.generate(10, _p);
  final categories = [
    CategoryModel(id: 1, name: 'Amber & Vanilla'),
    CategoryModel(id: 2, name: 'Fresh & Citrus'),
    CategoryModel(id: 3, name: 'Woody & Leather'),
  ];

  return MultiProvider(
    providers: [
      ChangeNotifierProvider<ProductProvider>.value(
        value: FakeProductProvider(products, categories),
      ),
      ChangeNotifierProvider<WishlistProvider>.value(
        value: FakeWishlistProvider(products.take(3).toList()),
      ),
      ChangeNotifierProvider<CartProvider>.value(
        value: FakeCartProvider(List.generate(3, _ci)),
      ),
      ChangeNotifierProvider<OrderProvider>.value(
        value: FakeOrderProvider(List.generate(4, _o)),
      ),
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => CmsProvider()),
      ChangeNotifierProvider(create: (_) => CheckoutProvider()),
      ChangeNotifierProvider(create: (_) => SettingsProvider()),
    ],
    child: MediaQuery(
      data: MediaQueryData(
        size: size,
        devicePixelRatio: 1,
        textScaler: TextScaler.linear(scale),
      ),
      child: MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: home,
      ),
    ),
  );
}

void main() {
  const reportPath = r'C:\Users\jahangir.ali\AppData\Local\Temp\kilo\ovf_report.txt';
  File(reportPath).writeAsStringSync('');

  const viewports = <Size>[
    Size(320, 640),
    Size(360, 640),
    Size(375, 667),
    Size(390, 844),
    Size(412, 915),
    Size(430, 932),
  ];
  const scales = <double>[1.0, 1.15, 1.3, 1.5];

  final screens = <String, Widget Function()>{
    'MainNav': () => const MainNavigationScreen(),
    'Home': () => HomeScreen(onNavigateToShop: () {}, onNavigateTab: (i) {}),
    'Shop': () => ShopScreen(onNavigateTab: (i) {}),
    'Wishlist': () =>
        WishlistScreen(onNavigateToShop: () {}, onNavigateTab: (i) {}),
    'Cart': () => CartScreen(onNavigateToShop: () {}, onNavigateTab: (i) {}),
    'Profile': () => ProfileScreen(onNavigateTab: (i) {}),
    'Orders': () => const OrdersScreen(),
    'Login': () => const LoginScreen(),
    'Signup': () => const SignupScreen(),
    'ForgotPassword': () => const ForgotPasswordScreen(),
    'About': () => const AboutScreen(),
    'Contact': () => const ContactScreen(),
    'Checkout': () => const CheckoutScreen(),
  };

  for (final entry in screens.entries) {
    for (final size in viewports) {
      for (final scale in scales) {
        testWidgets(
          '${entry.key} @ ${size.width.toInt()}x${size.height.toInt()} @${scale}x',
          (tester) async {
            tester.view.physicalSize = size;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            final caught = <String>[];
            final prev = FlutterError.onError;
            FlutterError.onError = (details) {
              final full = details.toString();
              if (full.contains('overflowed by') ||
                  full.contains('SliverGeometry is not valid')) {                final m = RegExp(r'A RenderFlex (overflowed[^\n]*)')
                    .firstMatch(full);
                final s = RegExp(r'SliverGeometry is not valid[^\n]*')
                    .firstMatch(full);
                final w = RegExp(
                  r'The relevant error-causing widget was:\s*\n\s*([^\n]+)',
                ).firstMatch(full);
                caught.add('${(m != null && m.groupCount >= 1) ? m.group(1) : (s != null ? 'bad sliver geometry' : '?')}'
                    '  <<  ${(w != null && w.groupCount >= 1) ? w.group(1) : '?'}');
                if (caught.length == 1) {
                  File('$reportPath.${entry.key}.txt').writeAsStringSync(full);
                }
              } else if (!full.contains('ImageCodec') &&
                  !full.contains('HttpException') &&
                  !full.contains('SocketException') &&
                  !full.contains('Failed host lookup') &&
                  !full.contains('NetworkImageLoadException')) {
                final other = RegExp(
                  r'thrown during [^\n]*:\s*\n\s*(.+)',
                ).firstMatch(full);
                caught.add('OTHER: '
                    '${other != null && other.groupCount >= 1 ? other.group(1) : 'unknown'}');
              }
              prev?.call(details);
            };
            addTearDown(() => FlutterError.onError = prev);

            await tester.pumpWidget(_app(entry.value(), size, scale));
            await tester.pump(const Duration(milliseconds: 900));

            // Scroll the page so lazy slivers build. Not every state scrolls.
            final scrollables = find.byType(Scrollable);
            if (scrollables.evaluate().isNotEmpty) {
              await tester.drag(
                scrollables.first,
                const Offset(0, -3000),
                warnIfMissed: false,
              );
              await tester.pump(const Duration(milliseconds: 600));
            }

            // ignore: avoid_print
            File(reportPath).writeAsStringSync(
              'OVERFLOW>> ${entry.key} '
              '${size.width.toInt()}x${size.height.toInt()} @${scale}x :: '
              '${caught.isEmpty ? "clean" : caught.join(" ~~ ")}\n',              mode: FileMode.append,
            );
          },
        );
      }
    }
  }
}
