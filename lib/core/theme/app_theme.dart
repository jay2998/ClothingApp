import 'package:flutter/material.dart';

import '../constants/app_motion.dart';
import '../../widgets/common/nav_bar_clearance.dart';
import 'app_colors.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

/// The app's light and dark [ThemeData].
///
/// Light stays on the warm paper palette; dark moves to a charcoal canvas with
/// cream text and a forest accent lightened for contrast. Both share the same
/// type scale, shape language and motion, so only the colours change.
class AppTheme {
  const AppTheme._();

  // ---------------------------------------------------------------------------
  // Type
  // ---------------------------------------------------------------------------

  /// The light text theme, on the warm palette.
  static TextTheme _lightTextTheme() {
    return TextTheme(
      displayLarge: AppTextStyles.displayLarge,
      displayMedium: AppTextStyles.displayMedium,
      displaySmall: AppTextStyles.displaySmall,
      headlineLarge: AppTextStyles.titleLarge,
      headlineMedium: AppTextStyles.titleMedium,
      headlineSmall: AppTextStyles.titleSmall,
      titleLarge: AppTextStyles.titleLarge,
      titleMedium: AppTextStyles.titleMedium,
      titleSmall: AppTextStyles.titleSmall,
      bodyLarge: AppTextStyles.bodyLarge,
      bodyMedium: AppTextStyles.bodyMedium,
      bodySmall: AppTextStyles.bodySmall,
      labelLarge: AppTextStyles.button,
      labelMedium: AppTextStyles.buttonSmall,
      labelSmall: AppTextStyles.badge,
    );
  }

  /// The dark text theme — the light scale re-inked in cream.
  static TextTheme _darkTextTheme() {
    return _lightTextTheme().apply(
      bodyColor: AppColors.nightText,
      displayColor: AppColors.nightText,
    );
  }

  // ---------------------------------------------------------------------------
  // Motion — one fade + slide transition across every platform
  // ---------------------------------------------------------------------------

  static const PageTransitionsTheme _pageTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: FadeSlidePageTransitionsBuilder(),
      TargetPlatform.iOS: FadeSlidePageTransitionsBuilder(),
      TargetPlatform.macOS: FadeSlidePageTransitionsBuilder(),
      TargetPlatform.windows: FadeSlidePageTransitionsBuilder(),
      TargetPlatform.linux: FadeSlidePageTransitionsBuilder(),
    },
  );

  // ---------------------------------------------------------------------------
  // Light
  // ---------------------------------------------------------------------------

  static ThemeData light(BuildContext context) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.linen,
      primaryColor: AppColors.ink,
      colorScheme: const ColorScheme.light(
        primary: AppColors.ink,
        onPrimary: AppColors.paper,
        primaryContainer: AppColors.paperDeep,
        onPrimaryContainer: AppColors.ink,
        secondary: AppColors.terracotta,
        onSecondary: AppColors.paper,
        secondaryContainer: AppColors.tileRose,
        onSecondaryContainer: AppColors.ink,
        tertiary: AppColors.saffron,
        onTertiary: AppColors.ink,
        surface: AppColors.paper,
        onSurface: AppColors.ink,
        onSurfaceVariant: AppColors.textSecondary,
        surfaceTint: Colors.transparent,
        error: AppColors.error,
        onError: AppColors.paper,
        errorContainer: AppColors.errorBg,
        onErrorContainer: AppColors.error,
        outline: AppColors.line,
        outlineVariant: AppColors.lineSoft,
        shadow: AppColors.shadow,
        scrim: AppColors.scrim,
        inverseSurface: AppColors.ink,
        onInverseSurface: AppColors.paper,
        inversePrimary: AppColors.terracottaOnInk,
      ),
      textTheme: _lightTextTheme(),
      primaryTextTheme: TextTheme(
        displayLarge: AppTextStyles.displayLarge,
        displayMedium: AppTextStyles.displayMedium,
        titleLarge: AppTextStyles.titleLarge,
        titleMedium: AppTextStyles.titleMedium,
        bodyLarge: AppTextStyles.bodyLarge,
        bodyMedium: AppTextStyles.bodyMedium,
      ),

      // App bar
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: AppTextStyles.titleMedium,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),

      // Buttons — ink pills at 56px with paper labels
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.ink,
          foregroundColor: AppColors.paper,
          disabledBackgroundColor: AppColors.paperSunken,
          disabledForegroundColor: AppColors.textDisabled,
          elevation: 0,
          minimumSize: const Size(0, 56),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.pillRadius,
          ),
          textStyle: AppTextStyles.button.copyWith(color: AppColors.paper),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          backgroundColor: Colors.transparent,
          disabledForegroundColor: AppColors.textDisabled,
          minimumSize: const Size(0, 56),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          side: const BorderSide(color: AppColors.ink, width: 1),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.pillRadius,
          ),
          textStyle: AppTextStyles.button.copyWith(color: AppColors.ink),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.terracotta,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.pillRadius,
          ),
          textStyle: AppTextStyles.button.copyWith(
            color: AppColors.terracotta,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.ink,
          highlightColor: AppColors.paperDeep,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.ink,
        foregroundColor: AppColors.paper,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.pillRadius),
      ),

      // Inputs — paper fill, line border, terracotta focus
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.paper,
        hintStyle: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.textMuted,
        ),
        labelStyle: AppTextStyles.bodyMedium,
        floatingLabelStyle: AppTextStyles.caption.copyWith(
          color: AppColors.terracotta,
        ),
        helperStyle: AppTextStyles.caption,
        errorStyle: AppTextStyles.caption.copyWith(color: AppColors.error),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: _inputBorder(AppColors.line),
        enabledBorder: _inputBorder(AppColors.line),
        focusedBorder: _inputBorder(AppColors.terracotta, width: 1.4),
        errorBorder: _inputBorder(AppColors.error),
        focusedErrorBorder: _inputBorder(AppColors.error, width: 1.4),
        disabledBorder: _inputBorder(AppColors.lineSoft),
      ),

      // Chips
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.paper,
        selectedColor: AppColors.ink,
        disabledColor: AppColors.paperDeep,
        side: const BorderSide(color: AppColors.line, width: 1),
        labelStyle: AppTextStyles.buttonSmall,
        secondaryLabelStyle: AppTextStyles.buttonSmall.copyWith(
          color: AppColors.paper,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillRadius),
      ),

      // Surfaces: sheet, dialog, snackbar
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: AppColors.paper,
        modalBarrierColor: AppColors.scrim,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: true,
        dragHandleColor: AppColors.lineStrong,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.card),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: AppTextStyles.titleMedium,
        contentTextStyle: AppTextStyles.bodyMedium,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
      ),
      snackBarTheme: SnackBarThemeData(
        // Ink fill, paper text, terracotta action.
        backgroundColor: AppColors.ink,
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.paper,
        ),
        actionTextColor: AppColors.terracottaOnInk,
        disabledActionTextColor: AppColors.textMuted,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        // Clears the floating bottom nav bar, from the same source the scroll
        // padding uses.
        insetPadding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md + NavBarClearance.inset(context),
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillRadius),
      ),

      // Structure
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(color: AppColors.textPrimary, size: 24),

      // Motion
      pageTransitionsTheme: _pageTransitions,
    );
  }

  // ---------------------------------------------------------------------------
  // Dark
  // ---------------------------------------------------------------------------

  static ThemeData dark(BuildContext context) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.night,
      primaryColor: AppColors.forestLight,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.forestLight,
        onPrimary: AppColors.night,
        primaryContainer: AppColors.forestContainer,
        onPrimaryContainer: AppColors.forestOnNight,
        secondary: AppColors.forest,
        onSecondary: AppColors.nightText,
        secondaryContainer: AppColors.forestContainer,
        onSecondaryContainer: AppColors.forestOnNight,
        tertiary: AppColors.saffron,
        onTertiary: AppColors.night,
        surface: AppColors.nightSurface,
        onSurface: AppColors.nightText,
        onSurfaceVariant: AppColors.nightTextSecondary,
        surfaceTint: Colors.transparent,
        error: AppColors.terracottaOnInk,
        onError: AppColors.night,
        errorContainer: AppColors.nightSurfaceAlt,
        onErrorContainer: AppColors.terracottaOnInk,
        outline: AppColors.nightLine,
        outlineVariant: AppColors.nightLineSoft,
        shadow: Colors.black,
        scrim: AppColors.scrim,
        inverseSurface: AppColors.nightText,
        onInverseSurface: AppColors.night,
        inversePrimary: AppColors.forest,
      ),
      textTheme: _darkTextTheme(),
      primaryTextTheme: _darkTextTheme(),

      // App bar
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.nightSurface,
        foregroundColor: AppColors.nightText,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: AppTextStyles.titleMedium.copyWith(
          color: AppColors.nightText,
        ),
        iconTheme: const IconThemeData(color: AppColors.nightText),
      ),

      // Buttons — forest pills at 56px with charcoal labels
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.forestLight,
          foregroundColor: AppColors.night,
          disabledBackgroundColor: AppColors.nightSurfaceAlt,
          disabledForegroundColor: AppColors.nightTextDisabled,
          elevation: 0,
          minimumSize: const Size(0, 56),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.pillRadius,
          ),
          textStyle: AppTextStyles.button.copyWith(color: AppColors.night),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.forestLight,
          backgroundColor: Colors.transparent,
          disabledForegroundColor: AppColors.nightTextDisabled,
          minimumSize: const Size(0, 56),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          side: const BorderSide(color: AppColors.forestLight, width: 1),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.pillRadius,
          ),
          textStyle: AppTextStyles.button.copyWith(
            color: AppColors.forestLight,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.forestOnNight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.pillRadius,
          ),
          textStyle: AppTextStyles.button.copyWith(
            color: AppColors.forestOnNight,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.nightText,
          highlightColor: AppColors.nightSurfaceAlt,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.forestLight,
        foregroundColor: AppColors.night,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.pillRadius),
      ),

      // Inputs — charcoal fill, night hairline, forest focus
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.nightSurface,
        hintStyle: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.nightTextMuted,
        ),
        labelStyle: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.nightTextSecondary,
        ),
        floatingLabelStyle: AppTextStyles.caption.copyWith(
          color: AppColors.forestLight,
        ),
        helperStyle: AppTextStyles.caption.copyWith(
          color: AppColors.nightTextMuted,
        ),
        errorStyle: AppTextStyles.caption.copyWith(
          color: AppColors.terracottaOnInk,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: _inputBorder(AppColors.nightLine),
        enabledBorder: _inputBorder(AppColors.nightLine),
        focusedBorder: _inputBorder(AppColors.forestLight, width: 1.4),
        errorBorder: _inputBorder(AppColors.terracottaOnInk),
        focusedErrorBorder: _inputBorder(AppColors.terracottaOnInk, width: 1.4),
        disabledBorder: _inputBorder(AppColors.nightLineSoft),
      ),

      // Chips
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.nightSurface,
        selectedColor: AppColors.forestLight,
        disabledColor: AppColors.nightSurfaceAlt,
        side: const BorderSide(color: AppColors.nightLine, width: 1),
        labelStyle: AppTextStyles.buttonSmall.copyWith(
          color: AppColors.nightText,
        ),
        secondaryLabelStyle: AppTextStyles.buttonSmall.copyWith(
          color: AppColors.night,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillRadius),
      ),

      // Surfaces: sheet, dialog, snackbar
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.nightSurface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: AppColors.nightSurface,
        modalBarrierColor: AppColors.scrim,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: true,
        dragHandleColor: AppColors.nightLine,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.card),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.nightSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: AppTextStyles.titleMedium.copyWith(
          color: AppColors.nightText,
        ),
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.nightTextSecondary,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
      ),
      snackBarTheme: SnackBarThemeData(
        // Night fill, cream text, forest action.
        backgroundColor: AppColors.nightSurfaceAlt,
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.nightText,
        ),
        actionTextColor: AppColors.forestOnNight,
        disabledActionTextColor: AppColors.nightTextMuted,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        insetPadding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md + NavBarClearance.inset(context),
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillRadius),
      ),

      // Structure
      dividerTheme: const DividerThemeData(
        color: AppColors.nightLine,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(color: AppColors.nightText, size: 24),

      // Motion
      pageTransitionsTheme: _pageTransitions,
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: AppRadius.medium,
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
