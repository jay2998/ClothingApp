import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:e_commerce_app/models/cart_model.dart';
import 'package:e_commerce_app/models/category_model.dart';
import 'package:e_commerce_app/models/order_model.dart';
import 'package:e_commerce_app/models/product_model.dart';
import 'package:e_commerce_app/models/user_model.dart';
import 'package:e_commerce_app/providers/auth_provider.dart';
import 'package:e_commerce_app/providers/cart_provider.dart';
import 'package:e_commerce_app/providers/order_provider.dart';
import 'package:e_commerce_app/providers/product_provider.dart';
import 'package:e_commerce_app/providers/settings_provider.dart';
import 'package:e_commerce_app/providers/wishlist_provider.dart';
import 'package:e_commerce_app/screens/profile/edit_profile_screen.dart';
import 'package:e_commerce_app/screens/profile/profile_screen.dart';

// ---------------------------------------------------------------------------
// Fakes
// ---------------------------------------------------------------------------

class _FakeAuth extends AuthProvider {
  _FakeAuth(this._user);
  UserModel? _user;

  @override
  UserModel? get user => _user;
  @override
  bool get isAuthenticated => _user != null;

  @override
  Future<void> logout() async {
    _user = null;
    notifyListeners();
  }

  @override
  Future<void> updateProfile({
    required String firstName,
    required String lastName,
    String? phone,
  }) async {
    final current = _user;
    if (current == null) return;
    _user = UserModel(
      id: current.id,
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      email: current.email,
      phone: phone,
    );
    notifyListeners();
  }
}

class _FakeProducts extends ProductProvider {
  _FakeProducts(this._items);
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

class _FakeWishlist extends WishlistProvider {
  _FakeWishlist(this.count);
  final int count;

  @override
  List<ProductModel> get wishlistItems => const [];
  @override
  int get itemCount => count;
  @override
  bool get isLoading => false;
}

class _FakeCart extends CartProvider {
  _FakeCart(this.count);
  final int count;

  @override
  List<CartItemModel> get items => const [];
  @override
  int get itemCount => count;
}

class _FakeOrders extends OrderProvider {
  _FakeOrders(this.count);
  final int count;

  @override
  List<OrderModel> get orders => List.generate(
        count,
        (i) => OrderModel(
          id: i,
          date: DateTime(2026, 1, 1),
          status: 'delivered',
          total: 100,
          subtotal: 100,
          paymentMethod: 'cod',
        ),
      );
  @override
  bool get isLoading => false;
  @override
  String? get errorMessage => null;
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

final _user = UserModel(
  id: 1,
  firstName: 'Ada',
  lastName: 'Lovelace',
  email: 'ada@example.com',
  phone: '03001234567',
);

Widget _app({
  required AuthProvider auth,
  required SettingsProvider settings,
}) {
  final products = List.generate(4, _product);
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<ProductProvider>.value(
        value: _FakeProducts(products),
      ),
      ChangeNotifierProvider<WishlistProvider>.value(value: _FakeWishlist(2)),
      ChangeNotifierProvider<CartProvider>.value(value: _FakeCart(3)),
      ChangeNotifierProvider<OrderProvider>.value(value: _FakeOrders(4)),
      ChangeNotifierProvider<AuthProvider>.value(value: auth),
      ChangeNotifierProvider<SettingsProvider>.value(value: settings),
    ],
    child: MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: ProfileScreen(onNavigateTab: (_) {}),
    ),
  );
}

void _tallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 3200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  group('Profile — signed in', () {
    testWidgets('keeps the signed-in card and names the shopper',
        (tester) async {
      _tallViewport(tester);
      await tester.pumpWidget(
        _app(auth: _FakeAuth(_user), settings: SettingsProvider()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ada Lovelace'), findsOneWidget);
      expect(find.text('ada@example.com'), findsOneWidget);
      expect(find.text('SIGNED IN AS'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the avatar is tappable and opens the edit screen',
        (tester) async {
      _tallViewport(tester);
      await tester.pumpWidget(
        _app(auth: _FakeAuth(_user), settings: SettingsProvider()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.edit_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(EditProfileScreen), findsOneWidget);
    });
  });

  group('Profile — quick tiles', () {
    testWidgets('show 24px icons and a live count under each', (tester) async {
      _tallViewport(tester);
      await tester.pumpWidget(
        _app(auth: _FakeAuth(_user), settings: SettingsProvider()),
      );
      await tester.pumpAndSettle();

      final wishIcon = tester.widget<Icon>(
        find.descendant(
          of: find.widgetWithText(InkWell, 'Wishlist'),
          matching: find.byIcon(Icons.favorite_border_rounded),
        ),
      );
      expect(wishIcon.size, 24);

      expect(find.text('4 items'), findsOneWidget); // Orders
      expect(find.text('2 items'), findsOneWidget); // Wishlist
      expect(find.text('3 items'), findsOneWidget); // Bag
    });
  });

  group('Profile — sections', () {
    testWidgets('lists Account, Preferences, Support and Our story',
        (tester) async {
      _tallViewport(tester);
      await tester.pumpWidget(
        _app(auth: _FakeAuth(_user), settings: SettingsProvider()),
      );
      await tester.pumpAndSettle();

      for (final header in ['ACCOUNT', 'PREFERENCES', 'SUPPORT', 'THE BRAND']) {
        expect(find.text(header), findsOneWidget);
      }
      for (final row in [
        'Order history',
        'Addresses',
        'Payment methods',
        'Notifications',
        'Dark mode',
        'Language',
        'Size profile',
        'Customer care',
        'Returns & exchanges',
        'FAQs',
        'Our story',
      ]) {
        expect(find.text(row), findsOneWidget);
      }
    });

    testWidgets('the dark mode switch drives the settings provider',
        (tester) async {
      _tallViewport(tester);
      final settings = SettingsProvider();
      await tester.pumpWidget(
        _app(auth: _FakeAuth(_user), settings: settings),
      );
      await tester.pumpAndSettle();

      expect(settings.isDark, isFalse);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(settings.isDark, isTrue);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    });
  });

  group('Profile — sign out', () {
    testWidgets('is a quiet text button that confirms before signing out',
        (tester) async {
      _tallViewport(tester);
      final auth = _FakeAuth(_user);
      await tester.pumpWidget(_app(auth: auth, settings: SettingsProvider()));
      await tester.pumpAndSettle();

      final signOut = find.widgetWithText(TextButton, 'Sign out');
      expect(signOut, findsOneWidget);

      // Cancelling leaves the shopper signed in.
      await tester.tap(signOut);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(auth.isAuthenticated, isTrue);
      expect(find.text('Ada Lovelace'), findsOneWidget);

      // Confirming signs out and returns the prompt.
      await tester.tap(find.widgetWithText(TextButton, 'Sign out'));
      await tester.pumpAndSettle();
      final confirm = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(TextButton, 'Sign out'),
      );
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(auth.isAuthenticated, isFalse);
      expect(find.text('Sign in or register'), findsOneWidget);
    });

    testWidgets('shows the version beneath the sign-out button',
        (tester) async {
      _tallViewport(tester);
      await tester.pumpWidget(
        _app(auth: _FakeAuth(_user), settings: SettingsProvider()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Version 1.0.0'), findsOneWidget);
    });
  });
}
