import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../common/app_logo.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../providers/cart_provider.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/info/about_screen.dart';
import '../../screens/info/contact_screen.dart';
import '../../screens/orders/orders_screen.dart';

/// Luxury Brand Navigation Drawer
import '../common/nav_bar_clearance.dart';
import '../../core/constants/app_radius.dart';

class AppDrawer extends StatelessWidget {
  final Function(int)? onNavigateTab;

  const AppDrawer({super.key, this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final productProvider = Provider.of<ProductProvider>(context);
    final wishlist = Provider.of<WishlistProvider>(context);
    final cart = Provider.of<CartProvider>(context);
    final categories = productProvider.categories;

    return Drawer(
      backgroundColor: AppColors.linen,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(AppRadius.card),
          bottomRight: Radius.circular(AppRadius.card),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Drawer header — a paper card, inset from the linen page
            Container(
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: AppRadius.cardRadius,
                border: Border.all(color: AppColors.lineSoft),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: AppLogo(width: 118, showTagline: false),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Close menu',
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 22,
                      color: AppColors.textPrimary,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: ListView(
                padding: EdgeInsets.only(
                  top: 12,
                  // The floating nav bar is painted above the drawer, so the
                  // drawer scrolls its last row clear of it.
                  bottom: 12 + NavBarClearance.of(context),
                ),
                children: [
                  // Main Navigation Items
                  _drawerTile(
                    icon: Icons.home_outlined,
                    title: 'Home',
                    onTap: () {
                      Navigator.pop(context);
                      onNavigateTab?.call(0);
                    },
                  ),
                  _drawerTile(
                    icon: Icons.checkroom_outlined,
                    title: 'All Apparel',
                    badge: '${productProvider.allProducts.length}',
                    onTap: () {
                      Navigator.pop(context);
                      productProvider.clearFilters();
                      onNavigateTab?.call(1);
                    },
                  ),
                  _drawerTile(
                    icon: Icons.favorite_border_rounded,
                    title: 'Wishlist',
                    badge: wishlist.itemCount > 0
                        ? '${wishlist.itemCount}'
                        : null,
                    onTap: () {
                      Navigator.pop(context);
                      onNavigateTab?.call(2);
                    },
                  ),
                  _drawerTile(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Shopping Bag',
                    badge: cart.itemCount > 0 ? '${cart.itemCount}' : null,
                    onTap: () {
                      Navigator.pop(context);
                      onNavigateTab?.call(3);
                    },
                  ),

                  // Clothing Departments / Categories
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Divider(color: AppColors.border, height: 1),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 8,
                    ),
                    child: Text(
                      'DEPARTMENTS',
                      style: AppTypography.overline.copyWith(
                        color: AppColors.accentGoldDark,
                      ),
                    ),
                  ),
                  _drawerTile(
                    icon: Icons.man,
                    title: 'Men\'s Collection',
                    onTap: () {
                      Navigator.pop(context);
                      productProvider.setSelectedDepartment('Men');
                      onNavigateTab?.call(1);
                    },
                  ),
                  _drawerTile(
                    icon: Icons.woman,
                    title: 'Women\'s Collection',
                    onTap: () {
                      Navigator.pop(context);
                      productProvider.setSelectedDepartment('Women');
                      onNavigateTab?.call(1);
                    },
                  ),
                  _drawerTile(
                    icon: Icons.child_care,
                    title: 'Kids\' Collection',
                    onTap: () {
                      Navigator.pop(context);
                      productProvider.setSelectedDepartment('Kids');
                      onNavigateTab?.call(1);
                    },
                  ),

                  if (categories.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      child: Divider(color: AppColors.border, height: 1),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 8,
                      ),
                      child: Text(
                        'CATEGORIES',
                        style: AppTypography.overline.copyWith(
                          color: AppColors.accentGoldDark,
                        ),
                      ),
                    ),
                    ...categories.map((category) {
                      return ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 0,
                        ),
                        title: Text(
                          category.name,
                          style: AppTypography.bodyMedium.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 12,
                          color: AppColors.textMuted,
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          productProvider.setSearchQuery('');
                          productProvider.setSelectedCategory(category.name);
                          onNavigateTab?.call(1);
                        },
                      );
                    }),
                  ],

                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Divider(color: AppColors.border, height: 1),
                  ),

                  // Brand & Information
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 8,
                    ),
                    child: Text(
                      'THE BRAND',
                      style: AppTypography.overline.copyWith(
                        color: AppColors.accentGoldDark,
                      ),
                    ),
                  ),
                  _drawerTile(
                    icon: Icons.receipt_long_outlined,
                    title: 'Track Orders',
                    onTap: () {
                      Navigator.pop(context);
                      if (auth.isAuthenticated) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const OrdersScreen(),
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        );
                      }
                    },
                  ),
                  _drawerTile(
                    icon: Icons.info_outline_rounded,
                    title: 'About Almina Clothing',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AboutScreen()),
                      );
                    },
                  ),
                  _drawerTile(
                    icon: Icons.support_agent_rounded,
                    title: 'Customer Care & Contact',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ContactScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Footer Account Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 0.8),
                ),
              ),
              child: auth.isAuthenticated
                  ? Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            auth.user?.fullName.isNotEmpty == true
                                ? auth.user!.fullName[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                auth.user?.fullName ?? 'Customer',
                                style: AppTypography.bodySmall.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                auth.user?.email ?? '',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textMuted,
                                  fontSize: 10,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Sign out',
                          icon: const Icon(
                            Icons.logout_rounded,
                            size: 20,
                            color: AppColors.error,
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            auth.logout();
                          },
                        ),
                      ],
                    )
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'Sign In / Register',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerTile({
    required IconData icon,
    required String title,
    String? badge,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textPrimary, size: 20),
      title: Text(
        title,
        style: AppTypography.bodyMedium.copyWith(
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      trailing: badge != null
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.terracotta,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.textMuted,
            ),
      onTap: onTap,
    );
  }
}
