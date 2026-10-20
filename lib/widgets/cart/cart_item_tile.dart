import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/cart_model.dart';
import '../common/shimmer_loading.dart';

/// A line in the bag: thumbnail, title, size/colour, stepper and line total.
///
/// Swipe left to remove; the caller surfaces the Undo action.
/// The tile colours a bag line's photograph sits on, in rotation.
final _tileColors = <Color>[
  AppColors.tileRose,
  AppColors.tileSage,
  AppColors.tileSand,
];

/// A stable tile colour for a given line, so rebuilds never reshuffle it.
///
/// Takes the id as [Object?] because the cart API returns numeric ids, which
/// would fail a String parameter at runtime.
Color _tileColor(Object? id) =>
    _tileColors[id.toString().hashCode.abs() % _tileColors.length];

class CartItemTile extends StatelessWidget {
  final CartItemModel item;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;
  final VoidCallback onSaveForLater;

  const CartItemTile({
    super.key,
    required this.item,
    required this.onQuantityChanged,
    required this.onRemove,
    required this.onSaveForLater,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey<String>('cart-item-${item.id}'),
      onDismissed: (direction) {
        if (direction == DismissDirection.startToEnd) {
          onSaveForLater();
        } else {
          onRemove();
        }
      },
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Icon(Icons.bookmark_add_outlined, color: AppColors.textPrimary, size: 20),
            const SizedBox(width: AppSpacing.xs),
            Text(
              'Save for later',
              style: AppTypography.buttonSmall.copyWith(color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.errorBg,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'Remove',
              style: AppTypography.buttonSmall.copyWith(color: AppColors.error),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(Icons.delete_outline, color: AppColors.error, size: 20),
          ],
        ),
      ),
      child: _buildTile(context),
    );
  }

  Widget _buildTile(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            // Tinted tile behind the photograph, rotating per line.
            child: ColoredBox(
              color: _tileColor(item.id),
              child: SizedBox(
                height: 112,
                width: 84,
                child: CachedNetworkImage(
                  imageUrl: item.resolvedImage,
                  fit: BoxFit.cover,
                  // 84px in the bag line — a thumbnail, not a hero.
                  memCacheWidth: 252,
                  placeholder: (context, url) => const ShimmerBox(
                    width: double.infinity,
                    height: double.infinity,
                  ),
                  errorWidget: (context, error, stackTrace) => Icon(
                    Icons.checkroom_outlined,
                    color: AppColors.textMuted,
                    size: 26,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: AppTypography.titleSmall.copyWith(fontSize: 14),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: 'Remove ${item.title}',
                      child: InkWell(
                        onTap: onRemove,
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.xs),
                          child: Icon(
                            Icons.close_rounded,
                            size: 16,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),

                // Size and colour
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if ((item.selectedSize ?? '').isNotEmpty)
                      _MetaTag(label: 'Size ${item.selectedSize}'),
                    if ((item.selectedColor ?? '').isNotEmpty)
                      _MetaTag(label: item.selectedColor!),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),

                // Stepper + line total
                Row(
                  children: [
                    Flexible(
                      child: _QuantityStepper(
                        quantity: item.quantity,
                        onChanged: (q) => onQuantityChanged(q),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Flexible(
                      child: Text(
                        CurrencyFormatter.format(item.itemTotal),
                        style: AppTypography.price.copyWith(fontSize: 15),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        softWrap: false,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaTag extends StatelessWidget {
  final String label;

  const _MetaTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Text(label, style: AppTypography.caption.copyWith(fontSize: 11)),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int quantity;
  final ValueChanged<int> onChanged;

  const _QuantityStepper({required this.quantity, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperButton(
            icon: Icons.remove,
            semanticLabel: 'Decrease quantity',
            onTap: () => onChanged(quantity - 1),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 22, maxWidth: 30),
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              maxLines: 1,
              style: AppTypography.buttonSmall.copyWith(fontSize: 13),
            ),
          ),
          _StepperButton(
            icon: Icons.add,
            semanticLabel: 'Increase quantity',
            onTap: () => onChanged(quantity + 1),
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String semanticLabel;

  const _StepperButton({
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          // 48x48 tap target, 26px visual.
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(icon, size: 14, color: AppColors.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
