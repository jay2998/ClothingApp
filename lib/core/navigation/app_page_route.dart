import 'package:flutter/material.dart';

import '../constants/app_motion.dart';

/// A page route that uses the app's shared fade + slide transition instead of
/// the platform default, so every screen push reads as part of one system.
///
/// Reduced motion is honoured: the route cross-fades without the upward slide.
class AppPageRoute<T> extends MaterialPageRoute<T> {
  // ignore: use_super_parameters
  AppPageRoute({
    required WidgetBuilder builder,
    RouteSettings? settings,
    bool fullscreenDialog = false,
    bool maintainState = true,
  }) : super(
          builder: builder,
          settings: settings,
          fullscreenDialog: fullscreenDialog,
          maintainState: maintainState,
        );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppMotion.isReduced(context)) {
      return FadeTransition(opacity: animation, child: child);
    }

    final curved = CurvedAnimation(
      parent: animation,
      curve: AppMotion.enterDecelerate,
      reverseCurve: AppMotion.exit,
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, AppMotion.riseOffset),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
