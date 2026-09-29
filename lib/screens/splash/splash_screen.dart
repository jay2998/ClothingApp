import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/constants/app_assets.dart';
import '../../providers/product_provider.dart';
import '../../providers/cms_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../main_navigation_screen.dart';

/// Luxury Splash Screen for ZeeScents - Solid Black Dark Mode
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInCubic,
    );

    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: Curves.easeOutCubic,
      ),
    );

    _animController.forward();
    _bootstrapAppData();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Central White Brand Logo & Tagline
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Brand Logo from assets tinted white
                    Image.asset(
                      AppAssets.logo,
                      width: 180,
                      height: 85,
                      fit: BoxFit.contain,
                      color: Colors.white,
                      errorBuilder: (context, error, stackTrace) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'VELOUR',
                            style: AppTypography.displayLarge.copyWith(
                              letterSpacing: 5,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'CONTEMPORARY CLOTHING',
                      style: AppTypography.badge.copyWith(
                        color: AppColors.accentGold,
                        letterSpacing: 3.5,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom subtle loading indicator & text
          Positioned(
            bottom: 44,
            left: 0,
            right: 0,
            child: Column(
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.8,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.accentGold.withValues(alpha: 0.8),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'EXCELLENCE IN EVERY DROP',
                  style: AppTypography.bodySmall.copyWith(
                    color: Colors.white54,
                    fontSize: 9,
                    letterSpacing: 2.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
