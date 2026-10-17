// Bottom navigation bar guarantees for the redesign:
//   * the container is a translucent cream stack — ClipRRect over
//     BackdropFilter over a bordered Container — with two shadows
//   * the container reserves 6px of internal padding
//   * the active pill is the dark #14201A slab, fully rounded, sized to the
//     active item rather than a fixed width
//   * the active label is Cormorant Garamond 16/w600/0.4 in cream
//   * the icons are Phosphor at 24px, #6F675E when idle
//   * the bag badge is a terracotta circle that comes from the shared cart
//
// Run with: flutter test test/nav_bar_design_test.dart


import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';

import 'package:e_commerce_app/models/category_model.dart';
import 'package:e_commerce_app/models/product_model.dart';
import 'package:e_commerce_app/providers/auth_provider.dart';
import 'package:e_commerce_app/providers/cart_provider.dart';
import 'package:e_commerce_app/providers/order_provider.dart';
import 'package:e_commerce_app/providers/product_provider.dart';
import 'package:e_commerce_app/providers/settings_provider.dart';
import 'package:e_commerce_app/providers/wishlist_provider.dart';
import 'package:e_commerce_app/screens/main_navigation_screen.dart';


/// Pumps the nav screen alone, with the providers the tab screens reach for.
Future<void> _pumpNav(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final products = List.generate(10, _p);
  final categories = [
    CategoryModel(id: 1, name: 'Amber & Vanilla'),
    CategoryModel(id: 2, name: 'Floral'),
  ];

  await tester.pumpWidget(MultiProvider(
    providers: [
      ChangeNotifierProvider<ProductProvider>.value(
        value: FakeProductProvider(products, categories),
      ),
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => CartProvider()),
      ChangeNotifierProvider(create: (_) => WishlistProvider()),
      ChangeNotifierProvider(create: (_) => OrderProvider()),
      ChangeNotifierProvider(create: (_) => SettingsProvider()),
    ],
    child: const MaterialApp(
      home: MainNavigationScreen(),
    ),
  ));
  // Let the tab screens and the post-frame measurement settle.
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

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

/// Rect of the dark active pill, wherever it currently sits.
Rect pillRectOf(WidgetTester tester) => tester.getRect(
      find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).color == const Color(0xFF14201A),
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const size = Size(412, 915);

  testWidgets('the container is a translucent cream stack with two shadows',
      (tester) async {
    await _pumpNav(tester, size);

    // Order matters to the look: blur sits closest to the content, the cream
    // fill and hairline paint over it.
    expect(find.byType(ClipRRect), findsWidgets);
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(find.byType(LayoutBuilder), findsOneWidget);

    final filter = tester.widget<BackdropFilter>(
      find.byType(BackdropFilter),
    );
    // `ImageFilter.blur(24.0, 24.0, unspecified)` — sigmaX and sigmaY are the
    // first two arguments.
    expect(filter.filter.toString(), contains('ImageFilter.blur(24.0, 24.0'));

    // The cream fill, its hairline and both shadows live on the Container.
    final creamDecorations = tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => c.decoration)
        .whereType<BoxDecoration>()
        .where((d) => d.color == const Color(0xCCF7F1E6))
        .toList();
    expect(creamDecorations, hasLength(1));

    final decoration = creamDecorations.first;
    // 1px white hairline at 40%.
    expect(decoration.border, isA<Border>());
    final border = decoration.border as Border;
    expect(border.top.width, 1);
    expect(border.top.color, Colors.white.withValues(alpha: 0.4));
    // 32px corners, and the two shadows: (0, 8, 24, black 12%) and
    // (0, 2, 6, black 6%).
    expect((decoration.borderRadius as BorderRadius).topLeft.x, 32);
    expect(decoration.boxShadow, hasLength(2));
    final shadow = decoration.boxShadow![0];
    expect(shadow.color, Colors.black.withValues(alpha: 0.12));
    expect(shadow.blurRadius, 24);
    expect(shadow.offset, const Offset(0, 8));
    final shadow2 = decoration.boxShadow![1];
    expect(shadow2.color, Colors.black.withValues(alpha: 0.06));
    expect(shadow2.blurRadius, 6);
    expect(shadow2.offset, const Offset(0, 2));
  });

  testWidgets('the container reserves 6px of internal padding', (tester) async {
    await _pumpNav(tester, size);

    // Other widgets inside the bar padding too, so look for the bar's own
    // inset rather than the only Padding in the tree.
    final paddings = tester
        .widgetList<Padding>(
          find.descendant(
            of: find.byType(BackdropFilter),
            matching: find.byType(Padding),
          ),
        )
        .where((p) => p.padding == const EdgeInsets.all(6))
        .toList();
    expect(paddings, hasLength(1),
        reason: 'the bar insets its contents by exactly 6px on all sides');

    // The active pill sits inside that padding, so its left edge is at least
    // the container's left edge plus the inset.
    final pill = pillRectOf(tester);
    final container = tester.getRect(find.byType(BackdropFilter));
    expect(pill.left, greaterThanOrEqualTo(container.left + 6 - 0.5));
  });

  testWidgets('the pill is the dark slab, fully rounded, on the active item',
      (tester) async {
    await _pumpNav(tester, size);

    final activeIcon = find.byIcon(PhosphorIconsFill.house);
    expect(activeIcon, findsOneWidget);

    final activeRect = tester.getRect(activeIcon);
    final pillRect = pillRectOf(tester);

    // It sits over the active icon, and it is taller than it is wide enough to
    // be a slab rather than a dot.
    expect(pillRect.left, lessThanOrEqualTo(activeRect.left + 0.5));
    expect(pillRect.right, greaterThanOrEqualTo(activeRect.right - 0.5));
    expect(pillRect.width, greaterThanOrEqualTo(activeRect.width));

    final decoration = tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => c.decoration)
        .whereType<BoxDecoration>()
        .firstWhere((d) => d.color == const Color(0xFF14201A));
    // Fully rounded: half the pill's own height.
    final radius =
        (decoration.borderRadius as BorderRadius).topLeft.x;
    expect(radius, greaterThanOrEqualTo(pillRect.height / 2 - 0.5));
  });

  testWidgets('the pill slides between tabs on tap', (tester) async {
    await _pumpNav(tester, size);

    final pillBefore = pillRectOf(tester);
    final shopIcon = find.byIcon(PhosphorIconsRegular.storefront);

    await tester.tap(shopIcon);
    // Frame by frame: the first lays out the newly active item, the
    // post-frame callback then moves the pill and the 320ms slide starts.
    Rect pillMid = pillBefore;
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 60));
      pillMid = pillRectOf(tester);
    }
    expect((pillMid.center.dx - pillBefore.center.dx).abs(), greaterThan(5.0),
        reason: 'the pill is mid-slide, off the Home item');

    // It settles over the Shop icon once the animation finishes.
    await tester.pump(const Duration(milliseconds: 600));
    final shopActive = find.byIcon(PhosphorIconsFill.storefront);
    expect(shopActive, findsOneWidget);

    final pillAfter = pillRectOf(tester);
    final shopRect = tester.getRect(shopActive);
    expect(pillAfter.left, lessThanOrEqualTo(shopRect.left + 0.5));
    expect(pillAfter.right, greaterThanOrEqualTo(shopRect.right - 0.5));
    expect(find.byIcon(PhosphorIconsRegular.storefront), findsNothing);
  });

  testWidgets('the active label is Cormorant Garamond 16/w600/0.4 in cream',
      (tester) async {
    await _pumpNav(tester, size);

    final text = tester.widget<Text>(find.text('Home'));
    final style = text.style!;
    expect(
      style.fontFamily,
      GoogleFonts.cormorantGaramond(fontWeight: FontWeight.w600).fontFamily,
    );
    expect(style.fontSize, 16);
    expect(style.fontWeight, FontWeight.w600);
    expect(style.letterSpacing, 0.4);
    expect(style.color, const Color(0xFFF7F1E6));
  });

  testWidgets('icons are Phosphor at 24px, #6F675E when idle', (tester) async {
    await _pumpNav(tester, size);

    // Home is active, so Shop's icon carries the idle colour.
    final idle =
        tester.widget<Icon>(find.byIcon(PhosphorIconsRegular.storefront));
    expect(idle.size, 24);
    expect(idle.color, const Color(0xFF6F675E));

    final active = tester.widget<Icon>(find.byIcon(PhosphorIconsFill.house));
    expect(active.size, 24);

    // Inactive tabs use the regular weight, the active one the fill.
    expect(find.byIcon(PhosphorIconsRegular.house), findsNothing);
    expect(find.byIcon(PhosphorIconsFill.storefront), findsNothing);
  });

  testWidgets('the bag badge is a terracotta circle, and hidden when empty',
      (tester) async {
    await _pumpNav(tester, size);

    // The shared cart starts empty, so the bag carries no badge at all.
    final badgeFinder = find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).color == const Color(0xFFC4623F) &&
          (w.decoration as BoxDecoration).shape == BoxShape.circle,
    );
    expect(badgeFinder, findsNothing);

    // Fill the shared cart, and the badge appears.
    final cart = Provider.of<CartProvider>(
      tester.element(find.byType(MainNavigationScreen)),
      listen: false,
    );
    await tester.runAsync(() => cart.addToCart(
          99,
          quantity: 1,
          title: 'Linen Overshirt',
          price: 145,
          size: 'M',
        ));
    await tester.pump();

    expect(badgeFinder, findsOneWidget);
    final badge = tester.widget<Container>(badgeFinder);
    final decoration = badge.decoration as BoxDecoration;
    expect(decoration.color, const Color(0xFFC4623F));
    expect(decoration.shape, BoxShape.circle);

    final count = tester.widget<Text>(
      find.descendant(
        of: badgeFinder,
        matching: find.byType(Text),
      ),
    );
    expect(count.style!.fontSize, 10);
    expect(count.style!.fontWeight, FontWeight.w700);
    expect(count.style!.color, Colors.white);
  });

  testWidgets('the bag tab wears the handbag icon, outline then fill',
      (tester) async {
    await _pumpNav(tester, size);

    // Idle bag tab: the outline handbag, matching the header's bag.
    expect(find.byIcon(PhosphorIconsRegular.handbag), findsOneWidget);
    expect(find.byIcon(PhosphorIconsRegular.shoppingBag), findsNothing);

    await tester.tap(find.byIcon(PhosphorIconsRegular.handbag));
    for (var i = 0; i < 24; i++) {
      await tester.pump(const Duration(milliseconds: 40));
    }

    expect(find.byIcon(PhosphorIconsFill.handbag), findsOneWidget);
    expect(find.byIcon(PhosphorIconsRegular.handbag), findsNothing);
  });

  testWidgets('the bag badge sits fully outside the handbag glyph',
      (tester) async {
    await _pumpNav(tester, size);

    final cart = Provider.of<CartProvider>(
      tester.element(find.byType(MainNavigationScreen)),
      listen: false,
    );
    await tester.runAsync(() => cart.addToCart(
          99,
          quantity: 2,
          title: 'Linen Overshirt',
          price: 145,
          size: 'M',
        ));
    for (var i = 0; i < 24; i++) {
      await tester.pump(const Duration(milliseconds: 40));
    }

    final icon = tester.getRect(find.byIcon(PhosphorIconsRegular.handbag));
    final badge = tester.getRect(
      find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).color == const Color(0xFFC4623F) &&
            (w.decoration as BoxDecoration).shape == BoxShape.circle,
      ),
    );

    // It rides the top-right corner, clear of the glyph on both axes.
    expect(badge.overlaps(icon), isFalse);
    expect(badge.bottom, lessThanOrEqualTo(icon.top + 0.5));
    expect(badge.left, greaterThanOrEqualTo(icon.right - 0.5));
  });

  testWidgets('the Profile pill clears the container edge on a 360px screen',
      (tester) async {
    await _pumpNav(tester, const Size(360, 800));

    await tester.tap(
      find.descendant(
        of: find.byType(BackdropFilter),
        matching: find.byIcon(PhosphorIconsRegular.userCircle),
      ),
    );
    for (var i = 0; i < 24; i++) {
      await tester.pump(const Duration(milliseconds: 40));
    }

    // No RenderFlex overflow from the longer label, and the pill keeps the
    // bar's 6px inset rather than spilling over the edge.
    expect(tester.takeException(), isNull);
    final pill = pillRectOf(tester);
    final container = tester.getRect(find.byType(BackdropFilter));
    expect(pill.left, greaterThanOrEqualTo(container.left + 6 - 0.5));
    expect(pill.right, lessThanOrEqualTo(container.right - 6 + 0.5));
  });
}




