import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_typography.dart';
import 'app_logo.dart';

/// The single app bar used across the app.
///
/// Carries the brand logo, a drawer trigger or back button, and — on the tabs
/// that ask for it — a search action. The wishlist and bag deliberately live in
/// the bottom navigation only, so they are not repeated here.
///
/// Use [AlminaSliverAppBar] where the bar has to live inside a `slivers` list.
class AlminaAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? titleText;
  final bool showLogo;
  final bool showDrawerButton;
  final bool showBackButton;

  /// Show a search action on the right.
  final bool showSearchButton;

  /// Invoked by the search action. Required when [showSearchButton] is true.
  final VoidCallback? onSearch;

  final List<Widget>? extraActions;

  /// Overrides the default back/menu glyph (e.g. a close button).
  final IconData? leadingIcon;

  /// Overrides the default `Navigator.pop` on the back button.
  final VoidCallback? onBack;

  /// Drives the 1px hairline under the bar. The line is transparent at rest
  /// and fades in once this reads true — see [ScrollUnderDetector].
  final ValueListenable<bool>? scrollUnder;

  const AlminaAppBar({
    super.key,
    this.titleText,
    this.showLogo = true,
    this.showDrawerButton = false,
    this.showBackButton = false,
    this.showSearchButton = false,
    this.onSearch,
    this.extraActions,
    this.leadingIcon,
    this.onBack,
    this.scrollUnder,
  });

  @override
  Size get preferredSize =>
      const Size.fromHeight(kToolbarHeight + AppBarHairline.height);

  @override
  Widget build(BuildContext context) {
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
      leading: leadingWidget,
      title: buildTitle(showLogo: showLogo, titleText: titleText),
      actions: buildActions(
        showSearch: showSearchButton,
        onSearch: onSearch,
        extraActions: extraActions,
      ),
      bottom: AppBarHairline.bar(scrollUnder: scrollUnder),
    );
  }
}

/// Sliver variant of [AlminaAppBar], for bars that live inside a `slivers`
/// list. Shares the same chrome, search action and hairline.
class AlminaSliverAppBar extends StatelessWidget {
  final String? titleText;
  final bool showLogo;
  final bool showDrawerButton;
  final bool showSearchButton;
  final VoidCallback? onSearch;
  final List<Widget>? extraActions;
  final bool pinned;
  final bool floating;
  final ValueListenable<bool>? scrollUnder;

  const AlminaSliverAppBar({
    super.key,
    this.titleText,
    this.showLogo = true,
    this.showDrawerButton = false,
    this.showSearchButton = false,
    this.onSearch,
    this.extraActions,
    this.pinned = true,
    this.floating = false,
    this.scrollUnder,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: pinned,
      floating: floating,
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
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
        showSearch: showSearchButton,
        onSearch: onSearch,
        extraActions: extraActions,
      ),
      bottom: AppBarHairline.bar(scrollUnder: scrollUnder),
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

/// The right-hand actions. The header only ever shows a search button (plus any
/// caller-supplied extras) — the wishlist and bag live in the bottom nav.
List<Widget> buildActions({
  bool showSearch = false,
  VoidCallback? onSearch,
  List<Widget>? extraActions,
}) {
  return [
    ...?extraActions,
    if (showSearch)
      Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Center(
          child: AppBarIconButton(
            onTap: onSearch ?? () {},
            semanticLabel: 'Search',
            icon: Icons.search_rounded,
          ),
        ),
      ),
  ];
}

/// The 1px rule under the header.
///
/// Transparent at rest and fading in only once the screen's content has
/// scrolled, so an idle page still reads as one continuous surface.
class AppBarHairline extends StatelessWidget {
  /// Height of the rule. Reserved whether or not the rule is showing, so the
  /// bar never changes height as the line fades.
  static const double height = 1;

  final ValueListenable<bool>? scrollUnder;

  const AppBarHairline({super.key, this.scrollUnder});

  /// The [PreferredSizeWidget] the app bars drop into their `bottom` slot.
  static PreferredSize bar({ValueListenable<bool>? scrollUnder}) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(height),
      child: AppBarHairline(scrollUnder: scrollUnder),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (scrollUnder == null) return const SizedBox(height: height);

    return ValueListenableBuilder<bool>(
      valueListenable: scrollUnder!,
      builder: (context, scrolled, child) => AnimatedOpacity(
        opacity: scrolled ? 1 : 0,
        duration: AppMotion.fast,
        curve: AppMotion.enter,
        child: child,
      ),
      child: Container(height: height, color: AppColors.border),
    );
  }
}

/// A [Scaffold] whose app bar hairline reacts to the page's scroll.
///
/// Owns the [ValueNotifier] that drives [AppBarHairline], so tab screens can
/// opt in without becoming stateful. The scrollable in [body] is wrapped in a
/// [ScrollUnderDetector] automatically; the same notifier is handed to the
/// [appBar] builder so the bar and the content share one signal.
class ScrollUnderScaffold extends StatefulWidget {
  final Key? scaffoldKey;
  final Color? backgroundColor;
  final Widget? drawer;
  final Widget? bottomNavigationBar;
  final PreferredSizeWidget Function(ValueNotifier<bool> scrollUnder) appBar;
  final Widget body;

  const ScrollUnderScaffold({
    super.key,
    required this.appBar,
    required this.body,
    this.scaffoldKey,
    this.backgroundColor,
    this.drawer,
    this.bottomNavigationBar,
  });

  @override
  State<ScrollUnderScaffold> createState() => _ScrollUnderScaffoldState();
}

class _ScrollUnderScaffoldState extends State<ScrollUnderScaffold> {
  final ValueNotifier<bool> _scrollUnder = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _scrollUnder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: widget.scaffoldKey,
      backgroundColor: widget.backgroundColor,
      drawer: widget.drawer,
      appBar: widget.appBar(_scrollUnder),
      bottomNavigationBar: widget.bottomNavigationBar,
      body: ScrollUnderDetector(notifier: _scrollUnder, child: widget.body),
    );
  }
}

/// Feeds the header hairline from a screen's own scroll.
///
/// Wrap the screen's scrollable with this and hand the same [notifier] to the
/// app bar's `scrollUnder`. The notifier reads true once the content has left
/// the top, and false again at rest. Only the page's outermost vertical scroll
/// counts, so a horizontal carousel inside the page never flickers the line.
class ScrollUnderDetector extends StatelessWidget {
  final ValueNotifier<bool> notifier;
  final Widget child;

  const ScrollUnderDetector({
    super.key,
    required this.notifier,
    required this.child,
  });

  /// Offset past which the content counts as scrolled.
  static const double _threshold = 0.5;

  bool _onNotification(ScrollNotification notification) {
    if (notification.depth != 0 ||
        notification.metrics.axis != Axis.vertical) {
      return false;
    }
    final scrolled = notification.metrics.pixels > _threshold;
    if (notifier.value != scrolled) notifier.value = scrolled;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _onNotification,
      child: child,
    );
  }
}

/// Soft circular icon button used for the menu, back and search slots.
/// Keeps a 48x48 tap target around a 38px visual.
class AppBarIconButton extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;

  /// Icon size. Menu and search both use the default.
  final double iconSize;

  final String? semanticLabel;

  const AppBarIconButton({
    super.key,
    required this.onTap,
    required this.icon,
    this.iconSize = 19,
    this.semanticLabel,
  });

  /// Visual diameter of the soft circle.
  static const double _diameter = 38;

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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
