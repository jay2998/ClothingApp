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
import '../widgets/common/light_sweep.dart';
import '../widgets/common/nav_bar_clearance.dart';
import '../widgets/common/reveal.dart';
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

/// Corner radius of the floating container.
const double _barRadius = 32;

/// Padding inside the container, so the active pill never touches its edge.
const double _barPadding = 6;

/// Tap target of an icon-only tab.
const double _itemSize = 48;

/// Horizontal padding inside the active pill.
const double _activePad = 12;

/// Gap between the active tab's icon and its label.
const double _gap = 8;

/// Blur radius of the container's `BackdropFilter`.
const double _blurSigma = 24;

/// Duration of the pill's slide between tabs.
const Duration _pillDuration = Duration(milliseconds: 320);

/// Cubic curve of the pill's slide — it overshoots slightly, then settles.
const Curve _pillCurve = Curves.easeOutBack;

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  /// The five tabs, in order. Indexes are part of the contract every tab screen
  /// relies on through `onNavigateTab`, so they must stay stable.
  static const List<_NavTab> _tabs = [
    _NavTab(0, 'Home', PhosphorIconsRegular.house, PhosphorIconsFill.house),
    _NavTab(
      1,
      'Shop',
      PhosphorIconsRegular.storefront,
      PhosphorIconsFill.storefront,
    ),
    _NavTab(2, 'Wishlist', PhosphorIconsRegular.heart, PhosphorIconsFill.heart),
    _NavTab(3, 'Bag', PhosphorIconsRegular.handbag, PhosphorIconsFill.handbag),
    _NavTab(
      4,
      'Profile',
      PhosphorIconsRegular.userCircle,
      PhosphorIconsFill.userCircle,
    ),
  ];

  /// The tab showing now — which screen is on top, and the item the pill is
  /// measured against.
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

  @override
  void initState() {
    super.initState();
    // One watcher, started once. Scheduling this from build() instead would
    // stack a fresh self-perpetuating callback on every rebuild — and the
    // cart and wishlist providers rebuild this shell on every change — so a
    // session would end up running a growing number of callbacks every frame.
    _watchDrawer();
  }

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
  /// The drawer is painted by the active tab's own Scaffold, so it always ends
  /// up underneath this pill — hiding the pill while the drawer is open is what
  /// makes the drawer appear on top.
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
              // The bar rises into place once the shell has settled, so the
              // app opens with the chrome arriving rather than already there.
              child: SafeArea(
                top: false,
                child: Reveal(
                  delay: const Duration(milliseconds: 120),
                  duration: AppMotion.slow,
                  dy: 30,
                  child: _buildPillBar(cart, wishlist),
                ),
              ),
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
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _measureActiveItem(),
        );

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
                    // Warmth behind the active tab: a terracotta halo that
                    // breathes on its own and follows the pill from tab to
                    // tab.
                    if (_hasMeasured) _NavAura(box: _activeBox),

                    // A beacon riding the top edge above the active tab, so
                    // the eye lands on it before the label has faded up.
                    if (_hasMeasured)
                      AnimatedPositioned(
                        duration: _pillDuration,
                        curve: _pillCurve,
                        left: _activeBox.left + _activeBox.width / 2 - 3,
                        top: -_barPadding + 1,
                        width: 6,
                        height: 6,
                        child: _NavBeacon(key: ValueKey(_currentIndex)),
                      ),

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
                        child: IgnorePointer(
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.navPill,
                              borderRadius: BorderRadius.circular(
                                _activeBox.height / 2,
                              ),
                            ),
                            // A top-down highlight, so the slab reads as glass
                            // catching the light rather than as flat black.
                            child: const _PillSheen(),
                          ),
                        ),
                      ),

                    // A slow band of light crossing the glass, keeping the bar
                    // alive while nothing else is moving.
                    Positioned.fill(
                      child: LightSweep(
                        loop: true,
                        duration: AppMotion.ambientLoop,
                        color: AppColors.textLight,
                        spread: 0.4,
                        angle: 0.15,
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
          // A terracotta ripple, so even a tap that lands on the current tab
          // reads as the brand answering.
          splashColor: AppColors.terracotta.withValues(alpha: 0.22),
          highlightColor: Colors.transparent,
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
                _NavIcon(isActive: isActive, tab: tab, badgeCount: badgeCount),
                // Only the active tab carries its label; the pill behind it
                // supplies the background, and the label arrives a beat after
                // the pill starts moving.
                if (isActive) _NavLabel(text: tab.label),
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
      tween: Tween(
        begin: 1.0,
        end: 1.3,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.3,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.elasticOut)),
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

    // A soft outer glow around the active icon so it pops against the dark
    // pill instead of reading flat against the glass.
    final child = widget.isActive
        ? Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.terracotta.withValues(alpha: 0.35),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: popping,
          )
        : popping;

    // Only the bag carries a count. It lays its icon out in a square slot wide
    // enough for the badge to sit on the icon's top-right corner, fully
    // outside the glyph, while the label keeps the pill from widening. The
    // other tabs keep a tight slot so their labels stay compact.
    if (widget.tab.index != 3) {
      return Semantics(label: widget.tab.label, child: child);
    }

    return Semantics(
      label: widget.tab.label,
      child: SizedBox.square(
        dimension: _iconSlot,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            child,
            // The badge is the shared cart, not a fixed demo number, and an
            // empty bag shows no badge at all.
            if (widget.badgeCount > 0) _NavBadge(count: widget.badgeCount),
          ],
        ),
      ),
    );
  }
}

/// The active tab's label, arriving a beat after the pill has set off toward
/// it: it fades up and slides the gap open from the icon's side.
///
/// The label always occupies its full laid-out width, so the pill is measured
/// against the same box whether or not the fade has played.
class _NavLabel extends StatefulWidget {
  final String text;

  const _NavLabel({required this.text});

  @override
  State<_NavLabel> createState() => _NavLabelState();
}

class _NavLabelState extends State<_NavLabel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  /// Set once the reveal has been considered, so a later dependency change
  /// never restarts it.
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!AppMotion.isReduced(context)) _controller.forward();
  }

  @override
  void didUpdateWidget(_NavLabel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Replay on every new tab, so a label crossing the bar is acknowledged.
    if (widget.text != oldWidget.text && !AppMotion.isReduced(context)) {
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
    final enter = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.enterDecelerate,
    );

    return FadeTransition(
      opacity: enter,
      child: AnimatedBuilder(
        animation: enter,
        builder: (context, child) => Transform.translate(
          offset: Offset(-8 * (1 - enter.value), 0),
          child: child,
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: _gap),
          child: Text(
            widget.text,
            maxLines: 1,
            softWrap: false,
            style: AppTextStyles.navLabel,
          ),
        ),
      ),
    );
  }
}

/// The top-down highlight painted inside the active pill.
///
/// Nothing more than a gradient, but it is what makes the dark slab read as
/// glass catching the light instead of a flat black rectangle.
class _PillSheen extends StatefulWidget {
  const _PillSheen();

  @override
  State<_PillSheen> createState() => _PillSheenState();
}

class _PillSheenState extends State<_PillSheen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = Curves.easeInOutSine.transform(_controller.value);
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-1 + t * 2, -1),
                end: Alignment(1 - t * 2, 0.55),
                colors: const [
                  Color(0x00FFFFFF),
                  Color(0x26FFFFFF),
                  Color(0x00FFFFFF),
                ],
              ),
            ),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
  }
}

/// The terracotta beacon riding the top edge above the active tab.
///
/// It springs in as the pill arrives, so the eye finds the new tab a moment
/// before the label has finished fading up.
class _NavBeacon extends StatefulWidget {
  const _NavBeacon({super.key});

  @override
  State<_NavBeacon> createState() => _NavBeaconState();
}

class _NavBeaconState extends State<_NavBeacon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  /// Set once the reveal has been considered, so a later dependency change
  /// never restarts it.
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!AppMotion.isReduced(context)) _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enter = CurvedAnimation(parent: _controller, curve: AppMotion.spring);

    return AnimatedBuilder(
      animation: enter,
      builder: (context, _) {
        return Opacity(
          opacity: enter.value.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: enter.value.clamp(0.0, 1.2),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.terracotta,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.terracotta.withValues(alpha: 0.55),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The halo of warmth behind the active tab.
///
/// It is positioned exactly like the pill, so it follows it from tab to tab,
/// and it breathes on a slow loop so the bar is never quite static. A glass bar
/// with a single dark slab on it tends to read flat; this is what gives the
/// selection depth.
class _NavAura extends StatefulWidget {
  /// The active item's box, in the bar's own coordinate space. The aura is
  /// positioned exactly like the pill, so it tracks it from tab to tab.
  final Rect box;

  const _NavAura({required this.box});

  @override
  State<_NavAura> createState() => _NavAuraState();
}

class _NavAuraState extends State<_NavAura>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );

  bool _breathing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_breathing) return;
    _breathing = true;
    if (AppMotion.isReduced(context)) {
      _controller.value = 0.5;
      return;
    }
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      duration: _pillDuration,
      curve: _pillCurve,
      left: widget.box.left - 12,
      width: widget.box.width + 24,
      top: widget.box.top - 5,
      height: widget.box.height + 10,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = Curves.easeInOutSine.transform(_controller.value);
            return Opacity(
              opacity: 0.5 + 0.5 * t,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    (widget.box.height + 10) / 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.terracotta.withValues(alpha: 0.35),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                    BoxShadow(
                      color: AppColors.ink.withValues(alpha: 0.22),
                      blurRadius: 14,
                    ),
                  ],
                ),
                child: const SizedBox.expand(),
              ),
            );
          },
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

  late final AnimationController _breathController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(reverse: true);

  late final Animation<double> _scale = CurvedAnimation(
    parent: _controller,
    curve: Curves.elasticOut,
  );

  late final Animation<double> _breath = Tween<double>(
    begin: 1.0,
    end: 1.08,
  ).animate(
    CurvedAnimation(parent: _breathController, curve: Curves.easeInOutSine),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
    if (widget.count > 0) _breathController.forward();
  }

  @override
  void didUpdateWidget(_NavBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count != oldWidget.count) {
      _controller.forward(from: 0);
      if (widget.count > 0) {
        _breathController.forward(from: 0);
      } else {
        _breathController.stop(canceled: true);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _breathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: -4,
      top: -4,
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedBuilder(
          animation: _breath,
          builder: (context, child) {
            final breathe = widget.count > 0 ? _breath.value : 1.0;
            return Transform.scale(
              scale: breathe,
              child: child,
            );
          },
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
  late final Animation<Offset> _slide =
      Tween<Offset>(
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
      child: SlideTransition(
        position: _slide,
        // An inactive tab mutes every ticker beneath it: the drifting rail on
        // the home screen (and the ambient loops on its imagery) stop costing
        // frames while another tab is showing, and resume where they left off
        // on return. The fade above runs off this state's own ticker, which
        // the mode does not reach, so tab entrances are unaffected.
        child: TickerMode(enabled: widget.isActive, child: widget.child),
      ),
    );
  }
}
