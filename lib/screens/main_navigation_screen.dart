import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_motion.dart';
import '../core/constants/app_typography.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/common/nav_bar_clearance.dart';
import 'home/home_screen.dart';
import 'shop/shop_screen.dart';
import 'wishlist/wishlist_screen.dart';
import 'cart/cart_screen.dart';
import 'profile/profile_screen.dart';

/// Static description of a tab.
class _NavTab {
  final int index;
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _NavTab(this.index, this.label, this.icon, this.activeIcon);
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  /// The five tabs, in order. Indexes are part of the contract every tab screen
  /// relies on through `onNavigateTab`, so they must stay stable.
  static const List<_NavTab> _tabs = [
    _NavTab(0, 'Home', Icons.home_outlined, Icons.home_rounded),
    _NavTab(1, 'Shop', Icons.checkroom_outlined, Icons.checkroom),
    _NavTab(2, 'Wishlist', Icons.favorite_border_rounded, Icons.favorite_rounded),
    _NavTab(3, 'Bag', Icons.shopping_bag_outlined, Icons.shopping_bag_rounded),
    _NavTab(4, 'Profile', Icons.person_outline_rounded, Icons.person_rounded),
  ];

  /// Tap target of an icon-only tab.
  static const double _itemSize = 48;

  /// Inset of the active item's content, either side of the icon.
  static const double _activePad = 12;

  static const double _iconSize = 22;
  static const double _labelSize = 12;
  static const double _gap = 6;

  /// Breathing room the sliding highlight keeps from the pill's own edges, so
  /// the ink block never bleeds into the border or its shadow.
  static const double _highlightInset = 4;

  /// The pill is a fixed piece of chrome, so the system text size is clamped
  /// rather than honoured. Below 1.0 nothing changes; past 1.2 the bar simply
  /// stops growing, which keeps five tabs and a readable active label on one
  /// line even at the largest system sizes.
  static const double _minTextScale = 1.0;
  static const double _maxTextScale = 1.2;

  int _currentIndex = 0;

  /// Attached to the visible tab so we can tell when its drawer is open. Only
  /// one tab is ever given the key, since an IndexedStack keeps them all alive.
  final GlobalKey<ScaffoldState> _tabScaffoldKey = GlobalKey<ScaffoldState>();

  bool _drawerOpen = false;

  final GlobalKey _barKey = GlobalKey();
  final GlobalKey _activeKey = GlobalKey();

  /// The sliding highlight's position, measured from the real laid-out item so
  /// it tracks exactly whatever the font metrics turn out to be.
  double _highlightLeft = 0;
  double _highlightWidth = _itemSize;
  bool _hasMeasured = false;

  /// Swaps tabs with a light haptic tick and a short cross-fade.
  ///
  /// Also the callback handed to every tab screen via `onNavigateTab`, so the
  /// tab indexes above must stay stable.
  void _onTabTapped(int index) {
    if (index == _currentIndex) return;
    HapticFeedback.lightImpact();
    // A snackbar left over from the tab you are leaving does not belong to
    // the screen you are moving to.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _currentIndex = index);
  }

  /// Measures the active item and moves the highlight onto it.
  void _measureActiveItem() {
    final itemContext = _activeKey.currentContext;
    final barContext = _barKey.currentContext;
    if (itemContext == null || barContext == null) return;

    final itemBox = itemContext.findRenderObject();
    final barBox = barContext.findRenderObject();
    if (itemBox is! RenderBox || barBox is! RenderBox) return;
    if (!itemBox.hasSize || !barBox.hasSize || !itemBox.attached) return;

    final left = itemBox.localToGlobal(Offset.zero, ancestor: barBox).dx;
    final width = itemBox.size.width;

    if ((left - _highlightLeft).abs() > 0.5 ||
        (width - _highlightWidth).abs() > 0.5) {
      setState(() {
        _highlightLeft = left;
        _highlightWidth = width;
      });
    }
    _hasMeasured = true;
  }

  /// Text scale used inside the pill, clamped to the range the bar can carry.
  double get _textScale =>
      AppTextScale.factorOf(context).clamp(_minTextScale, _maxTextScale);

  /// Width of a tab: icon-only, or icon plus its label when the label shows.
  double _activeWidth(_NavTab tab, bool showLabel) {
    if (!showLabel) return _itemSize;
    return _activePad * 2 + _iconSize + _gap + _labelWidth(tab.label);
  }

  /// Measures a label so the active item can be sized before layout.
  double _labelWidth(String label) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: AppTypography.buttonSmall.copyWith(
          fontSize: _labelSize * _textScale,
          height: 1.2,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    return painter.width;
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
    // The pill is fixed chrome: only its label follows the system text size,
    // and only up to [_maxTextScale]. A taller bar would swallow the tab it is
    // meant to sit above.
    final scale = _textScale;
    final barHeight = NavBarClearance.barHeight;

    // Five tap targets plus an active item carrying its label only fit from
    // roughly this width up. Below it the active tab shows its icon alone,
    // which still reads as the selected state.
    final pillWidth = MediaQuery.sizeOf(context).width -
        NavBarClearance.barMargin * 2;
    final showActiveLabel = pillWidth >= 300 * scale;
    final highlightHeight = barHeight - _highlightInset * 2;

    return LayoutBuilder(
      builder: (context, box) {
        // The highlight follows the measured item, so re-measure after layout.
        WidgetsBinding.instance
            .addPostFrameCallback((_) => _measureActiveItem());

        return Container(
          key: _barKey,
          height: barHeight,
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(barHeight / 2),
            border: Border.all(color: AppColors.line),
            boxShadow: [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.10),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          // Clamping here as well covers the count badges, which are the only
          // other text inside the pill.
          child: MediaQuery.withClampedTextScaling(
            minScaleFactor: _minTextScale,
            maxScaleFactor: _maxTextScale,
            // The row is shorter than the pill, so it is centred rather than
            // resting against the top edge — otherwise the icons sit above the
            // middle of the highlight that carries them.
            child: Stack(
              alignment: Alignment.center,
              children: [
                // The ink highlight, gliding between tabs. The very first
                // placement jumps into position rather than sliding in. It is
                // inset inside the pill so the ink never touches the border.
                AnimatedPositioned(
                  duration: (!_hasMeasured || AppMotion.isReduced(context))
                      ? Duration.zero
                      : AppMotion.base,
                  curve: AppMotion.enterDecelerate,
                  left: _highlightLeft,
                  width: _highlightWidth,
                  top: _highlightInset,
                  height: highlightHeight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: _highlightInset,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.ink,
                        borderRadius: BorderRadius.circular(
                          highlightHeight / 2,
                        ),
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
                        showActiveLabel: showActiveLabel,
                        badgeCount: switch (tab.index) {
                          2 => wishlist.itemCount,
                          3 => cart.itemCount,
                          _ => 0,
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem({
    required _NavTab tab,
    required bool isActive,
    required bool showActiveLabel,
    required int badgeCount,
  }) {
    final foreground = isActive ? AppColors.paper : AppColors.textMuted;
    // Inactive tabs are icon-only; the label belongs to the highlighted tab
    // alone, so the system text size only ever touches one string.
    final label = (isActive && showActiveLabel)
        ? Text(
            tab.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
            style: AppTypography.buttonSmall.copyWith(
              fontSize: _labelSize * _textScale,
              color: AppColors.paper,
              height: 1.2,
            ),
          )
        : null;

    return Semantics(
      button: true,
      selected: isActive,
      label: tab.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _onTabTapped(tab.index),
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            key: isActive ? _activeKey : null,
            height: _itemSize,
            width: _activeWidth(tab, label != null),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                _CountBadge(
                  count: badgeCount,
                  child: Icon(
                    isActive ? tab.activeIcon : tab.icon,
                    size: _iconSize,
                    color: foreground,
                  ),
                ),
                // Only the active tab carries its label; the highlight behind
                // it supplies the background.
                if (label != null) ...[
                  const SizedBox(width: _gap),
                  Flexible(child: label),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Wraps a nav icon with a count badge that bounces when the count changes.
class _CountBadge extends StatefulWidget {
  final int count;
  final Widget child;

  const _CountBadge({required this.count, required this.child});

  @override
  State<_CountBadge> createState() => _CountBadgeState();
}

class _CountBadgeState extends State<_CountBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 1.0, end: 1.45)
          .chain(CurveTween(curve: Curves.easeOut)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 1.45, end: 1.0)
          .chain(CurveTween(curve: Curves.easeIn)),
      weight: 60,
    ),
  ]).animate(_controller);

  @override
  void didUpdateWidget(_CountBadge oldWidget) {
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
    return Badge(
      isLabelVisible: widget.count > 0,
      label: Text(
        '${widget.count}',
        style: const TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: AppColors.textLight,
        ),
      ),
      backgroundColor: AppColors.terracotta,
      child: ScaleTransition(scale: _scale, child: widget.child),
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
