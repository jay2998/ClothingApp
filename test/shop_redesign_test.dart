import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:e_commerce_app/core/data/clothing_data.dart';
import 'package:e_commerce_app/models/product_model.dart';
import 'package:e_commerce_app/providers/cart_provider.dart';
import 'package:e_commerce_app/providers/wishlist_provider.dart';
import 'package:e_commerce_app/widgets/common/hang_tag.dart';
import 'package:e_commerce_app/widgets/common/segmented_control.dart';
import 'package:e_commerce_app/widgets/product/product_card.dart';

ProductModel _product({
  String title = 'Linen Overshirt',
  double price = 249.99,
  double? originalPrice,
  int stock = 10,
  List<String> colors = const ['Black', 'Navy', 'Camel'],
}) =>
    ProductModel(
      id: 1,
      title: title,
      slug: 'linen-overshirt',
      price: price,
      originalPrice: originalPrice,
      rating: 4.8,
      reviewCount: 12,
      categoryName: 'Tops',
      image: 'https://example.com/a.jpg',
      sizes: const ['S', 'M', 'L'],
      colors: colors,
      stockQuantity: stock,
    );

Widget _wrapCard(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => WishlistProvider()),
      ChangeNotifierProvider(create: (_) => CartProvider()),
    ],
    child: MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(width: 180, child: child),
        ),
      ),
    ),
  );
}

void main() {
  group('ClothingData.categories', () {
    test('are the five clothing categories', () {
      expect(
        ClothingData.categories.map((c) => c.name).toList(),
        ['Dresses', 'Tops', 'Co-ords', 'Outerwear', 'Accessories'],
      );
    });

    test('carry none of the old fragrance taxonomy', () {
      final names =
          ClothingData.categories.map((c) => c.name.toLowerCase()).toList();
      for (final fragrance in const [
        'amber & vanilla',
        'floral',
        'fresh & citrus',
        'woody & oud',
      ]) {
        expect(names, isNot(contains(fragrance)));
      }
    });
  });

  group('ProductCard', () {
    testWidgets('renders the title in sentence case', (tester) async {
      await tester.pumpWidget(
        _wrapCard(ProductCard(product: _product(title: 'LINEN OVERSHIRT'))),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Linen overshirt'), findsOneWidget);
    });

    testWidgets('shows the price as plain text, not a hang tag',
        (tester) async {
      await tester.pumpWidget(_wrapCard(ProductCard(product: _product())));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(HangTag), findsNothing);
      expect(find.text('Rs. 250'), findsOneWidget);
    });

    testWidgets('dims a sold-out piece with a centred badge', (tester) async {
      await tester.pumpWidget(
        _wrapCard(ProductCard(product: _product(stock: 0))),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Sold out'), findsOneWidget);
    });

    testWidgets('a stocked piece carries no sold-out badge', (tester) async {
      await tester.pumpWidget(_wrapCard(ProductCard(product: _product())));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Sold out'), findsNothing);
    });
  });

  group('SegmentedControl', () {
    testWidgets('renders every segment and reports the tapped one',
        (tester) async {
      String? picked;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SegmentedControl(
              segments: const ['All', 'Men', 'Women', 'Kids'],
              value: 'All',
              onChanged: (value) => picked = value,
            ),
          ),
        ),
      );

      expect(find.text('Women'), findsOneWidget);
      await tester.tap(find.text('Women'));
      await tester.pump();
      expect(picked, 'Women');
    });
  });
}
