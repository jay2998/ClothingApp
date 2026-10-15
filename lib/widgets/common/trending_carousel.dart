import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../product/product_card.dart';

/// A "Trending now" rail of best sellers.
///
/// Reads [ProductProvider.bestSellers] — whatever the model already holds — and
/// renders nothing when there is nothing to show, so no product data is ever
/// invented. Tapping a card hands the product back through [onOpen].
class TrendingCarousel extends StatelessWidget {
  final String title;
  final ValueChanged<ProductModel> onOpen;
  final EdgeInsetsGeometry padding;

  const TrendingCarousel({
    super.key,
    required this.onOpen,
    this.title = 'Trending now',
    this.padding = const EdgeInsets.symmetric(vertical: AppSpacing.lg),
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        final products = provider.bestSellers;
        if (products.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text(title, style: AppTypography.titleLarge),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: ProductCardMetrics.cardHeight(
                  cellWidth: 172,
                  textScale: AppTextScale.factorOf(context),
                ),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  itemCount: products.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final product = products[index];
                    final tag = productHeroTag(product);
                    return SizedBox(
                      width: 172,
                      child: ProductCard(
                        product: product,
                        heroTag: tag,
                        onTap: () => onOpen(product),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
