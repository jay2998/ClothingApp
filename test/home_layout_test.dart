import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:e_commerce_app/models/category_model.dart';
import 'package:e_commerce_app/models/product_model.dart';
import 'package:e_commerce_app/providers/auth_provider.dart';
import 'package:e_commerce_app/providers/cart_provider.dart';
import 'package:e_commerce_app/providers/product_provider.dart';
import 'package:e_commerce_app/providers/wishlist_provider.dart';
import 'package:e_commerce_app/screens/home/home_screen.dart';

/// ProductProvider with canned data so screens can be laid out offline.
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

ProductModel _p(int i) => ProductModel(
      id: i,
      title: 'Merino Wool Overcoat $i',
      slug: 'product-$i',
      price: 249.99,
      originalPrice: 399.99,
      rating: 4.8,
      reviewCount: 24,
      image: 'https://example.com/$i.jpg',
      categoryName: 'Outerwear',
      stockQuantity: 5,
    );

Widget _app(Widget home, Size size, double scale) {
  final products = List.generate(10, _p);
  final categories = [
    CategoryModel(id: 1, name: 'Amber & Vanilla'),
    CategoryModel(id: 2, name: 'Floral'),
    CategoryModel(id: 3, name: 'Fresh & Citrus'),
    CategoryModel(id: 4, name: 'Woody & Leather'),
    CategoryModel(id: 5, name: 'Musk & Woods'),
  ];

  return MultiProvider(
    providers: [
      ChangeNotifierProvider<ProductProvider>.value(
        value: FakeProductProvider(products, categories),
      ),
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => CartProvider()),
      ChangeNotifierProvider(create: (_) => WishlistProvider()),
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
  const viewports = <Size>[Size(360, 640), Size(412, 896), Size(412, 915)];
  const scales = <double>[1.0, 1.15, 1.3];

  for (final size in viewports) {
    for (final scale in scales) {
      final label = '${size.width.toInt()}x${size.height.toInt()} @${scale}x';

      testWidgets('HomeScreen ($label)', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_app(
          HomeScreen(onNavigateToShop: () {}, onNavigateTab: (i) {}),
          size,
          scale,
        ));
        // Let images fail, shimmer settle, and the parallax build.
        await tester.pump(const Duration(milliseconds: 900));

        final errors = <String>[];
        for (final e in <Object?>[tester.takeException()]) {
          if (e != null) errors.add('$e');
        }
        expect(errors, isEmpty, reason: label);
      });
    }
  }

  group('home top bar wordmark centring', () {
    const viewports = <Size>[Size(360, 640), Size(412, 896), Size(412, 915)];

    for (final size in viewports) {
      final label = '${size.width.toInt()}x${size.height.toInt()}';

      testWidgets('ALMINA sits on the centre line ($label)', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_app(
          HomeScreen(onNavigateToShop: () {}, onNavigateTab: (i) {}),
          size,
          1.0,
        ));
        await tester.pump(const Duration(milliseconds: 900));

        final logo = tester.getRect(find.text('ALMINA'));
        final menu = tester.getRect(find.byIcon(Icons.menu_rounded));
        final trailing = tester.getRect(find.byIcon(Icons.shopping_bag_outlined));

        // The wordmark must sit on the middle of the screen, not on the
        // midpoint of the gap between the menu and the two action buttons,
        // which is ~21px left of centre because the trailing side is wider.
        final logoCentre = (logo.left + logo.right) / 2;
        final screenCentre = size.width / 2;
        expect((logoCentre - screenCentre).abs(), lessThanOrEqualTo(0.5),
            reason: '$label: wordmark centre ${logoCentre.toStringAsFixed(1)} '
                'vs screen centre $screenCentre');

        // And the buttons must not creep under it.
        expect(menu.right, lessThan(logo.left));
        expect(trailing.left, greaterThan(logo.right));
      });
    }
  });
}
