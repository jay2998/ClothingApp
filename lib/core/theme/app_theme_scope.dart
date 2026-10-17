import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

/// Resolves [AppColors.isDark] for the theme that is actually on screen.
///
/// Mounted as the outermost widget of `MaterialApp.builder`, it builds *above*
/// every route, dialog and sheet — so by the time any of them read an
/// `AppColors` token or an `AppTextStyles` getter, the flag already answers
/// "is this the dark theme?". It also keeps the status-bar icons legible: dark
/// glyphs over the warm canvas, cream glyphs over the charcoal one.
class AppThemeScope extends StatelessWidget {
  const AppThemeScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (AppColors.isDark != dark) {
      AppColors.isDark = dark;
      SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          // Dark glyphs read on the light canvas; light glyphs on the dark one.
          statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
          // iOS reports the opposite convention.
          statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        ),
      );
    }
    return child;
  }
}
