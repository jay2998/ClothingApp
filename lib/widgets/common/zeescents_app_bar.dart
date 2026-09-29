import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';

/// Reusable Luxury E-Commerce AppBar with Brand Logo, Drawer Trigger or Back Button, and Badges
class ZeeScentsAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? titleText;
  final bool showLogo;
  final bool showDrawerButton;
  final bool showBackButton;
  final bool showWishlistBadge;
  final bool showCartBadge;
  final Function(int)? onNavigateTab;
  final List<Widget>? extraActions;

  const ZeeScentsAppBar({
    super.key,
    this.titleText,
    this.showLogo = true,
    this.showDrawerButton = false,
    this.showBackButton = false,
    this.showWishlistBadge = true,
    this.showCartBadge = true,
    this.onNavigateTab,
    this.extraActions,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 2);

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final wishlist = Provider.of<WishlistProvider>(context);

    Widget? leadingWidget;
    if (showDrawerButton) {
      leadingWidget = Builder(
        builder: (ctx) => Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Scaffold.of(ctx).openDrawer(),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
                  ),
                  child: const Icon(Icons.menu_rounded, color: AppColors.textPrimary, size: 20),
                ),
              ),
            ),
          ),
        ),
      );
    } else if (showBackButton) {
      leadingWidget = Padding(
        padding: const EdgeInsets.only(left: 10),
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: AppColors.textPrimary),
              ),
            ),
          ),
        ),
      );
    }

    Widget titleWidget;
    if (showLogo) {
      titleWidget = Text(
        'VELOUR',
        style: AppTypography.displayLarge.copyWith(
          letterSpacing: 4.0,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
        ),
      );
    } else {
      titleWidget = Text(
        titleText ?? 'VELOUR',
        style: AppTypography.headingMedium.copyWith(fontSize: 17, fontWeight: FontWeight.w700),
      );
    }

    return AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      leading: leadingWidget,
      title: titleWidget,
      actions: [
        ...?extraActions,
        if (showWishlistBadge)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onNavigateTab?.call(2),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
                    ),
                    child: Center(
                      child: Badge(
                        isLabelVisible: wishlist.itemCount > 0,
                        label: Text('${wishlist.itemCount}', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold)),
                        backgroundColor: AppColors.accentGold,
                        child: const Icon(Icons.favorite_border_rounded, size: 19, color: AppColors.textPrimary),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (showCartBadge)
          Padding(
            padding: const EdgeInsets.only(left: 3, right: 12),
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onNavigateTab?.call(3),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
                    ),
                    child: Center(
                      child: Badge(
                        isLabelVisible: cart.itemCount > 0,
                        label: Text('${cart.itemCount}', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold)),
                        backgroundColor: AppColors.primary,
                        child: const Icon(Icons.shopping_bag_outlined, size: 19, color: AppColors.textPrimary),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          color: AppColors.border.withValues(alpha: 0.5),
          height: 1,
        ),
      ),
    );
  }
}
