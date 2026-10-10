import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_motion.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/common/nav_bar_clearance.dart';
import 'home/home_screen.dart';
import 'shop/shop_screen.dart';
import 'wishlist/wishlist_screen.dart';
import 'cart/cart_screen.dart';
import 'profile/profile_screen.dart';

/// Static description of a tab.
///
/// Icons come from Phosphor in two weights: [icon] is the outline used when the
/// tab is idle, [activeIcon] the filled one used while it is selected.
class _NavTab {
  final int index;
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _NavTab(this.index, this.label, this.icon, this.activeIcon);
}

/// Size of a nav icon.
const double _iconSize = 24;

/// Square the bag's icon is laid out in, so its count badge can sit on the
/// icon's top-right corner without the circle touching the 24px glyph. The
/// slot is exactly as tall as the item, so the icon still lines up with the
/// tighter slots the other tabs use.
const double _iconSlot = 48;

/// Diameter of the bag's count badge circle.
const double _badgeSize = 16;

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  /// The five tabs, in order. Indexes are part of the contract every tab screen
  /// relies on through `onNavigateTab`, so they must stay stable.
  static const List<_NavTab> _tabs = [
    _NavTab(
      0,
      'Home',
      PhosphorIconsRegular.house,
      PhosphorIconsFill.house,
    ),
    _NavTab(
      1,
      'Shop',
      PhosphorIconsRegular.storefront,
      PhosphorIconsFill.storefront,
    ),
    _NavTab(
      2,
      'Wishlist',
      PhosphorIconsRegular.heart,
      PhosphorIconsFill.heart,
    ),
    _NavTab(
      3,
      'Bag',
      PhosphorIconsRegular.handbag,
      PhosphorIconsFill.handbag,
    ),
    _NavTab(
      4,
      'Profile',
      PhosphorIconsRegular.userCircle,
      PhosphorIconsFill.userCircle,
    ),
  ];

  /// Corner radius of the floating container.
  static const double _barRadius = 32;

  /// Padding inside the container, so the active pill never touches its edge.
  static const double _barPadding = 6;

  /// Tap target of an icon-only tab.
  static const double _itemSize = 48;

  /// Horizontal padding inside the active pill.
  static const double _activePad = 12;

  /// Gap between the active tab's icon and its label.
  static const double _gap = 8;

  /// Blur radius of the container's `BackdropFilter`.
  static const double _blurSigma = 24;

  /// Duration of the pill's slide between tabs.
  static const Duration _pillDuration = Duration(milliseconds: 320);

  /// Cubic curve of the pill's slide — it overshoots slightly, then settles.
  static const Curve _pillCurve = Curves.easeOutBack;

  int _currentIndex = 0;

  /// Attached to the visible tab so we can tell when its drawer is open. Only
  /// one tab is ever given the key, since an IndexedStack keeps them all alive.
  final GlobalKey<ScaffoldState> _tabScaffoldKey = GlobalKey<ScaffoldState>();

  bool _drawerOpen = false;

  final GlobalKey _activeKey = GlobalKey();

  /// The inner stack the pill is positioned in. Its own box is the reference
  /// frame `AnimatedPositioned` uses, so the item is measured against it.
  final GlobalKey _barKey = GlobalKey();

  /// The active item's box, as measured from the laid-out bar. The pill is
  /// positioned inside it, so it settles over the item's own icon and label
  /// whatever the label metrics turn out to be.
  Rect _activeBox = Rect.zero;

  /// True once the active item has been measured and the pill can slide
  /// between tabs. Before then it is placed rather than animated, so it never
  /// slides in from the bar's corner.
  bool _hasMeasured = false;

  /// Swaps tabs with a light haptic tick.
  ///
  /// Also the callback handed to every tab screen via `onNavigateTab`, so the
  /// tab indexes above must stay stable.
  void _onTabTapped(int index) {
    if (index == _currentIndex) return;
    HapticFeedback.selectionClick();
    // A snackbar left over from the tab you are leaving does not belong to
    // the screen you are moving to.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _currentIndex = index);
  }

  /// Measures the active item and moves the pill onto it.
  ///
  /// Every value is taken from the laid-out item itself, so the pill tracks the
  /// real geometry rather than a width formula.
  void _measureActiveItem() {
    final itemContext = _activeKey.currentContext;
    final barContext = _barKey.currentContext;
    if (itemContext == null || barContext == null) return;

    final itemBox = itemContext.findRenderObject();
    final barBox = barContext.findRenderObject();
    if (itemBox is! RenderBox || barBox is! RenderBox) return;
    if (!itemBox.hasSize || !barBox.hasSize || !itemBox.attached) return;

    final size = itemBox.size;
    final topLeft = itemBox.localToGlobal(Offset.zero, ancestor: barBox);
    final next = Rect.fromLTWH(topLeft.dx, topLeft.dy, size.width, size.height);

    if ((next.left - _activeBox.left).abs() > 0.5 ||
        (next.width - _activeBox.width).abs() > 0.5 ||
        (next.height - _activeBox.height).abs() > 0.5) {
      setState(() => _activeBox = next);
    }
    if (!_hasMeasured) setState(() => _hasMeasured = true);
  }

  /// Watches the active tab's Scaffold for an open drawer.
  ///
  /// `ScaffoldState` offers no open/close callback, so this re-checks after
  /// each frame and only rebuilds when the value actually changes.
  void _watchDrawer() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final open = _tabScaffoldKey.currentState?.isDrawerOpen ?? false;
      if (open != _drawerOpen) setState(() => _drawerOpen = open);
      _watchDrawer();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final wishlist = Provider.of<WishlistProvider>(context);

    // The drawer is painted by the active tab's own Scaffold, so it always
    // ends up underneath this pill. Hiding the pill while it is open is what
    // makes the drawer appear on top.
    _watchDrawer();

    final screens = [
      HomeScreen(
        onNavigateToShop: () => _onTabTapped(1),
        onNavigateTab: _onTabTapped,
        isActive: _currentIndex == 0,
        scaffoldKey: _currentIndex == 0 ? _tabScaffoldKey : null,
      ),
      ShopScreen(
        onNavigateTab: _onTabTapped,
        isActive: _currentIndex == 1,
        scaffoldKey: _currentIndex == 1 ? _tabScaffoldKey : null,
      ),
      WishlistScreen(
        onNavigateToShop: () => _onTabTapped(1),
        onNavigateTab: _onTabTapped,
        isActive: _currentIndex == 2,
        scaffoldKey: _currentIndex == 2 ? _tabScaffoldKey : null,
      ),
      CartScreen(
        onNavigateToShop: () => _onTabTapped(1),
        onNavigateTab: _onTabTapped,
        scaffoldKey: _currentIndex == 3 ? _tabScaffoldKey : null,
      ),
      ProfileScreen(
        onNavigateTab: _onTabTapped,
        scaffoldKey: _currentIndex == 4 ? _tabScaffoldKey : null,
      ),
    ];

    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: _currentIndex,
            children: [
              for (int i = 0; i < screens.length; i++)
                _FadeInTab(isActive: _currentIndex == i, child: screens[i]),
            ],
          ),
          // Taken out of the tree while the drawer is open, so the drawer is
          // never overlapped by the nav bar.
          if (!_drawerOpen)
            Positioned(
              left: NavBarClearance.barMargin,
              right: NavBarClearance.barMargin,
              bottom: NavBarClearance.barMargin,
              child: SafeArea(top: false, child: _buildPillBar(cart, wishlist)),
            ),
        ],
      ),
    );
  }

  Widget _buildPillBar(CartProvider cart, WishlistProvider wishlist) {
    return LayoutBuilder(
      builder: (context, box) {
        // The pill is positioned over the measured item, so re-measure on
        // every layout — the width changes as the active label swaps.
        WidgetsBinding.instance.addPostFrameCallback((_) => _measureActiveItem());

        return ClipRRect(
          borderRadius: BorderRadius.circular(_barRadius),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: _blurSigma, sigmaY: _blurSigma),
            child: Container(
              height: NavBarClearance.barHeight,
              decoration: BoxDecoration(
                color: AppColors.navGlass,
                borderRadius: BorderRadius.circular(_barRadius),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.4),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              // The bar is shorter than its container, so it is centred
              // rather than resting against the top edge.
              child: Padding(
                padding: const EdgeInsets.all(_barPadding),
                child: Stack(
                  key: _barKey,
                  alignment: Alignment.center,
                  // The bag badge hangs a few pixels above its slot; without
                  // this it would be clipped by the bar's own bounds.
                  clipBehavior: Clip.none,
                  children: [
                    // The active pill, gliding between tabs. The first frame
                    // places it rather than sliding it in from the bar's edge,
                    // and it stays out of the way until measured.
                    if (_hasMeasured)
                      AnimatedPositioned(
                        duration: _pillDuration,
                        curve: _pillCurve,
                        left: _activeBox.left,
                        width: _activeBox.width,
                        top: _activeBox.top,
                        height: _activeBox.height,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.navPill,
                            borderRadius: BorderRadius.circular(
                              _activeBox.height / 2,
                            ),
                          ),
                        ),
                      ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final tab in _tabs)
                          _buildNavItem(
                            tab: tab,
                            isActive: tab.index == _currentIndex,
                            // One shared cart drives the bag badge; the other
                            // tabs take none.
                            badgeCount: switch (tab.index) {
                              3 => cart.itemCount,
                              _ => 0,
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// One tab. Icons are sized 24 in Phosphor: outline when idle, filled when
  /// the pill is under it.
  Widget _buildNavItem({
    required _NavTab tab,
    required bool isActive,
    required int badgeCount,
  }) {
    return Semantics(
      button: true,
      selected: isActive,
      label: tab.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _onTabTapped(tab.index),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            key: isActive ? _activeKey : null,
            height: _itemSize,
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(
              horizontal: isActive ? _activePad : 0,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _NavIcon(
                  isActive: isActive,
                  tab: tab,
                  badgeCount: badgeCount,
                ),
                // Only the active tab carries its label; the pill behind it
                // supplies the background.
                if (isActive) ...[
                  const SizedBox(width: _gap),
                  Text(
                    tab.label,
                    maxLines: 1,
                    softWrap: false,
                    style: AppTextStyles.navLabel,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A nav icon, plus its heart pop and the bag's count badge.
///
/// The icon scales 1 → 1.3 → 1 with [Curves.elasticOut] whenever the tab
/// becomes active, so the wishlist and the rest of the tabs share one gesture
/// rather than only the heart springing.
class _NavIcon extends StatefulWidget {
  final bool isActive;
  final _NavTab tab;

  /// The shared cart quantity, carried by the bag tab. Zero means no badge.
  final int badgeCount;

  const _NavIcon({
    required this.isActive,
    required this.tab,
    required this.badgeCount,
  });

  @override
  State<_NavIcon> createState() => _NavIconState();
}

class _NavIconState extends State<_NavIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
    value: 1,
  );

  late final Animation<double> _pop = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 1.0, end: 1.3)
          .chain(CurveTween(curve: Curves.easeOut)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 1.3, end: 1.0)
          .chain(CurveTween(curve: Curves.elasticOut)),
      weight: 60,
    ),
  ]).animate(_controller);

  @override
  void didUpdateWidget(_NavIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      widget.isActive ? widget.tab.activeIcon : widget.tab.icon,
      size: _iconSize,
      // The active icon sits on the dark pill, so it takes the cream; the idle
      // icons sit on the translucent cream bar and use the deeper brown.
      color: widget.isActive ? AppColors.navCream : AppColors.navInactive,
    );
    final popping = ScaleTransition(scale: _pop, child: icon);

    // Only the bag carries a count. It lays its icon out in a square slot wide
    // enough for the badge to sit on the icon's top-right corner, fully
    // outside the glyph, while the label keeps the pill from widening. The
    // other tabs keep a tight slot so their labels stay compact.
    if (widget.tab.index != 3) {
      return Semantics(label: widget.tab.label, child: popping);
    }

    return Semantics(
      label: widget.tab.label,
      child: SizedBox.square(
        dimension: _iconSlot,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            popping,
            // The badge is the shared cart, not a fixed demo number, and an
            // empty bag shows no badge at all.
            if (widget.badgeCount > 0)
              _NavBadge(count: widget.badgeCount),
          ],
        ),
      ),
    );
  }
}

/// Terracotta count badge: a 16px circle over the bag icon's top-right corner,
/// springing in with an elastic curve.
class _NavBadge extends StatefulWidget {
  /// The shared cart quantity. The caller decides whether that is anything to
  /// show: this widget always draws what it is given.
  final int count;

  const _NavBadge({required this.count});

  @override
  State<_NavBadge> createState() => _NavBadgeState();
}

class _NavBadgeState extends State<_NavBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  late final Animation<double> _scale = CurvedAnimation(
    parent: _controller,
    curve: Curves.elasticOut,
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void didUpdateWidget(_NavBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count != oldWidget.count) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: -4,
      top: -4,
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: _badgeSize,
          height: _badgeSize,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.navBadge,
            shape: BoxShape.circle,
          ),
          child: Text(
            '${widget.count}',
            maxLines: 1,
            style: AppTextStyles.navBadge,
          ),
        ),
      ),
    );
  }
}

/// Fades its child in whenever it becomes the active tab.
///
/// Wrapping each IndexedStack child (rather than keying the IndexedStack
/// itself) keeps every tab's state and scroll offset alive across switches.
class _FadeInTab extends StatefulWidget {
  final bool isActive;
  final Widget child;

  const _FadeInTab({required this.isActive, required this.child});

  @override
  State<_FadeInTab> createState() => _FadeInTabState();
}

class _FadeInTabState extends State<_FadeInTab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.base,
    value: 1,
  );
  late final Animation<double> _fade = _controller;
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, AppMotion.riseOffset),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(parent: _controller, curve: AppMotion.enterDecelerate),
  );

  @override
  void didUpdateWidget(_FadeInTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
