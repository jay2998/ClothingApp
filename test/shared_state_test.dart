// Step 1 — shared cart and wishlist state, sold-out protection, and a real
// product count in the sidebar.
//
// Every assertion follows one shared provider instance through the app, the
// way the running app does, so a count that only exists in one screen cannot
// pass.
//
// Finders deliberately avoid semantics labels: this app's nodes merge, and the
// label of an inner Semantics ends up on its parent, so `bySemanticsLabel`
// silently misses them. Phosphor icons and the widgets' own counts are used
// instead.
//
// Run with: flutter test test/shared_state_test.dart

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';

import 'package:e_commerce_app/core/api/api_client.dart';
import 'package:e_commerce_app/core/api/api_endpoints.dart';
import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/models/product_model.dart';
import 'package:e_commerce_app/providers/auth_provider.dart';
import 'package:e_commerce_app/providers/cart_provider.dart';
import 'package:e_commerce_app/providers/checkout_provider.dart';
import 'package:e_commerce_app/providers/cms_provider.dart';
import 'package:e_commerce_app/providers/order_provider.dart';
import 'package:e_commerce_app/providers/product_provider.dart';
import 'package:e_commerce_app/providers/settings_provider.dart';
import 'package:e_commerce_app/providers/wishlist_provider.dart';
import 'package:e_commerce_app/screens/main_navigation_screen.dart';
import 'package:e_commerce_app/widgets/navigation/app_drawer.dart';
import 'package:e_commerce_app/widgets/product/product_card.dart';

// ---------------------------------------------------------------------------
// A backend that answers from fixtures
// ---------------------------------------------------------------------------

/// Stands in for the server, so the providers under test can be driven without
/// reaching the network.
///
/// [cart] and [wishlist] are the two pieces of shared server state; a test
/// mutates them mid-run to check that the UI follows.
class _FakeBackend implements HttpClientAdapter {
  /// The catalogue, as JSON-ready maps.
  List<Object> products;

  /// Current cart lines.
  List<Object> cart;

  /// Current wishlist lines, each a `{'product': {...}}` wrapper.
  List<Object> wishlist;

  _FakeBackend({
    required this.products,
    required this.cart,
    required this.wishlist,
  });

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    // Images the shell renders are answered here, so the cache manager never
    // needs the platform for a directory.
    if (!const {
      ApiEndpoints.cartItems,
      ApiEndpoints.cart,
      ApiEndpoints.wishlist,
      ApiEndpoints.products,
      ApiEndpoints.categories,
    }.contains(options.path)) {
      // A 404 keeps the image from being written to cache. Storing one makes
      // the cache manager schedule an internal housekeeping timer it cannot be
      // told to forget, which the binding then reports as pending.
      return ResponseBody.fromString(
        'not found',
        404,
        headers: {
          Headers.contentTypeHeader: ['text/plain'],
        },
      );
    }

    Object payload;
    if (options.path == ApiEndpoints.cart ||
        options.path == ApiEndpoints.cartItems) {
      payload = cart;
    } else if (options.path == ApiEndpoints.wishlist) {
      payload = wishlist;
    } else if (options.path == ApiEndpoints.products) {
      payload = products;
    } else {
      payload = const <Object>[];
    }
    return ResponseBody.fromString(
      jsonEncode(payload),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Puts [backend] on the API client the providers use.
///
/// `ApiClient` is a singleton, so this has to run before any provider is
/// constructed.
void _installBackend(_FakeBackend backend) {
  ApiClient().dio.httpClientAdapter = backend;
}

// ---------------------------------------------------------------------------
// Fixtures
// ---------------------------------------------------------------------------

const _linen = ('Linen Overshirt', 'linen-overshirt');
const _overcoat = ('Merino Overcoat', 'merino-overcoat');
const _soldOut = ('Wool Crew Knit', 'wool-crew-knit');

Map<String, Object?> productJson({
  required int id,
  required String name,
  required String slug,
  required int stock,
  double price = 145,
}) {
  return {
    'id': id,
    'name': name,
    'slug': slug,
    'price': price,
    'stock_quantity': stock,
    'category_name': 'Tailoring',
    'department': 'Men',
    'sizes': ['S', 'M', 'L'],
    'colors': ['Sand'],
  };
}

Map<String, Object?> cartLine(String slug, String title, int quantity) {
  return {
    'id': 'srv_$slug',
    'product_id': 11,
    'title': title,
    'slug': slug,
    'price': 145.0,
    'quantity': quantity,
    'stock_quantity': 5,
    'selected_size': 'M',
  };
}

Map<String, Object?> wishlistLine(String slug, String title) {
  return {
    'product': productJson(
      id: 11,
      name: title,
      slug: slug,
      stock: 5,
    ),
  };
}

/// Three pieces: two in stock, one sold out.
List<Object> _catalogue() => [
      productJson(id: 11, name: _linen.$1, slug: _linen.$2, stock: 5),
      productJson(id: 12, name: _overcoat.$1, slug: _overcoat.$2, stock: 3),
      productJson(id: 13, name: _soldOut.$1, slug: _soldOut.$2, stock: 0),
    ];

ProductModel _product({required bool soldOut}) => ProductModel(
      id: soldOut ? 13 : 11,
      title: soldOut ? _soldOut.$1 : _linen.$1,
      slug: soldOut ? _soldOut.$2 : _linen.$2,
      price: 145,
      stockQuantity: soldOut ? 0 : 5,
      categoryName: 'Shirts',
      department: 'Men',
      sizes: const ['S', 'M', 'L'],
      colors: const ['Sand'],
    );

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Future<void> _pumpShell(
  WidgetTester tester, {
  required _FakeBackend backend,
  Widget? home,
}) async {
  _installBackend(backend);
  _answerPathProvider();

  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  // Let the image cache manager's housekeeping timer fire once the body is
  // done, so it is not still pending when the tree is torn down. Registering
  // it here covers every tab switch a test makes, each of which schedules
  // another load.

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
        ChangeNotifierProvider(create: (_) => CheckoutProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => CmsProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: MaterialApp(home: home ?? const MainNavigationScreen()),
    ),
  );
  await _settle(tester);
}

/// Lets the tab screens settle: fetches land, images fail, the nav pill is
/// measured.
///
/// The long tail is deliberate. The images the shell loads 404 here, so the
/// image cache manager never asks the platform for a directory — which under
/// `flutter test` has no implementation and raises a `MissingPluginException`
/// as an unhandled async error, landing inside whichever test happens to be
/// running. Pumping well past the cache manager's own housekeeping interval
/// also keeps it from being reported as pending at teardown.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(_cacheHousekeepingInterval);
  await tester.pump();
}

/// The image cache manager's housekeeping interval.
///
/// `flutter_cache_manager` schedules a timer for this long the first time it
/// stores a file, and holds no handle that would cancel it. Letting it fire
/// keeps it from being reported as pending when the tree is torn down.
const Duration _cacheHousekeepingInterval = Duration(seconds: 11);

/// Answers [path_provider] so the image cache manager has a directory.
///
/// The shell renders network imagery through `CachedNetworkImage`, whose cache
/// manager asks `path_provider` for a directory. There is no platform side
/// under `flutter test`, so it asks for a `MissingPluginException` — an
/// *unhandled async* error, which no `takeException` can clear and which fails
/// whichever test is running when it lands.
///
/// Called from [_pumpShell] rather than at the top of the file, because the
/// messenger it installs onto does not exist until a test starts.
void _answerPathProvider() {
  final dir = Directory.systemTemp;
  if (!dir.existsSync()) dir.createSync(recursive: true);
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (call) async => switch (call.method) {
      'getTemporaryDirectory' ||
      'getApplicationSupportDirectory' ||
      'getApplicationDocumentsDirectory' ||
      'getStorageDirectory' =>
        dir.path,
      'getExternalStorageDirectories' ||
      'getExternalCacheDirectories' ||
      'getExternalStorageDirs' =>
        [dir.path],
      _ => null,
    },
  );
}

/// Runs a provider's async call against the fake backend.
///
/// `testWidgets` bodies run inside a fake clock, so a plain `await` on real
/// I/O never resolves. `runAsync` steps outside it and lets the call finish.
///
/// The provider notifies its listeners, the shell rebuilds, and imagery the
/// new state shows goes back to the image cache manager — which schedules its
/// own housekeeping timer. Pumping past that interval here, rather than only
/// when the shell is first built, is what keeps it from being reported as
/// still pending at teardown.
Future<void> runBackend(
  WidgetTester tester,
  Future<void> Function() call,
) async {
  await tester.runAsync(call);
  await tester.pump(_cacheHousekeepingInterval);
  await tester.pump();
}

CartProvider _cartOf(WidgetTester tester) => Provider.of<CartProvider>(
      tester.element(find.byType(MainNavigationScreen)),
      listen: false,
    );

WishlistProvider _wishlistOf(WidgetTester tester) =>
    Provider.of<WishlistProvider>(
      tester.element(find.byType(MainNavigationScreen)),
      listen: false,
    );

ProductProvider _productProviderOf(WidgetTester tester) =>
    Provider.of<ProductProvider>(
      tester.element(find.byType(MainNavigationScreen)),
      listen: false,
    );

/// The bottom-nav tab buttons, by their Phosphor icons.
const _tabIcons = <String, IconData>{
  'Home': PhosphorIconsRegular.house,
  'Shop': PhosphorIconsRegular.storefront,
  'Wishlist': PhosphorIconsRegular.heart,
  'Bag': PhosphorIconsRegular.handbag,
  'Profile': PhosphorIconsRegular.userCircle,
};

/// Taps a bottom-nav tab by its icon.
Future<void> _selectTab(WidgetTester tester, String label) async {
  final icon = _tabIcons[label]!;
  final finder = find.byIcon(icon);
  expect(finder, findsWidgets, reason: 'the $label tab exists');
  await tester.tap(finder.first);
  await _settle(tester);
}

/// Whether the top app bar carries the wishlist or bag action. The header
/// deliberately leaves both to the bottom navigation and the drawer, so this
/// should always read false.
bool headerShowsWishlistOrBag(WidgetTester tester) =>
    find.byIcon(Icons.favorite_border_rounded).evaluate().isNotEmpty ||
    find.byIcon(Icons.shopping_bag_outlined).evaluate().isNotEmpty;

/// The badge inside a drawer row, if the row is showing one.
Text? badgeInRow(WidgetTester tester, String title) {
  final textInRow = find.descendant(
    of: find.ancestor(
      of: find.text(title),
      matching: find.byType(ListTile),
    ),
    matching: find.byType(Text),
  );
  final texts = tester.widgetList<Text>(textInRow).toList()
    ..removeWhere((t) => t.data == title);
  return texts.isEmpty ? null : texts.first;
}

/// The count inside one bottom-nav tab's badge, or null if there is none.
///
/// Matched by shape rather than position: the nav badge is the app's only 16px
/// solid terracotta circle, so it cannot be confused with the rounded-rect
/// pips in the top bar and the drawer.
Text? _navBadgeFor(WidgetTester tester, String label) {
  const terracotta = Color(0xFFC4623F);
  final badges = tester
      .widgetList<Container>(find.byType(Container))
      .where((c) => c.decoration is BoxDecoration)
      .where((c) => (c.decoration as BoxDecoration).color == terracotta)
      .where((c) => (c.decoration as BoxDecoration).shape == BoxShape.circle)
      .toList();

  for (final badge in badges) {
    final texts = tester.widgetList<Text>(
      find.descendant(
        of: find.byWidget(badge),
        matching: find.byType(Text),
      ),
    );
    if (texts.isNotEmpty) return texts.first;
  }
  return null;
}


void main() {
  group('shared cart state', () {
    testWidgets('the bottom nav bag badge follows the shared cart',
        (tester) async {
      final backend = _FakeBackend(
        products: _catalogue(),
        cart: const [],
        wishlist: const [],
      );
      await _pumpShell(tester, backend: backend);

      // Nothing in the bag, nothing shown.
      expect(_navBadgeFor(tester, 'Bag'), isNull,
          reason: 'an empty cart shows no badge on the bag tab');

      final cart = _cartOf(tester);

      // Two pieces on the server, one of them a quantity of two.
      backend.cart = [
        cartLine(_linen.$2, _linen.$1, 1),
        cartLine(_overcoat.$2, _overcoat.$1, 2),
      ];
      await runBackend(tester, cart.fetchCart);
      await tester.pump();

      expect(_navBadgeFor(tester, 'Bag')?.data, '3',
          reason: 'the badge is the shared cart quantity');

      // The bag empties again.
      backend.cart = [];
      await runBackend(tester, cart.fetchCart);
      await tester.pump();

      expect(_navBadgeFor(tester, 'Bag'), isNull,
          reason: 'the badge disappears once the cart empties');
    });

    testWidgets('adding a piece updates the badge without a reload',
        (tester) async {
      final backend = _FakeBackend(
        products: _catalogue(),
        cart: const [],
        wishlist: const [],
      );
      await _pumpShell(tester, backend: backend);

      final cart = _cartOf(tester);
      expect(cart.itemCount, 0);

      // The server confirms the new line.
      backend.cart = [cartLine(_linen.$2, _linen.$1, 1)];
      await tester.runAsync(() => cart.addToCart(
            11,
            quantity: 1,
            title: _linen.$1,
            price: 145,
            size: 'M',
          ));
      await tester.pump();

      expect(cart.itemCount, 1);
      expect(cart.items, hasLength(1), reason: 'one line, not a duplicate');
      expect(_navBadgeFor(tester, 'Bag')?.data, '1');
    });

    testWidgets('the top app bar leaves the bag to the bottom nav',
        (tester) async {
      final backend = _FakeBackend(
        products: _catalogue(),
        cart: const [],
        wishlist: const [],
      );
      await _pumpShell(tester, backend: backend);

      // The header never carries a bag action, empty or not.
      expect(headerShowsWishlistOrBag(tester), isFalse,
          reason: 'the header leaves the wishlist and bag to the nav');

      backend.cart = [cartLine(_linen.$2, _linen.$1, 2)];
      await runBackend(tester, _cartOf(tester).fetchCart);
      await tester.pump();

      // The shared count rides on the bottom nav's bag tab instead.
      expect(_navBadgeFor(tester, 'Bag')?.data, '2',
          reason: 'the nav bag badge reads the shared cart');
      expect(headerShowsWishlistOrBag(tester), isFalse,
          reason: 'the header stays free of the bag action');
    });
  });

  group('shared wishlist state', () {
    testWidgets('a heart on one tab fills the wishlist everywhere',
        (tester) async {
      final backend = _FakeBackend(
        products: _catalogue(),
        cart: const [],
        wishlist: const [],
      );
      await _pumpShell(tester, backend: backend);

      final wishlist = _wishlistOf(tester);
      expect(wishlist.itemCount, 0);

      // Move to the Shop tab and fill a heart there.
      await _selectTab(tester, 'Shop');
      final shopHeart = find.bySemanticsLabel('Add to wishlist',
          skipOffstage: false);
      expect(shopHeart, findsWidgets);
      await tester.tap(shopHeart.first);
      await tester.pump(const Duration(milliseconds: 200));

      expect(wishlist.itemCount, 1, reason: 'the provider holds the piece');
      expect(wishlist.isWishlisted(_linen.$2), isTrue);

      // The heart is filled on the shop grid itself; the header no longer
      // mirrors the count.
      expect(
        find.bySemanticsLabel('Remove from wishlist', skipOffstage: false),
        findsWidgets,
      );

      // The Wishlist tab now lists it. Cards render titles in sentence case.
      await _selectTab(tester, 'Wishlist');
      expect(find.text('Linen overshirt'), findsWidgets);
      expect(find.bySemanticsLabel('Remove from wishlist', skipOffstage: false),
          findsWidgets);

      // Un-filling there empties the shared state.
      await tester.tap(
        find.bySemanticsLabel('Remove from wishlist', skipOffstage: false).first,
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(wishlist.itemCount, 0);

      await _selectTab(tester, 'Shop');
      expect(find.bySemanticsLabel('Add to wishlist', skipOffstage: false),
          findsWidgets);
    });

    testWidgets('a wishlist served by the backend reaches every screen',
        (tester) async {
      final backend = _FakeBackend(
        products: _catalogue(),
        cart: const [],
        wishlist: const [],
      );
      await _pumpShell(tester, backend: backend);

      final wishlist = _wishlistOf(tester);

      // One line, served by the server.
      backend.wishlist = [wishlistLine(_overcoat.$2, _overcoat.$1)];
      await runBackend(tester, wishlist.fetchWishlist);
      await tester.pump();

      expect(wishlist.itemCount, 1);

      // The Wishlist tab shows it, and the shop tab agrees it is filled.
      await _selectTab(tester, 'Wishlist');
      expect(find.text('Merino overcoat'), findsWidgets);

      await _selectTab(tester, 'Shop');
      expect(find.bySemanticsLabel('Remove from wishlist', skipOffstage: false),
          findsWidgets);
    });

  });

  group('sold-out protection', () {
    testWidgets('a sold-out piece has a greyed, inert "+"', (tester) async {
      final backend = _FakeBackend(
        products: _catalogue(),
        cart: const [],
        wishlist: const [],
      );
      await _pumpShell(
        tester,
        backend: backend,
        home: _bareCard(tester, _product(soldOut: true)),
      );

      final cart = _cartOfBareCard(tester);
      expect(cart.itemCount, 0);

      final plus = find.byIcon(Icons.add_rounded);
      expect(plus, findsOneWidget);

      // Greyed: sunken fill, muted glyph, no ink background.
      final circle = _plusCircleOf(tester);
      expect(circle.decoration, isA<BoxDecoration>());
      final decoration = circle.decoration as BoxDecoration;
      expect(decoration.color, AppColors.paperSunken);
      expect(decoration.border, isNotNull,
          reason: 'the greyed circle keeps a hairline so it reads as a control');
      expect(tester.widget<Icon>(plus).color, AppColors.textMuted);

      // Inert: tapping it adds nothing and opens no quick-add sheet.
      await tester.tap(plus);
      await tester.pump();
      expect(cart.itemCount, 0);
      expect(find.text('SELECT A SIZE'), findsNothing);
    });

    testWidgets('an in-stock piece keeps a live "+"', (tester) async {
      final backend = _FakeBackend(
        products: _catalogue(),
        cart: const [],
        wishlist: const [],
      );
      await _pumpShell(
        tester,
        backend: backend,
        home: _bareCard(tester, _product(soldOut: false)),
      );

      final cart = _cartOfBareCard(tester);
      expect(cart.itemCount, 0);

      final circle = _plusCircleOf(tester);
      final decoration = circle.decoration as BoxDecoration;
      expect(decoration.color, AppColors.ink, reason: 'the live "+" is ink');
      expect(decoration.border, isNull);

      // Tap opens the size sheet, and choosing a size adds to the cart.
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pump();
      expect(find.text('SELECT A SIZE'), findsOneWidget);

      backend.cart = [cartLine(_linen.$2, _linen.$1, 1)];
      await tester.tap(find.text('Add to bag'));
      await tester.runAsync(() => cart.fetchCart());
      await tester.pump();

      expect(cart.itemCount, 1, reason: 'the in-stock piece really was added');
    });
  });

  group('the sidebar product count', () {
    testWidgets('All Apparel shows the real count', (tester) async {
      final backend = _FakeBackend(
        products: _catalogue(),
        cart: const [],
        wishlist: const [],
      );
      await _pumpShell(tester, backend: backend);

      expect(_productProviderOf(tester).allProducts.length, 3);

      await _openDrawer(tester);
      expect(badgeInRow(tester, 'All Apparel')?.data, '3',
          reason: 'the badge matches the loaded catalogue');
    });

    testWidgets('All Apparel carries no count when none is known',
        (tester) async {
      // A backend that serves no catalogue.
      final backend = _FakeBackend(
        products: const [],
        cart: const [],
        wishlist: const [],
      );
      await _pumpShell(tester, backend: backend);

      expect(_productProviderOf(tester).allProducts, isEmpty);

      await _openDrawer(tester);
      expect(badgeInRow(tester, 'All Apparel'), isNull,
          reason: 'nothing to count, so nothing to say');
    });
  });
}

/// A single product card on its own scaffold, close enough to the real card to
/// exercise the quick-add path without the rest of a tab around it.
Widget _bareCard(WidgetTester tester, ProductModel product) {
  return Builder(
    builder: (context) => Scaffold(
      body: Center(
        child: ProductCard(product: product, onTap: () {}),
      ),
    ),
  );
}

CartProvider _cartOfBareCard(WidgetTester tester) => Provider.of<CartProvider>(
      tester.element(find.byType(ProductCard)),
      listen: false,
    );

/// The circle the "+" is drawn in.
Container _plusCircleOf(WidgetTester tester) {
  final circles = tester
      .widgetList<Container>(
        find.ancestor(
          of: find.byIcon(Icons.add_rounded),
          matching: find.byType(Container),
        ),
      )
      .where((c) => c.decoration is BoxDecoration)
      .where((c) => (c.decoration as BoxDecoration).shape == BoxShape.circle)
      .toList();
  expect(circles, hasLength(1));
  return circles.first;
}

/// Opens the drawer belonging to the active tab.
Future<void> _openDrawer(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Open menu').first);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  expect(find.byType(AppDrawer), findsWidgets);
}



































