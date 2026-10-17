// Motion and accessibility guarantees:
//   * every page survives 1.5x system text on the two target viewports
//   * the reduced-motion preference is honoured
//
// Run with: flutter test test/motion_accessibility_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:e_commerce_app/core/constants/app_motion.dart';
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
import 'package:e_commerce_app/screens/home/home_screen.dart';
import 'package:e_commerce_app/widgets/common/shimmer_loading.dart';
import 'package:e_commerce_app/widgets/common/staggered_cell.dart';

class FakeProductProvider extends ProductProvider {
  FakeProductProvider(this._items, this._cats);
  final List<ProductModel> _items;
  final List<CategoryModel> _cats;
  @override
  List<ProductModel> get allProducts => _items;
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
  @override
  int get itemCount => 2;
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
  @override
  List<OrderModel> get orders => <OrderModel>[];
  @override
  bool get isLoading => false;
}

void main() {
  ProductModel product(int i) => ProductModel(
    id: i,
    title: 'Merino Wool Overcoat With A Long Name $i',
    slug: 'p$i',
    price: 249.99,
    originalPrice: 399.99,
    image: 'https://example.com/$i.jpg',
    categoryName: 'Outerwear',
    stockQuantity: 5,
    colors: const ['Black', 'Navy', 'Camel'],
  );

  Widget app(Widget home, Size size, double scale, {bool reduced = false}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ProductProvider>.value(
          value: FakeProductProvider(List.generate(10, product), [
            CategoryModel(id: 1, name: 'Outerwear'),
            CategoryModel(id: 2, name: 'Knitwear'),
          ]),
        ),
        ChangeNotifierProvider<WishlistProvider>.value(
          value: FakeWishlistProvider(),
        ),
        ChangeNotifierProvider<CartProvider>.value(
          value: FakeCartProvider(const []),
        ),
        ChangeNotifierProvider<OrderProvider>.value(value: FakeOrderProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CmsProvider()),
      ],
      child: MediaQuery(
        data: MediaQueryData(
          size: size,
          devicePixelRatio: 1,
          textScaler: TextScaler.linear(scale),
          disableAnimations: reduced,
        ),
        child: MaterialApp(debugShowCheckedModeBanner: false, home: home),
      ),
    );
  }

  for (final size in const <Size>[Size(360, 640), Size(412, 915)]) {
    testWidgets(
      'home survives 1.5x text at ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          app(
            HomeScreen(onNavigateToShop: () {}, onNavigateTab: (i) {}),
            size,
            1.5,
          ),
        );
        await tester.pump(const Duration(milliseconds: 900));
        expect(tester.takeException(), isNull);
      },
    );
  }

  /// Pumps a single staggered cell, optionally with the platform's
  /// "reduce motion" accessibility feature switched on.
  Future<Finder> pumpCell(WidgetTester tester, {required bool reduced}) async {
    if (reduced) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
    }
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            scrollDirection: Axis.horizontal,
            children: const [
              SizedBox(
                width: 80,
                child: StaggeredCell(index: 4, child: Text('a')),
              ),
            ],
          ),
        ),
      ),
    );

    return find.descendant(
      of: find.byType(StaggeredCell),
      matching: find.byType(FadeTransition),
    );
  }

  testWidgets('staggered cells skip their delay when motion is reduced', (
    tester,
  ) async {
    final cell = await pumpCell(tester, reduced: true);

    // A single frame, with no elapsed time: the cell must already be visible.
    await tester.pump();
    expect(tester.widget<FadeTransition>(cell).opacity.value, 1.0);
  });

  testWidgets('staggered cells animate normally when motion is allowed', (
    tester,
  ) async {
    final cell = await pumpCell(tester, reduced: false);

    await tester.pump();
    // Still hidden: index 4 waits out its stagger before revealing.
    expect(tester.widget<FadeTransition>(cell).opacity.value, lessThan(1.0));

    // The stagger timer fires during the clock jump; the controller then needs
    // its own frame to run the fade to the end.
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.widget<FadeTransition>(cell).opacity.value, 1.0);
  });

  /// Pumps a shimmer placeholder with the platform's reduced-motion setting
  /// switched on or off.
  Future<void> pumpShimmer(WidgetTester tester, {required bool reduced}) async {
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: const Size(412, 915),
          disableAnimations: reduced,
        ),
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 80,
                height: 40,
                child: ShimmerLoading(child: ShimmerBox(width: 80, height: 40)),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('shimmers hold still when motion is reduced', (tester) async {
    await pumpShimmer(tester, reduced: true);

    // No sweep is laid over the placeholder at all: it reads as a loading
    // frame through its tint, with nothing travelling across it.
    expect(find.byType(ShaderMask), findsNothing);
    expect(find.byType(ShimmerBox), findsOneWidget);
  });

  testWidgets('shimmers sweep when motion is allowed', (tester) async {
    await pumpShimmer(tester, reduced: false);

    expect(find.byType(ShaderMask), findsOneWidget);
    // Scoped to the placeholder: the app has animated builders of its own, and
    // only the shimmer's sweep is under test here.
    final sweep =
        tester
                .widget<AnimatedBuilder>(
                  find.descendant(
                    of: find.byType(ShimmerLoading),
                    matching: find.byType(AnimatedBuilder),
                  ),
                )
                .animation
            as Animation<double>;
    final before = sweep.value;

    await tester.pump(const Duration(milliseconds: 400));

    expect(sweep.value, isNot(before));
    expect(tester.takeException(), isNull);
  });

  test('motion tokens are 150/250/300 with a 45ms stagger', () {
    expect(AppMotion.fast.inMilliseconds, 150);
    expect(AppMotion.base.inMilliseconds, 250);
    expect(AppMotion.slow.inMilliseconds, 300);
    expect(AppMotion.stagger.inMilliseconds, 45);
  });
}
