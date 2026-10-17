import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../providers/product_provider.dart';
import '../../providers/cms_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../main_navigation_screen.dart';
import '../../widgets/common/app_loading_line.dart';

/// Splash screen for Almina Clothing.
///
/// A doorway-shaped arch opens in the centre on a linen page and grows to fill
/// the screen, revealing the collection photograph, as the ALMINA wordmark
/// settles in with animated letter spacing.
///
/// The animation, the data preloading and the hand-off to the tab shell are
/// unchanged — nothing here gates or persists anything.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _archGrowth;
  late Animation<double> _wordmarkFade;
  late Animation<double> _wordmarkTracking;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    // The arch grows from a small doorway to the full screen.
    _archGrowth = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInOutCubic,
    );

    // The wordmark settles late, once the arch has opened out.
    _wordmarkFade = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.45, 1, curve: Curves.easeOut),
    );
    _wordmarkTracking = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.45, 1, curve: Curves.easeOutCubic),
    );

    _animController.forward();

    // Kick off the preloads after the first frame. Calling them straight from
    // initState notifies listeners while the tree is still building, which
    // trips Flutter's "setState() called during build" assertion.
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrapAppData());
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _bootstrapAppData() async {
    // Pre-fetch critical products and CMS data concurrently in the background
    final start = DateTime.now();
    try {
      await Future.wait([
        Provider.of<ProductProvider>(context, listen: false).loadProducts(),
        Provider.of<CmsProvider>(context, listen: false).loadCmsData(),
        Provider.of<CartProvider>(context, listen: false).fetchCart(),
        Provider.of<WishlistProvider>(context, listen: false).fetchWishlist(),
      ]);
    } catch (_) {
      // Gracefully continue even if network is delayed
    }

    final elapsed = DateTime.now().difference(start).inMilliseconds;
    // Guarantee minimal splash duration of 1800ms for smooth luxury brand impression
    if (elapsed < 1800) {
      await Future.delayed(Duration(milliseconds: 1800 - elapsed));
    }

    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, animation, secondaryAnimation) =>
              const MainNavigationScreen(),
          transitionsBuilder: (_, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    }
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.sizeOf(context);
    final startWidth = media.width * 0.42;
    final startHeight = media.height * 0.34;

    return Scaffold(
      backgroundColor: AppColors.linen,
      body: AnimatedBuilder(
        animation: _animController,
        builder: (context, _) {
          final t = _archGrowth.value;

          final width = _lerp(startWidth, media.width, t);
          final height = _lerp(startHeight, media.height, t);
          // A doorway dome that relaxes into a vault as it fills.
          final radius = _lerp(
            startWidth / 2,
            (media.width < media.height ? media.width : media.height) * 0.34,
            t,
          );

          return Stack(
            children: [
              Center(
                child: SizedBox(
                  width: width,
                  height: height,
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(radius),
                    ),
                    child: _buildArchContent(),
                  ),
                ),
              ),
              // A soft halo behind the arch so it never reads as a flat cutout
              // against the linen page, especially as it grows toward full size.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.ink.withValues(alpha: 0.08),
                        blurRadius: 40 * t,
                        spreadRadius: 4 * t,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildArchContent() {
    return Stack(
      fit: StackFit.expand,
      children: [
        // The collection photograph — read from the bundle, so the first frame
        // of the app never waits on a fetch or shows an empty arch when one
        // stalls.
        Image.asset(
          AppAssets.heroBanner,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) =>
              Container(color: AppColors.ink),
        ),

        // Scrim so the wordmark stays legible over any frame of the photo
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.45, 1],
              colors: [
                AppColors.ink.withValues(alpha: 0.12),
                AppColors.ink.withValues(alpha: 0.20),
                AppColors.ink.withValues(alpha: 0.72),
              ],
            ),
          ),
        ),

        // The ALMINA wordmark, tracking in as the arch opens
        Center(
          child: FadeTransition(
            opacity: _wordmarkFade,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'ALMINA',
                  textAlign: TextAlign.center,
                  style: AppTypography.displayLarge.copyWith(
                    color: AppColors.textLight,
                    fontSize: 34,
                    letterSpacing: _lerp(18, 5, _wordmarkTracking.value),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Opacity(
                  opacity: _wordmarkFade.value,
                  child: Text(
                    'CLOTHING',
                    style: AppTypography.overline.copyWith(
                      color: AppColors.textLight,
                      fontSize: 9,
                      letterSpacing: _lerp(9, 3, _wordmarkTracking.value),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Loading line and tagline, anchored to the foot of the arch
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: AppSpacing.xl,
              // Hold the line clear of the arch's rounded shoulders.
              left: AppSpacing.xl,
              right: AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 90,
                  height: 2,
                  child: AppLoadingLine(color: AppColors.terracottaOnInk),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'CUT WITH INTENTION',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textLight.withValues(alpha: 0.75),
                    fontSize: 9,
                    letterSpacing: 2.0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
