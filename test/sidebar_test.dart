import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/data/clothing_data.dart';
import 'package:e_commerce_app/models/product_model.dart';
import 'package:e_commerce_app/models/user_model.dart';
import 'package:e_commerce_app/providers/auth_provider.dart';
import 'package:e_commerce_app/providers/product_provider.dart';
import 'package:e_commerce_app/widgets/navigation/app_drawer.dart';

/// The catalogue's own product list, so "All Apparel" carries a real count.
class _FakeProducts extends ProductProvider {
  _FakeProducts(this._products);
  final List<ProductModel> _products;

  @override
  List<ProductModel> get allProducts => _products;
  @override
  String? get errorMessage => null;
}

class _FakeAuth extends AuthProvider {
  _FakeAuth(this._user);
  final UserModel? _user;

  @override
  UserModel? get user => _user;
  @override
  bool get isAuthenticated => _user != null;
}

/// A drawer row whose title text matches [title] exactly.
Finder _tileWithTitle(String title) => find.byWidgetPredicate(
      (w) => w is ListTile && w.title is Text && (w.title as Text).data == title,
    );

Future<void> _pumpDrawer(WidgetTester tester, {AuthProvider? auth}) async {
  tester.view.physicalSize = const Size(500, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ProductProvider>.value(
          value: _FakeProducts(ClothingData.mockProducts),
        ),
        ChangeNotifierProvider<AuthProvider>.value(
          value: auth ?? _FakeAuth(null),
        ),
      ],
      child: const MaterialApp(
        home: Scaffold(body: AppDrawer()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('departments are type only — Playfair 20, no leading icon',
      (tester) async {
    await _pumpDrawer(tester);

    for (final name in ['Men', 'Women', 'Kids']) {
      final tile = _tileWithTitle(name);
      expect(tile, findsOneWidget, reason: '$name is a drawer row');
      final row = tester.widget<ListTile>(tile);
      expect(row.leading, isNull,
          reason: '$name carries no leading icon, type only');
      final title = row.title as Text;
      expect(title.style?.fontSize, 20,
          reason: '$name is set at 20px, not the 14px row size');
      expect(
        title.style?.fontFamily,
        GoogleFonts.playfairDisplay(fontWeight: FontWeight.w600).fontFamily,
        reason: '$name uses the serif, like the other editorial headlines',
      );
    }

    // The old icon-led labels are gone.
    expect(find.text("Men's Collection"), findsNothing);
    expect(find.text("Women's Collection"), findsNothing);
    expect(find.text("Kids' Collection"), findsNothing);
  });

  testWidgets('clothing categories replace the fragrance taxonomy',
      (tester) async {
    await _pumpDrawer(tester);

    for (final category in ClothingData.categories) {
      expect(find.text(category.name), findsOneWidget,
          reason: '${category.name} is a drawer category');
    }

    // The backend fragrance taxonomy never reaches the drawer.
    expect(find.text('Amber & Vanilla'), findsNothing);
    expect(find.text('Floral'), findsNothing);
    expect(find.text('Citrus'), findsNothing);
  });

  testWidgets('the drawer drops the bottom-nav duplicates', (tester) async {
    await _pumpDrawer(tester);

    expect(find.text('Home'), findsNothing);
    expect(find.text('Wishlist'), findsNothing);
    expect(find.text('Shopping Bag'), findsNothing);

    // The catalogue hub and the sections still lead the list.
    expect(find.text('All Apparel'), findsOneWidget);
    for (final label in ['SHOP', 'DEPARTMENTS', 'CATEGORIES', 'THE BRAND']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('New arrivals and Sale carry a small terracotta tag',
      (tester) async {
    await _pumpDrawer(tester);

    String tagIn(Finder tile) {
      final tag = find.descendant(
        of: tile,
        matching: find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color == AppColors.terracotta,
        ),
      );
      expect(tag, findsOneWidget, reason: 'the row wears one terracotta tag');
      return tester
          .widget<Text>(find.descendant(of: tag, matching: find.byType(Text)))
          .data!;
    }

    expect(tagIn(_tileWithTitle('New arrivals')), 'New');
    expect(tagIn(_tileWithTitle('Sale')), 'Sale');
  });

  testWidgets('the signed-in footer names the shopper', (tester) async {
    await _pumpDrawer(
      tester,
      auth: _FakeAuth(
        UserModel(
          id: 1,
          firstName: 'Almina',
          lastName: 'Ali',
          email: 'almina@example.com',
        ),
      ),
    );

    expect(find.text('Almina Ali'), findsOneWidget);
    expect(find.text('almina@example.com'), findsOneWidget);
    expect(find.text('Sign In / Register'), findsNothing);
  });

  testWidgets('the signed-out footer invites the shopper to sign in',
      (tester) async {
    await _pumpDrawer(tester);

    expect(find.text('Sign In / Register'), findsOneWidget);
  });

  testWidgets('rows fade and slide in as a group, and reduced motion holds',
      (tester) async {
    tester.view.physicalSize = const Size(500, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // Motion welcome: every row is wrapped in a fade-and-slide entrance.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ProductProvider>.value(
            value: _FakeProducts(ClothingData.mockProducts),
          ),
          ChangeNotifierProvider<AuthProvider>.value(
            value: _FakeAuth(null),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: AppDrawer()),
        ),
      ),
    );
    expect(find.byType(FadeTransition), findsWidgets);
    expect(find.byType(SlideTransition), findsWidgets);
    await tester.pumpAndSettle();

    // Reduced motion: no fade, no slide inside the list; the rows simply appear.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ProductProvider>.value(
            value: _FakeProducts(ClothingData.mockProducts),
          ),
          ChangeNotifierProvider<AuthProvider>.value(
            value: _FakeAuth(null),
          ),
        ],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const Scaffold(body: AppDrawer()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final rows = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(FadeTransition),
    );
    expect(find.descendant(
      of: find.byType(ListView),
      matching: find.byType(SlideTransition),
    ), findsNothing);
    expect(rows, findsNothing);
    expect(find.text('Men'), findsOneWidget);
    expect(find.text('All Apparel'), findsOneWidget);
  });
}