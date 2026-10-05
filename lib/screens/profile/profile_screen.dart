import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/common/stitch_divider.dart';
import '../auth/login_screen.dart';
import '../orders/orders_screen.dart';
import '../info/about_screen.dart';
import '../info/contact_screen.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/almino_app_bar.dart';
import '../../widgets/common/nav_bar_clearance.dart';
import '../../widgets/navigation/app_drawer.dart';

class ProfileScreen extends StatelessWidget {
  final Function(int)? onNavigateTab;

  /// Lets the host observe this screen's drawer so it can layer its floating
  /// nav bar behind it. Only the visible tab should pass a key.
  final GlobalKey<ScaffoldState>? scaffoldKey;

  const ProfileScreen({super.key, this.onNavigateTab, this.scaffoldKey});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: AppColors.surface,
      drawer: AppDrawer(onNavigateTab: onNavigateTab),
      appBar: AlminaAppBar(
        showLogo: true,
        showDrawerButton: true,
        onNavigateTab: onNavigateTab,
      ),
      body: RefreshIndicator(
        color: AppColors.terracotta,
        backgroundColor: AppColors.surface,
        onRefresh: () async {
          if (auth.isAuthenticated) {
            await auth.fetchProfile();
          }
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.lg + NavBarClearance.of(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (auth.isAuthenticated && user != null)
                _buildAvatarHeader(user)
              else
                _buildSignInPrompt(context),

              const SizedBox(height: AppSpacing.lg),

              // Quick tiles
              _buildQuickTiles(context),

              const SizedBox(height: AppSpacing.lg),
              const StitchDivider(),
              const SizedBox(height: AppSpacing.lg),

              _buildGroup(
                'Account',
                [
                  _SettingsRow(
                    icon: Icons.receipt_long_outlined,
                    title: 'Order history',
                    subtitle: 'Track deliveries and view receipts',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const OrdersScreen()),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),
              const StitchDivider(),
              const SizedBox(height: AppSpacing.lg),

              _buildGroup(
                'The brand',
                [
                  _SettingsRow(
                    icon: Icons.checkroom_outlined,
                    title: 'Our story',
                    subtitle: 'Timeless cuts and responsible craftsmanship',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AboutScreen()),
                      );
                    },
                  ),
                  _SettingsRow(
                    icon: Icons.support_agent_outlined,
                    title: 'Customer care',
                    subtitle: 'Sizing, styling or order questions',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ContactScreen()),
                      );
                    },
                  ),
                ],
              ),

              if (auth.isAuthenticated) ...[
                const SizedBox(height: AppSpacing.lg),
                SecondaryButton(
                  text: 'Sign out',
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  textColor: AppColors.error,
                  borderColor: AppColors.error.withValues(alpha: 0.4),
                  onPressed: () => auth.logout(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Quick tiles
  // ---------------------------------------------------------------------------

  /// Three paper cards jumping to the places you visit most.
  Widget _buildQuickTiles(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final wishlist = Provider.of<WishlistProvider>(context, listen: false);

    return Row(
      children: [
        Expanded(
          child: _QuickTile(
            icon: Icons.receipt_long_outlined,
            label: 'Orders',
            count: null,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrdersScreen()),
              );
            },
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _QuickTile(
            icon: Icons.favorite_border_rounded,
            label: 'Wishlist',
            count: wishlist.itemCount,
            onTap: () => onNavigateTab?.call(2),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _QuickTile(
            icon: Icons.shopping_bag_outlined,
            label: 'Bag',
            count: cart.itemCount,
            onTap: () => onNavigateTab?.call(3),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Header
  // ---------------------------------------------------------------------------

  Widget _buildAvatarHeader(UserModel user) {
    final initial =
        user.firstName.isNotEmpty ? user.firstName[0].toUpperCase() : 'V';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: AppRadius.large,
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            height: 68,
            width: 68,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
              style: AppTypography.displaySmall.copyWith(
                color: AppColors.textLight,
                fontSize: 26,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'SIGNED IN AS',
                  style: AppTypography.overline.copyWith(
                    color: AppColors.accentGoldDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.fullName,
                  style: AppTypography.titleMedium.copyWith(fontSize: 18),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  style: AppTypography.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (user.phone != null && user.phone!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(user.phone!, style: AppTypography.caption),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignInPrompt(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: AppRadius.large,
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WELCOME TO ALMINA CLOTHING',
            style: AppTypography.overline.copyWith(
              color: AppColors.accentGoldDark,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Sign in to track orders, save your favourite pieces and check out faster.',
            style: AppTypography.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            text: 'Sign in or register',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Grouped rows
  // ---------------------------------------------------------------------------

  Widget _buildGroup(String title, List<Widget> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xs, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: AppTypography.overline.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.borderLight),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(children: rows),
        ),
      ],
    );
  }
}

/// A small paper card jumping to one part of the app.
class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int? count;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardRadius,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: AppRadius.cardRadius,
            border: Border.all(color: AppColors.lineSoft),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 18, color: AppColors.ink),
                  if (count != null && count! > 0) ...[
                    const SizedBox(width: 4),
                    Text(
                      '$count',
                      style: AppTypography.badge.copyWith(
                        color: AppColors.terracotta,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppTypography.caption.copyWith(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A settings row: icon, label + subtitle, chevron.
class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 19, color: AppColors.textPrimary),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: AppTypography.titleSmall.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
