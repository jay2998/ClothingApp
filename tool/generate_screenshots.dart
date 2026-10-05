import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:e_commerce_app/models/cart_model.dart';
import 'package:e_commerce_app/models/category_model.dart';
import 'package:e_commerce_app/models/order_model.dart';
import 'package:e_commerce_app/models/product_model.dart';
import 'package:e_commerce_app/models/user_model.dart';
import 'package:e_commerce_app/providers/auth_provider.dart';
import 'package:e_commerce_app/providers/cart_provider.dart';
import 'package:e_commerce_app/providers/checkout_provider.dart';
import 'package:e_commerce_app/providers/cms_provider.dart';
import 'package:e_commerce_app/providers/order_provider.dart';
import 'package:e_commerce_app/providers/product_provider.dart';
import 'package:e_commerce_app/providers/wishlist_provider.dart';
import 'package:e_commerce_app/screens/auth/forgot_password_screen.dart';
import 'package:e_commerce_app/screens/auth/login_screen.dart';
import 'package:e_commerce_app/screens/auth/signup_screen.dart';
import 'package:e_commerce_app/screens/cart/cart_screen.dart';
import 'package:e_commerce_app/screens/checkout/checkout_screen.dart';
import 'package:e_commerce_app/screens/checkout/order_success_screen.dart';
import 'package:e_commerce_app/screens/info/about_screen.dart';
import 'package:e_commerce_app/screens/info/contact_screen.dart';
import 'package:e_commerce_app/screens/main_navigation_screen.dart';
import 'package:e_commerce_app/screens/orders/order_detail_screen.dart';
import 'package:e_commerce_app/screens/orders/orders_screen.dart';
import 'package:e_commerce_app/screens/profile/profile_screen.dart';
import 'package:e_commerce_app/screens/shop/product_detail_screen.dart';
import 'package:e_commerce_app/screens/shop/shop_screen.dart';
import 'package:e_commerce_app/screens/wishlist/wishlist_screen.dart';

/// Output directory, relative to this file (tool/).
const _out = r'../screenshots';

// ---------------------------------------------------------------------------
// Real fonts, registered under the names google_fonts requests so text is
// readable instead of the test placeholder boxes.
// ---------------------------------------------------------------------------
Future<void> _loadFont(String family, String path) async {
  final bytes = File(path).readAsBytesSync();
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)));
  await loader.load();
}

Future<void> _loadFonts() async {
  GoogleFonts.config.allowRuntimeFetching = false;
  const a = r'C:\Windows\Fonts\';
  // Manrope — the UI face. Note google_fonts names the normal style
  // "<Family>_regular" and the bold styles "<Family>_<weight>".
  await _loadFont('Manrope_regular', '${a}segoeui.ttf');
  await _loadFont('Manrope_400', '${a}segoeui.ttf');
  await _loadFont('Manrope_500', '${a}segoeui.ttf');
  await _loadFont('Manrope_600', '${a}seguisb.ttf');
  await _loadFont('Manrope_700', '${a}seguisb.ttf');
  await _loadFont('Manrope_800', '${a}seguisb.ttf');
  // Playfair Display — headlines
  await _loadFont('PlayfairDisplay_600', '${a}georgiab.ttf');
  await _loadFont('PlayfairDisplay_700', '${a}georgiab.ttf');
  // Legacy Inter families, in case anything still resolves them
  await _loadFont('Inter_regular', '${a}arial.ttf');
  await _loadFont('Inter_500', '${a}arial.ttf');
  await _loadFont('Inter_600', '${a}arialbd.ttf');
  await _loadFont('Inter_700', '${a}arialbd.ttf');
}

// ---------------------------------------------------------------------------
// Fake data
// ---------------------------------------------------------------------------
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
  @override
  double get subtotal =>
      _items.fold(0.0, (sum, i) => sum + i.price * i.quantity);
  @override
  double get discount => 50.0;
  @override
  double get shippingFee => 0;
  @override
  double get grandTotal => subtotal - discount;
}

class FakeOrderProvider extends OrderProvider {
  FakeOrderProvider(this._orders);
  final List<OrderModel> _orders;
  @override
  List<OrderModel> get orders => _orders;
  @override
  bool get isLoading => false;
}

class FakeAuthProvider extends AuthProvider {
  @override
  bool get isAuthenticated => true;

  @override
  UserModel? get user => UserModel(
        id: 7,
        firstName: 'Areeba',
        lastName: 'Khan',
        email: 'areeba.khan@example.com',
        phone: '+92 300 1234567',
      );
}

ProductModel _p(int i) => ProductModel(
      id: i,
      title: [
        'Merino Wool Overcoat',
        'Organic Cotton Shirt',
        'Italian Knit Cardigan',
        'Tailored Wool Trousers',
        'Cashmere Scarf',
        'Linen Summer Dress',
        'Suede Chelsea Boots',
        'Silk Bias Gown',
      ][i % 8],
      slug: 'product-$i',
      price: [249.0, 89.0, 179.0, 159.0, 69.0, 139.0, 199.0, 319.0][i % 8],
      originalPrice: [399.0, 129.0, 249.0, 219.0, 99.0, 189.0, 279.0, 449.0][i % 8],
      rating: 4.8,
      reviewCount: 124,
      image: 'https://example.com/$i.jpg',
      categoryName: 'Outerwear',
      department: i.isEven ? 'women' : 'men',
      sizes: const ['S', 'M', 'L', 'XL'],
      colors: const ['Black', 'Navy', 'Camel'],
      stockQuantity: i == 5 ? 0 : 8,
      description:
          'Cut from a long-wearing wool blend and finished by hand in a small '
          'atelier. A relaxed silhouette that holds its shape season after '
          'season, with a clean half lining and reinforced seams.',
      material: '80% Merino Wool, 20% Recycled Polyamide',
      fit: 'Regular fit, mid weight',
      care: 'Dry clean only. Store on a broad-shouldered hanger.',
      isBestSeller: i < 3,
    );

CartItemModel _ci(int i) => CartItemModel(
      id: 'c$i',
      productId: i,
      title: [
        'Merino Wool Overcoat',
        'Organic Cotton Shirt',
        'Italian Knit Cardigan',
      ][i % 3],
      price: [249.0, 89.0, 179.0][i % 3],
      quantity: i % 2 == 0 ? 1 : 2,
      image: 'https://example.com/$i.jpg',
      selectedSize: ['S', 'M', 'L'][i % 3],
      selectedColor: ['Black', 'Navy', 'Camel'][i % 3],
    );

OrderModel _o(int i) => OrderModel(
      id: 1042 + i,
      date: DateTime(2026, 8, 12 + i),
      status: ['shipped', 'delivered', 'processing', 'cancelled'][i % 4],
      subtotal: 728.0 + i * 40,
      total: 728.0 + i * 40,
      paymentMethod: i.isEven ? 'jazzcash' : 'cod',
      items: [_ci(i), _ci(i + 1)],
    );

Widget _app(Widget home) {
  final products = List.generate(8, _p);
  final cats = [
    CategoryModel(id: 1, name: 'Amber & Vanilla'),
    CategoryModel(id: 2, name: 'Floral'),
    CategoryModel(id: 3, name: 'Fresh & Citrus'),
    CategoryModel(id: 4, name: 'Woody & Leather'),
    CategoryModel(id: 5, name: 'Tailoring'),
  ];
  final orders = List.generate(4, _o);

  return MultiProvider(
    providers: [
      ChangeNotifierProvider<ProductProvider>.value(
        value: FakeProductProvider(products, cats),
      ),
      ChangeNotifierProvider<WishlistProvider>.value(
        value: FakeWishlistProvider(products.take(3).toList()),
      ),
      ChangeNotifierProvider<CartProvider>.value(
        value: FakeCartProvider([_ci(0), _ci(1), _ci(2)]),
      ),
      ChangeNotifierProvider<OrderProvider>.value(
        value: FakeOrderProvider(orders),
      ),
      ChangeNotifierProvider<AuthProvider>.value(value: FakeAuthProvider()),
      ChangeNotifierProvider(create: (_) => CmsProvider()),
      ChangeNotifierProvider(create: (_) => CheckoutProvider()),
    ],
    child: MediaQuery(
      data: const MediaQueryData(size: Size(412, 915), devicePixelRatio: 1),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF3EEE4), // linen
        ),
        home: home,
      ),
    ),
  );
}

void main() {
  setUpAll(_loadFonts);

  setUp(() {
    Directory(_out).createSync(recursive: true);
    // The test VM has no platform plugins, so path_provider calls (used by the
    // HTTP client, storage and image cache) would otherwise throw.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => Directory.systemTemp.path,
    );
  });

  final pages = <String, Widget>{
    '01-home': const MainNavigationScreen(),
    '02-shop': ShopScreen(onNavigateTab: (i) {}),
    '03-wishlist': WishlistScreen(onNavigateToShop: () {}, onNavigateTab: (i) {}),
    '04-cart': CartScreen(onNavigateToShop: () {}, onNavigateTab: (i) {}),
    '05-profile': ProfileScreen(onNavigateTab: (i) {}),
    '06-orders': const OrdersScreen(),
    '07-order-detail': OrderDetailScreen(
      orderId: 1042,
      initialOrder: _o(0),
    ),
    '08-checkout': const CheckoutScreen(),
    '09-order-success': OrderSuccessScreen(order: _o(0)),
    '10-product-detail': ProductDetailScreen(product: _p(0)),
    '11-login': const LoginScreen(),
    '12-signup': const SignupScreen(),
    '13-forgot-password': const ForgotPasswordScreen(),
    '14-about': const AboutScreen(),
    '15-contact': const ContactScreen(),
  };

  for (final entry in pages.entries) {
    testWidgets(entry.key, (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_app(entry.value));
      await tester.pump(const Duration(milliseconds: 800));

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$_out\\${entry.key}.png'),
      );
    });
  }
}
