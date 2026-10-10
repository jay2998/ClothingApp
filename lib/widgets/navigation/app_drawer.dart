import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/data/clothing_data.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/info/about_screen.dart';
import '../../screens/info/contact_screen.dart';
import '../../screens/orders/orders_screen.dart';
import '../common/app_logo.dart';
import '../common/nav_bar_clearance.dart';

/// Luxury brand navigation drawer.
///
/// The drawer carries what the floating tab bar cannot: the full clothing
/// catalogue, the three departments, the categories, and the brand pages. Home,
/// Wishlist and Shopping Bag are deliberately absent — they already own a tab,
/// and repeating them only makes the list longer to scan.
class AppDrawer extends StatefulWidget {
  final Function(int)? onNavigateTab;

  const AppDrawer({super.key, this.onNavigateTab});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer>
    with SingleTickerProviderStateMixin {
  /// Longest stagger any row waits, in steps. Past this the delay is capped so
  /// a long category list still finishes revealing promptly.
  static const int _maxStaggerSteps = 12;

  /// One controller drives every row's entrance; each row reads its own slice
  /// of it through a `CurvedAnimation` Interval. A single timeline keeps the
  /// rows in lockstep and leaves no stray timers behind.
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: AppMotion.slow + AppMotion.stagger * _maxStaggerSteps,
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Reduced motion: land every row at its finished state, no slide, no fade.
    if (AppMotion.isReduced(context)) {
      _entrance.value = 1;
    } else {
      _entrance.forward();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  /// Fades [child] in and slides it from the drawer's edge, a beat after the row
  /// above it. Rows past [_maxStaggerSteps] share the last step.
  Widget _reveal(int index, Widget child) {
    if (AppMotion.isReduced(context)) return child;

    final total = _entrance.duration!.inMilliseconds;
    final stagger = AppMotion.stagger.inMilliseconds;
    final rise = AppMotion.slow.inMilliseconds;
    final steps = index.clamp(0, _maxStaggerSteps);
    final start = (steps * stagger / total).clamp(0.0, 1.0);
    final end = ((steps * stagger + rise) / total).clamp(0.0, 1.0);
    final curved = CurvedAnimation(
      parent: _entrance,
      curve: Interval(start, end, curve: AppMotion.enterDecelerate),
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(-0.08, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final productProvider = Provider.of<ProductProvider>(context);

    // Every row takes the next entrance slot, so the drawer reveals top to
    // bottom rather than all at once.
    var step = 0;
    Widget row(Widget child) => _reveal(step++, child);

    final children = <Widget>[
      row(_sectionLabel('SHOP')),
      row(
        _drawerTile(
          icon: PhosphorIconsRegular.storefront,
          title: 'All Apparel',
          // The badge is the real loaded catalogue. Nothing loaded yet, or
          // nothing to load, and the row carries no badge rather than a
          // misleading "0".
          badge: productProvider.allProducts.isNotEmpty
              ? '${productProvider.allProducts.length}'
              : null,
          onTap: () {
            Navigator.pop(context);
            productProvider.clearFilters();
            widget.onNavigateTab?.call(1);
          },
        ),
      ),
      row(
        _drawerTile(
          icon: PhosphorIconsRegular.sparkle,
          title: 'New arrivals',
          tag: 'New',
          onTap: () {
            Navigator.pop(context);
            productProvider.clearFilters();
            widget.onNavigateTab?.call(1);
          },
        ),
      ),
      row(
        _drawerTile(
          icon: PhosphorIconsRegular.sealPercent,
          title: 'Sale',
          tag: 'Sale',
          onTap: () {
            Navigator.pop(context);
            productProvider.clearFilters();
            widget.onNavigateTab?.call(1);
          },
        ),
      ),

      row(_divider()),
      row(_sectionLabel('DEPARTMENTS')),
      // Departments are set as type alone — Playfair at 20px — so the three
      // collections read as an editorial index rather than a list of icons.
      row(_departmentTile('Men', productProvider)),
      row(_departmentTile('Women', productProvider)),
      row(_departmentTile('Kids', productProvider)),

      row(_divider()),
      row(_sectionLabel('CATEGORIES')),
      // The backend still serves the original fragrance taxonomy, so the
      // drawer draws its categories from the local clothing set instead.
      ...ClothingData.categories.map(
        (category) => row(_categoryTile(category.name, productProvider)),
      ),

      row(_divider()),
      row(_sectionLabel('THE BRAND')),
      row(
        _drawerTile(
          icon: PhosphorIconsRegular.receipt,
          title: 'Track Orders',
          onTap: () {
            final navigator = Navigator.of(context);
            navigator.pop();
            if (auth.isAuthenticated) {
              navigator.push(
                MaterialPageRoute(
                  builder: (_) => OrdersScreen(
                    onBrowseCollection: () {
                      navigator.pop();
                      widget.onNavigateTab?.call(1);
                    },
                  ),
                ),
              );
            } else {
              navigator.push(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            }
          },
        ),
      ),
      row(
        _drawerTile(
          icon: PhosphorIconsRegular.info,
          title: 'About Almina Clothing',
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AboutScreen()),
            );
          },
        ),
      ),
      row(
        _drawerTile(
          icon: PhosphorIconsRegular.headset,
          title: 'Customer Care & Contact',
          onTap: () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ContactScreen()),
            );
          },
        ),
      ),
    ];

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
            // Drawer header — a paper card, inset from the linen page.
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
                  const AppLogo(width: 118, showTagline: false),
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

            // Scrollable content.
            Expanded(
              child: ListView(
                padding: EdgeInsets.only(
                  top: 4,
                  // The floating nav bar is painted above the drawer, so the
                  // drawer scrolls its last row clear of it.
                  bottom: 12 + NavBarClearance.of(context),
                ),
                children: children,
              ),
            ),

            // Footer account card.
            _buildFooter(auth),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Rows
  // ---------------------------------------------------------------------------

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Text(
        label,
        style: AppTypography.overline.copyWith(color: AppColors.accentGoldDark),
      ),
    );
  }

  Widget _divider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Divider(color: AppColors.border, height: 1),
    );
  }

  /// A department — type only, Playfair at 20px.
  Widget _departmentTile(String name, ProductProvider provider) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      title: Text(name, style: AppTypography.titleLarge.copyWith(fontSize: 20)),
      trailing: const Icon(
        PhosphorIconsRegular.caretRight,
        size: 16,
        color: AppColors.textMuted,
      ),
      onTap: () {
        Navigator.pop(context);
        provider.setSelectedDepartment(name);
        widget.onNavigateTab?.call(1);
      },
    );
  }

  Widget _categoryTile(String name, ProductProvider provider) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      title: Text(
        name,
        style: AppTypography.bodyMedium.copyWith(
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      trailing: const Icon(
        PhosphorIconsRegular.caretRight,
        size: 12,
        color: AppColors.textMuted,
      ),
      onTap: () {
        Navigator.pop(context);
        provider.setSearchQuery('');
        provider.setSelectedCategory(name);
        widget.onNavigateTab?.call(1);
      },
    );
  }

  /// A standard row: a Phosphor mark, a label, and either a terracotta tag
  /// ([tag], for New arrivals / Sale), a count ([badge]), or a quiet caret.
  Widget _drawerTile({
    required IconData icon,
    required String title,
    String? badge,
    String? tag,
    required VoidCallback onTap,
  }) {
    final marker = tag ?? badge;

    return ListTile(
      leading: Icon(icon, color: AppColors.textPrimary, size: 20),
      title: Text(
        title,
        style: AppTypography.bodyMedium.copyWith(
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      trailing: marker != null
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.terracotta,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Text(
                marker,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : const Icon(
              PhosphorIconsRegular.caretRight,
              size: 16,
              color: AppColors.textMuted,
            ),
      onTap: onTap,
    );
  }

  Widget _buildFooter(AuthProvider auth) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.8)),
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
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text(
                  'Sign In / Register',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
    );
  }
}
