import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/core/constants/app_typography.dart';
import 'package:e_commerce_app/models/cart_model.dart';
import 'package:e_commerce_app/models/product_model.dart';
import 'package:e_commerce_app/providers/cart_provider.dart';
import 'package:e_commerce_app/providers/wishlist_provider.dart';
import 'package:e_commerce_app/widgets/cart/cart_item_tile.dart';
import 'package:e_commerce_app/widgets/cart/free_shipping_progress.dart';
import 'package:e_commerce_app/widgets/common/app_button.dart';
import 'package:e_commerce_app/widgets/common/app_logo.dart';
import 'package:e_commerce_app/widgets/common/app_chip.dart';
import 'package:e_commerce_app/widgets/common/section_header.dart';
import 'package:e_commerce_app/widgets/common/almino_app_bar.dart';
import 'package:e_commerce_app/widgets/product/product_card.dart';
import 'package:e_commerce_app/widgets/product/product_card_skeleton.dart';

/// Temporary layout smoke test: pumps fixed-dimension components at the two
/// target viewports and several system text scales, failing on any overflow.
const _viewports = <Size>[Size(360, 640), Size(412, 915)];
const _textScales = <double>[1.0, 1.3, 2.0];

ProductModel _product() => ProductModel(
      id: 1,
      title: 'Merino Wool Overcoat With A Rather Long Product Title',
      slug: 'merino-wool-overcoat',
      price: 249.99,
      originalPrice: 399.99,
      rating: 4.8,
      reviewCount: 124,
      categoryName: 'Outerwear',
      image: 'https://example.com/a.jpg',
      sizes: ['S', 'M', 'L', 'XL'],
      colors: ['Black', 'Navy', 'Camel'],
      stockQuantity: 10,
    );

CartItemModel _cartItem() => CartItemModel(
      id: 'c1',
      productId: 1,
      title: 'Merino Wool Overcoat With A Rather Long Product Title',
      price: 249.99,
      quantity: 3,
      image: 'https://example.com/a.jpg',
      selectedSize: 'M',
      selectedColor: 'Black',
    );

Widget _wrap(
  Widget child,
  Size size,
  double scale, {
  bool withProviders = true,
  PreferredSizeWidget? appBar,
}) {
  Widget content = MaterialApp(
    theme: ThemeData(useMaterial3: true),
    home: Scaffold(
      appBar: appBar,
      body: SingleChildScrollView(child: child),
    ),
  );
  if (withProviders) {
    content = MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: content,
    );
  }
  return MediaQuery(
    data: MediaQueryData(
      size: size,
      devicePixelRatio: 1,
      textScaler: TextScaler.linear(scale),
    ),
    child: content,
  );
}

void main() {
  for (final size in _viewports) {
    for (final scale in _textScales) {
      final label = '${size.width.toInt()}x${size.height.toInt()} @${scale}x';

      testWidgets('ProductCard in a 2-col cell ($label)', (tester) async {
        final cellWidth = (size.width - 32 - 14) / 2;
        await tester.pumpWidget(_wrap(
          SizedBox(
            width: cellWidth,
            child: const ProductCardSkeleton(),
          ),
          size,
          scale,
        ));
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull);
      });

      testWidgets('ProductCard ($label)', (tester) async {
        await tester.pumpWidget(_wrap(
          ProductCard(product: _product()),
          size,
          scale,
        ));
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull);
      });

      testWidgets('ProductCard inside a metrics-sized cell ($label)',
          (tester) async {
        // The height the app itself uses for card cells (wishlist grid, home
        // carousel) rather than a hand-tuned constant.
        final cellWidth = (size.width - 32 - 14) / 2;
        final cardHeight = ProductCardMetrics.cardHeight(
          cellWidth: cellWidth,
          textScale: scale,
        );
        await tester.pumpWidget(_wrap(
          SizedBox(
            width: cellWidth,
            height: cardHeight,
            child: ProductCard(product: _product()),
          ),
          size,
          scale,
        ));
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull);
      });

      testWidgets('Wishlist grid cell with CTA ($label)', (tester) async {
        final cellWidth = (size.width - 32 - 14) / 2;
        final cardHeight = ProductCardMetrics.cardHeight(
          cellWidth: cellWidth,
          textScale: scale,
          extraHeight: ProductCardMetrics.ctaHeight,
        );
        await tester.pumpWidget(_wrap(
          SizedBox(
            width: cellWidth,
            height: cardHeight,
            child: Column(
              children: [
                const Expanded(child: ProductCardSkeleton()),
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: null,
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      textStyle: AppTypography.buttonSmall.copyWith(fontSize: 12),
                    ),
                    child: const Text('Move to bag'),
                  ),
                ),
              ],
            ),
          ),
          size,
          scale,
          withProviders: false,
        ));
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull);
      });

      testWidgets('CartItemTile ($label)', (tester) async {
        await tester.pumpWidget(_wrap(
          CartItemTile(
            item: _cartItem(),
            onQuantityChanged: (_) {},
            onRemove: () {},
            onSaveForLater: () {},
          ),
          size,
          scale,
          withProviders: false,
        ));
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull);
      });

      testWidgets('FreeShippingProgress ($label)', (tester) async {
        await tester.pumpWidget(_wrap(
          const FreeShippingProgress(currentSubtotal: 1250),
          size,
          scale,
          withProviders: false,
        ));
        await tester.pump(const Duration(milliseconds: 800));
        expect(tester.takeException(), isNull);
      });

      testWidgets('SectionHeader with action ($label)', (tester) async {
        await tester.pumpWidget(_wrap(
          const SectionHeader(
            overline: 'CURATED ESSENTIALS',
            title: 'Best Sellers',
            actionLabel: 'View all',
          ),
          size,
          scale,
          withProviders: false,
        ));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
      });

      testWidgets('AppChip row ($label)', (tester) async {
        await tester.pumpWidget(_wrap(
          SizedBox(
            height: 36 * scale.clamp(1.0, 2.0),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                AppChip(
                  label: 'Outerwear',
                  isSelected: true,
                  selectedColor: AppColors.accentGoldLight,
                  selectedTextColor: AppColors.accentGoldDark,
                  selectedBorderColor: AppColors.accentGold,
                  onTap: () {},
                ),
                const SizedBox(width: 8),
                AppChip(label: 'Knitwear', isSelected: false, onTap: () {}),
              ],
            ),
          ),
          size,
          scale,
          withProviders: false,
        ));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
      });

      testWidgets('Buttons ($label)', (tester) async {
        await tester.pumpWidget(_wrap(
          Column(
            children: [
              const PrimaryButton(text: 'Add to bag', onPressed: null),
              const SizedBox(height: 12),
              PrimaryButton(
                text: 'Add to bag with a very long label indeed',
                onPressed: () {},
              ),
              const SizedBox(height: 12),
              const SecondaryButton(
                text: 'Continue shopping',
                onPressed: null,
              ),
              const SizedBox(height: 12),
              const PrimaryButton(
                text: 'Loading',
                isLoading: true,
                onPressed: null,
              ),
            ],
          ),
          size,
          scale,
          withProviders: false,
        ));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
      });

      testWidgets('AppLogo lockup ($label)', (tester) async {
        await tester.pumpWidget(_wrap(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              // Splash size
              AppLogo(width: 260, alignment: Alignment.center),
              SizedBox(height: 12),
              // App bar size
              AppLogo(width: 104, showTagline: false, alignment: Alignment.center),
              SizedBox(height: 12),
              // Drawer size
              AppLogo(width: 150, showTagline: false),
            ],
          ),
          size,
          scale,
          withProviders: false,
        ));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
      });

      testWidgets('AppLogo in a 56px app bar slot ($label)', (tester) async {
        await tester.pumpWidget(_wrap(
          const SizedBox(
            height: 56,
            child: Center(
              child: AppLogo(width: 104, showTagline: false),
            ),
          ),
          size,
          scale,
          withProviders: false,
        ));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
      });

      // The wordmark inherits the app's text style, which is wider than the
      // font it was designed in, so the lockup must scale to fit its box rather
      // than overflow or wrap.
      testWidgets('cart tile with a numeric id ($label)', (tester) async {
        // The cart API returns numeric ids, and CartItemModel.id is dynamic,
        // so anything treating it as a String used to crash at runtime.
        final item = CartItemModel(
          id: 1234,
          productId: 9,
          title: 'Merino Wool Overcoat',
          price: 249.0,
          quantity: 2,
          selectedSize: 'M',
          selectedColor: 'Black',
        );
        await tester.pumpWidget(_wrap(
          CartItemTile(
            item: item,
            onQuantityChanged: (_) {},
            onRemove: () {},
            onSaveForLater: () {},
          ),
          size,
          scale,
        ));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
        expect(find.text('Merino Wool Overcoat'), findsOneWidget);
      });

      testWidgets('AppLogo fits its box at every width ($label)', (tester) async {
        for (final w in <double>[70, 90, 104, 118, 150, 260]) {
          await tester.pumpWidget(_wrap(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final tagline in <bool>[true, false])
                  SizedBox(
                    width: w,
                    child: AppLogo(showTagline: tagline),
                  ),
              ],
            ),
            size,
            scale,
            withProviders: false,
          ));
          await tester.pump(const Duration(milliseconds: 300));

          // Overflow within the allotted box is a hard failure.
          expect(tester.takeException(), isNull, reason: 'width $w');

          // The rendered lockup must stay within the box it was given.
          final logo = find.byType(AppLogo);
          final box = tester.getSize(logo.first);
          expect(box.width, lessThanOrEqualTo(w), reason: 'width $w');
        }
      });

      testWidgets('AlminaAppBar with search ($label)', (tester) async {
        await tester.pumpWidget(_wrap(
          const SizedBox.shrink(),
          size,
          scale,
          appBar: AlminaAppBar(
            showSearchButton: true,
            onSearch: () {},
          ),
        ));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
      });

      testWidgets('AlminaAppBar with back button ($label)', (tester) async {
        await tester.pumpWidget(_wrap(
          const SizedBox.shrink(),
          size,
          scale,
          appBar: const AlminaAppBar(
            showLogo: false,
            showBackButton: true,
            titleText: 'A Reasonably Long Screen Title',
          ),
        ));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
      });

      testWidgets('Value strip row ($label)', (tester) async {
        await tester.pumpWidget(_wrap(
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _stripItem(Icons.local_shipping_outlined, 'Free shipping'),
                ),
                Expanded(
                  child: _stripItem(Icons.replay_rounded, '30-day returns'),
                ),
                Expanded(
                  child: _stripItem(Icons.verified_outlined, 'Quality assured'),
                ),
              ],
            ),
          ),
          size,
          scale,
          withProviders: false,
        ));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull);
      });
    }
  }
}

Widget _stripItem(IconData icon, String label) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(icon, size: 15, color: AppColors.accentGoldDark),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          label,
          style: AppTypography.caption.copyWith(fontSize: 11),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}
