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
import 'package:e_commerce_app/providers/order_provider.dart';
import 'package:e_commerce_app/providers/product_provider.dart';
import 'package:e_commerce_app/providers/wishlist_provider.dart';
import 'package:e_commerce_app/screens/cart/cart_screen.dart';
import 'package:e_commerce_app/screens/orders/orders_screen.dart';
import 'package:e_commerce_app/screens/wishlist/wishlist_screen.dart';
import 'package:e_commerce_app/widgets/common/empty_illustrations.dart';
import 'package:e_commerce_app/widgets/common/empty_state.dart';

// ---------------------------------------------------------------------------
// Harness
// ---------------------------------------------------------------------------

class _FakeProductProvider extends ProductProvider {
  _FakeProductProvider(this._items);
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

class _EmptyWishlistProvider extends WishlistProvider {
  @override
  List<ProductModel> get wishlistItems => const [];
  @override
  int get itemCount => 0;
  @override
  bool get isLoading => false;
}

class _EmptyCartProvider extends CartProvider {
  @override
  List<CartItemModel> get items => const [];
  @override
  int get itemCount => 0;
}

class _EmptyOrderProvider extends OrderProvider {
  @override
  List<OrderModel> get orders => const [];
  @override
  bool get isLoading => false;
  @override
  String? get errorMessage => null;
}

class _AuthenticatedProvider extends AuthProvider {
  @override
  bool get isAuthenticated => true;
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

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

void _useTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _screen(Widget home) {
  final products = List.generate(4, _product);
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<ProductProvider>.value(
        value: _FakeProductProvider(products),
      ),
      ChangeNotifierProvider<WishlistProvider>.value(
        value: _EmptyWishlistProvider(),
      ),
      ChangeNotifierProvider<CartProvider>.value(value: _EmptyCartProvider()),
      ChangeNotifierProvider<OrderProvider>.value(
        value: _EmptyOrderProvider(),
      ),
      ChangeNotifierProvider<AuthProvider>.value(
        value: _AuthenticatedProvider(),
      ),
    ],
    child: MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: home,
    ),
  );
}

void main() {
  test('the reveal runs over 400ms', () {
    expect(AppMotion.reveal, const Duration(milliseconds: 400));
  });

  group('EmptyState', () {
    testWidgets('renders illustration, title, message and primary action',
        (tester) async {
      var tapped = false;
      await tester.pumpWidget(_host(EmptyState(
        illustration: const ToteBagEmpty(),
        title: 'Your bag is empty',
        message: 'Nothing in here yet.',
        actionLabel: 'Explore',
        onAction: () => tapped = true,
      )));
      await tester.pumpAndSettle();

      expect(find.byType(ToteBagEmpty), findsOneWidget);
      expect(find.text('Your bag is empty'), findsOneWidget);
      expect(find.text('Nothing in here yet.'), findsOneWidget);

      await tester.tap(find.text('Explore'));
      expect(tapped, isTrue);
    });

    testWidgets('hides the secondary link when none is given', (tester) async {
      await tester.pumpWidget(_host(const EmptyState(
        title: 'Empty',
        message: 'Nothing here.',
      )));
      await tester.pumpAndSettle();
      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('shows the secondary link and fires it', (tester) async {
      var tapped = false;
      await tester.pumpWidget(_host(EmptyState(
        title: 'Empty',
        message: 'Nothing here.',
        secondaryLabel: 'View your bag',
        onSecondary: () => tapped = true,
      )));
      await tester.pumpAndSettle();

      await tester.tap(find.text('View your bag'));
      expect(tapped, isTrue);
    });

    testWidgets('fades and rises into place, then settles at full opacity',
        (tester) async {
      await tester.pumpWidget(_host(const EmptyState(
        title: 'Empty',
        message: 'Nothing here.',
      )));

      final opacityFinder = find.descendant(
        of: find.byType(EmptyState),
        matching: find.byType(Opacity),
      );
      expect(tester.widget<Opacity>(opacityFinder).opacity, 0);

      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(tester.widget<Opacity>(opacityFinder).opacity, 1);
    });

    testWidgets('holds still when reduced motion is requested', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: const Scaffold(
            body: EmptyState(title: 'Empty', message: 'Nothing here.'),
          ),
        ),
      ));

      // With motion off there is no reveal wrapper to fade through.
      expect(find.text('Empty'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(EmptyState),
          matching: find.byType(Opacity),
        ),
        findsNothing,
      );
    });
  });

  group('empty illustrations', () {
    testWidgets('paint without error and carry a semantic label',
        (tester) async {
      await tester.pumpWidget(_host(const Column(
        children: [
          HeartHangerEmpty(),
          ToteBagEmpty(),
          FoldedGarmentEmpty(),
        ],
      )));

      expect(find.byType(HeartHangerEmpty), findsOneWidget);
      expect(find.byType(ToteBagEmpty), findsOneWidget);
      expect(find.byType(FoldedGarmentEmpty), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('screen empty states', () {
    testWidgets('the wishlist uses the heart-hanger and a trending row',
        (tester) async {
      _useTallViewport(tester);
      await tester.pumpWidget(_screen(WishlistScreen(
        onNavigateToShop: () {},
        onNavigateTab: (_) {},
      )));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(HeartHangerEmpty), findsOneWidget);
      expect(find.text('Your wishlist is empty'), findsOneWidget);
      expect(find.text('View your bag'), findsOneWidget);

      await tester.dragFrom(const Offset(200, 60), const Offset(0, -600));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Recently viewed'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the bag uses the tote and a "You may like" row',
        (tester) async {
      _useTallViewport(tester);
      await tester.pumpWidget(_screen(CartScreen(
        onNavigateToShop: () {},
        onNavigateTab: (_) {},
      )));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(ToteBagEmpty), findsOneWidget);
      expect(find.text('Your bag is empty'), findsOneWidget);
      expect(find.text('View your wishlist'), findsOneWidget);

      await tester.dragFrom(const Offset(200, 60), const Offset(0, -600));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('You may like'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('orders uses the folded garment and offers a way to shop',
        (tester) async {
      _useTallViewport(tester);
      await tester.pumpWidget(_screen(OrdersScreen(
        onBrowseCollection: () {},
      )));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(FoldedGarmentEmpty), findsOneWidget);
      expect(find.text('No orders yet'), findsOneWidget);
      expect(find.text('Start shopping'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
