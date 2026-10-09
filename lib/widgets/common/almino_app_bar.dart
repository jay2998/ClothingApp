import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import 'app_logo.dart';

/// The single app bar used across the app.
///
/// Carries the brand logo, a drawer trigger or back button, and the wishlist
/// and bag badges. Detail screens opt out of the badges; tab screens opt out
/// of the back button.
///
/// Use [AlminaSliverAppBar] where the bar has to live inside a `slivers` list.
class AlminaAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? titleText;
  final bool showLogo;
  final bool showDrawerButton;
  final bool showBackButton;
  final bool showWishlistBadge;
  final bool showCartBadge;
  final Function(int)? onNavigateTab;
  final List<Widget>? extraActions;

  /// Overrides the default back/menu glyph (e.g. a close button).
  final IconData? leadingIcon;

  /// Overrides the default `Navigator.pop` on the back button.
  final VoidCallback? onBack;

  /// Hide the hairline under the bar.
  final bool showDivider;

  const AlminaAppBar({
    super.key,
    this.titleText,
    this.showLogo = true,
    this.showDrawerButton = false,
    this.showBackButton = false,
    this.showWishlistBadge = true,
    this.showCartBadge = true,
    this.onNavigateTab,
    this.extraActions,
    this.leadingIcon,
    this.onBack,
    this.showDivider = true,
  });

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (showDivider ? 2 : 0));

  @override
  Widget build(BuildContext context) {
    final cart = showCartBadge ? Provider.of<CartProvider>(context) : null;
    final wishlist = showWishlistBadge ? Provider.of<WishlistProvider>(context) : null;

    Widget? leadingWidget;
    if (showDrawerButton) {
      leadingWidget = Builder(
        builder: (ctx) => Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Center(
            child: AppBarIconButton(
              icon: leadingIcon ?? Icons.menu_rounded,
              iconSize: 20,
              semanticLabel: 'Open menu',
              onTap: () => Scaffold.of(ctx).openDrawer(),
            ),
          ),
        ),
      );
    } else if (showBackButton) {
      leadingWidget = Padding(
        padding: const EdgeInsets.only(left: 10),
        child: Center(
          child: AppBarIconButton(
            icon: leadingIcon ?? Icons.arrow_back_ios_new_rounded,
            iconSize: 17,
            semanticLabel: 'Back',
            onTap: onBack ?? () => Navigator.pop(context),
          ),
        ),
      );
    }

    return AppBar(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleSpacing: 0,
      shape: _curvedBottomShape,
      leading: leadingWidget,
      title: Center(
        child: buildTitle(showLogo: showLogo, titleText: titleText),
      ),
      actions: buildActions(
        context,
        wishlist: wishlist,
        cart: cart,
        onNavigateTab: onNavigateTab,
        extraActions: extraActions,
      ),
      bottom: showDivider ? _divider() : null,
    );
  }
}

/// Sliver variant of [AlminaAppBar], for bars that live inside a `slivers`
/// list. Shares the same chrome, badges and tokens.
class AlminaSliverAppBar extends StatelessWidget {
  final String? titleText;
  final bool showLogo;
  final bool showDrawerButton;
  final bool showWishlistBadge;
  final bool showCartBadge;
  final Function(int)? onNavigateTab;
  final List<Widget>? extraActions;
   final bool pinned;
  final bool floating;
  final bool showDivider;

  const AlminaSliverAppBar({
    super.key,
    this.titleText,
    this.showLogo = true,
    this.showDrawerButton = false,
    this.showWishlistBadge = true,
    this.showCartBadge = true,
    this.onNavigateTab,
    this.extraActions,
    this.pinned = true,
    this.floating = false,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final cart = showCartBadge ? Provider.of<CartProvider>(context) : null;
    final wishlist = showWishlistBadge ? Provider.of<WishlistProvider>(context) : null;

    return SliverAppBar(
      pinned: pinned,
      floating: floating,
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      shape: _curvedBottomShape,
      leading: showDrawerButton
          ? Builder(
              builder: (ctx) => Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Center(
                  child: AppBarIconButton(
                    icon: Icons.menu_rounded,
                    iconSize: 20,
                    semanticLabel: 'Open menu',
                    onTap: () => Scaffold.of(ctx).openDrawer(),
                  ),
                ),
              ),
            )
          : null,
      title: buildTitle(showLogo: showLogo, titleText: titleText),
      actions: buildActions(
        context,
        wishlist: wishlist,
        cart: cart,
        onNavigateTab: onNavigateTab,
        extraActions: extraActions,
      ),
      bottom: showDivider ? _divider() : null,
    );
  }
}

// ---------------------------------------------------------------------------
// Shared pieces
// ---------------------------------------------------------------------------

/// The Almina Clothing wordmark, or a screen title when [showLogo] is false.
Widget buildTitle({required bool showLogo, String? titleText}) {
  if (showLogo) {
    return const AppLogo(
      width: 104,
      showTagline: false,
      alignment: Alignment.center,
    );
  }
  return Text(
    titleText ?? 'Almina Clothing',
    style: AppTypography.headingMedium.copyWith(
      fontSize: 17,
      fontWeight: FontWeight.w700,
    ),
  );
}

/// Wishlist and bag badge actions, shared by both app bar variants and by the
/// home tab's own pinned header, so every tab carries the same two icons.
List<Widget> buildActions(
  BuildContext context, {
  required WishlistProvider? wishlist,
  required CartProvider? cart,
  Function(int)? onNavigateTab,
  List<Widget>? extraActions,
}) {
  return [
    ...?extraActions,
    if (wishlist != null)
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Center(
          child: AppBarIconButton(
            onTap: () => onNavigateTab?.call(2),
            semanticLabel: wishlist.itemCount > 0
                ? 'Wishlist, ${wishlist.itemCount} items'
                : 'Wishlist',
            icon: Icons.favorite_border_rounded,
            count: wishlist.itemCount,
            badgeColor: AppColors.terracotta,
          ),
        ),
      ),
    if (cart != null)
      Padding(
        padding: const EdgeInsets.only(left: 3, right: 12),
        child: Center(
          child: AppBarIconButton(
            onTap: () => onNavigateTab?.call(3),
            semanticLabel: cart.itemCount > 0
                ? 'Shopping bag, ${cart.itemCount} items'
                : 'Shopping bag',
            icon: Icons.shopping_bag_outlined,
            count: cart.itemCount,
            badgeColor: AppColors.primary,
          ),
        ),
      ),
  ];
}

PreferredSize _divider() {
  return PreferredSize(
    preferredSize: const Size.fromHeight(1),
    child: Container(
      color: AppColors.border.withValues(alpha: 0.5),
      height: 1,
    ),
  );
}

/// A gentle continuous curve cut into the bottom edge of the top app bar,
/// giving the navbar a soft, pill-like silhouette without rounding its top
/// corners (it sits flush against the system status bar).
final ShapeBorder _curvedBottomShape = const _CurvedBottomAppBar();

class _CurvedBottomAppBar extends ShapeBorder {
  const _CurvedBottomAppBar();

  @override
  EdgeInsetsGeometry get dimensions =>
      const EdgeInsets.only(bottom: _curveDepth);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _curvedPath(rect);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _curvedPath(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}

/// Depth of the bottom curve, in device pixels.
const double _curveDepth = 18.0;

Path _curvedPath(Rect rect) {
  final top = rect.top;
  final bottom = rect.bottom;
  final left = rect.left;
  final right = rect.right;

  return Path()
    ..moveTo(left, top)
    ..lineTo(left, bottom - _curveDepth)
    ..cubicTo(
      left,
      bottom,
      right,
      bottom,
      right,
      bottom - _curveDepth,
    )
    ..lineTo(right, top)
    ..close();
}

/// Soft circular icon button used for the menu, back and action slots.
/// Keeps a 48x48 tap target around a 38px visual.
class AppBarIconButton extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;

  /// Icon size. The wishlist and bag actions both use the default.
  final double iconSize;

  final String? semanticLabel;

  /// Count shown in the corner badge. Zero or less hides it.
  final int count;

  /// Badge fill. Terracotta for the wishlist, ink for the bag.
  final Color badgeColor;

  const AppBarIconButton({
    super.key,
    required this.onTap,
    required this.icon,
    this.iconSize = 19,
    this.semanticLabel,
    this.count = 0,
    this.badgeColor = AppColors.terracotta,
  });

  /// Visual diameter of the soft circle.
  static const double _diameter = 38;

  /// Diameter of the count pip.
  static const double _pipSize = 15;

  @override
  Widget build(BuildContext context) {
    // The pip is centred on the icon's own top-right corner, so it reads as
    // part of the icon rather than as a dot floating beside it.
    final pipInset = (_diameter - iconSize) / 2 - _pipSize / 2;

    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Center(
            child: SizedBox(
              height: _diameter,
              width: _diameter,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // The circle, filling its box.
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.border.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  ),
                  // The icon, centred.
                  Center(
                    child: Icon(
                      icon,
                      color: AppColors.textPrimary,
                      size: iconSize,
                    ),
                  ),
                  // The count, on the icon's corner.
                  if (count > 0)
                    Positioned(
                      top: pipInset,
                      right: pipInset,
                      child: _CountPip(count: count, color: badgeColor),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The small filled count pip. Clamped so a three digit count cannot grow
/// into a shape wider than the icon it belongs to.
class _CountPip extends StatelessWidget {
  final int count;
  final Color color;

  const _CountPip({required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    final label = count > 99 ? '99+' : '$count';

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: AppBarIconButton._pipSize),
      child: SizedBox(
        height: AppBarIconButton._pipSize,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.surface, width: 1.4),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Center(
              // Shrink-wraps the count so a wider label widens the pip rather
              // than pushing it off the icon.
              widthFactor: 1,
              // The pip is a fixed shape: its count never scales with the
              // system text size, which would turn it into a lozenge.
              child: MediaQuery.withNoTextScaling(
                child: Text(
                  label,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 9.5,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textLight,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
