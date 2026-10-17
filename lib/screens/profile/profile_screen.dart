import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_info.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/navigation/app_page_route.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../widgets/common/almino_app_bar.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/nav_bar_clearance.dart';
import '../../widgets/common/app_refresh_indicator.dart';
import '../../widgets/navigation/app_drawer.dart';
import '../auth/login_screen.dart';
import '../info/about_screen.dart';
import '../info/contact_screen.dart';
import '../orders/orders_screen.dart';
import 'edit_profile_screen.dart';
import 'profile_info_screen.dart';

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

    return ScrollUnderScaffold(
      scaffoldKey: scaffoldKey,
      backgroundColor: AppColors.linen,
      drawer: AppDrawer(onNavigateTab: onNavigateTab),
      appBar: (scrollUnder) => AlminaAppBar(
        showLogo: true,
        showDrawerButton: true,
        scrollUnder: scrollUnder,
      ),
      body: AppRefreshIndicator(
        color: AppColors.terracotta,
        backgroundColor: AppColors.linen,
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
                _buildAvatarHeader(context, user)
              else
                _buildSignInPrompt(context),

              const SizedBox(height: AppSpacing.lg),

              _buildQuickTiles(context),

              const SizedBox(height: AppSpacing.xl),

              // -----------------------------------------------------------------
              // Account
              // -----------------------------------------------------------------
              _buildGroup(
                'Account',
                [
                  _SettingsRow(
                    icon: Icons.receipt_long_outlined,
                    title: 'Order history',
                    subtitle: 'Track deliveries and view receipts',
                    onTap: () => _openOrders(context),
                  ),
                  _SettingsRow(
                    icon: Icons.location_on_outlined,
                    title: 'Addresses',
                    subtitle: 'Where we send your orders',
                    onTap: () => _openInfo(
                      context,
                      title: 'Addresses',
                      message:
                          'Save the places you ship to so checkout is a single tap.',
                      icon: Icons.location_on_outlined,
                    ),
                  ),
                  _SettingsRow(
                    icon: Icons.credit_card_outlined,
                    title: 'Payment methods',
                    subtitle: 'Cards and wallets kept on file',
                    onTap: () => _openInfo(
                      context,
                      title: 'Payment methods',
                      message:
                          'The cards and wallets you pay with will be kept here.',
                      icon: Icons.credit_card_outlined,
                    ),
                  ),
                  _SettingsRow(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notifications',
                    subtitle: 'Order updates and new arrivals',
                    onTap: () => _openInfo(
                      context,
                      title: 'Notifications',
                      message:
                          'Choose how we reach you about order updates and new arrivals.',
                      icon: Icons.notifications_none_rounded,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),

              // -----------------------------------------------------------------
              // Preferences
              // -----------------------------------------------------------------
              _buildGroup(
                'Preferences',
                [
                  _ToggleRow(
                    icon: Icons.dark_mode_outlined,
                    title: 'Dark mode',
                    subtitle: 'Shop in the evening palette',
                    value: Provider.of<SettingsProvider>(context).isDark,
                    onChanged: (value) => context
                        .read<SettingsProvider>()
                        .setDarkMode(value),
                  ),
                  _SettingsRow(
                    icon: Icons.translate_rounded,
                    title: 'Language',
                    subtitle: 'The language you shop in',
                    onTap: () => _openInfo(
                      context,
                      title: 'Language',
                      message: 'Pick the language you would like to shop in.',
                      icon: Icons.translate_rounded,
                    ),
                  ),
                  _SettingsRow(
                    icon: Icons.straighten_rounded,
                    title: 'Size profile',
                    subtitle: 'Measurements for a better fit',
                    onTap: () => _openInfo(
                      context,
                      title: 'Size profile',
                      message:
                          'Keep your measurements handy and we will suggest the right fit.',
                      icon: Icons.straighten_rounded,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),

              // -----------------------------------------------------------------
              // Support
              // -----------------------------------------------------------------
              _buildGroup(
                'Support',
                [
                  _SettingsRow(
                    icon: Icons.support_agent_outlined,
                    title: 'Customer care',
                    subtitle: 'Sizing, styling or order questions',
                    onTap: () {
                      Navigator.push(
                        context,
                        AppPageRoute(
                          builder: (_) => const ContactScreen(),
                        ),
                      );
                    },
                  ),
                  _SettingsRow(
                    icon: Icons.assignment_return_outlined,
                    title: 'Returns & exchanges',
                    subtitle: 'Start a return and follow it through',
                    onTap: () => _openInfo(
                      context,
                      title: 'Returns & exchanges',
                      message:
                          'Start a return or exchange here and follow it through to the end.',
                      icon: Icons.assignment_return_outlined,
                    ),
                  ),
                  _SettingsRow(
                    icon: Icons.help_outline_rounded,
                    title: 'FAQs',
                    subtitle: 'Answers to the questions we hear most',
                    onTap: () => _openInfo(
                      context,
                      title: 'FAQs',
                      message:
                          'Quick answers to the questions we hear most often.',
                      icon: Icons.help_outline_rounded,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.lg),

              // -----------------------------------------------------------------
              // The brand
              // -----------------------------------------------------------------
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
                        AppPageRoute(builder: (_) => const AboutScreen()),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.xl),

              if (auth.isAuthenticated) ...[
                Center(
                  child: TextButton.icon(
                    onPressed: () => _confirmSignOut(context),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('Sign out'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.sm),
              Center(
                child: Text(
                  AppInfo.versionLabel,
                  style: AppTypography.caption,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Navigation helpers
  // ---------------------------------------------------------------------------

  void _openOrders(BuildContext context) {
    Navigator.push(
      context,
      AppPageRoute(
        builder: (_) => OrdersScreen(
          onBrowseCollection: () {
            Navigator.pop(context);
            onNavigateTab?.call(1);
          },
        ),
      ),
    );
  }

  void _openInfo(
    BuildContext context, {
    required String title,
    required String message,
    IconData icon = Icons.info_outline_rounded,
  }) {
    Navigator.push(
      context,
      AppPageRoute(
        builder: (_) => ProfileInfoScreen(
          title: title,
          message: message,
          icon: icon,
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'You can sign back in any time to pick up where you left off.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await auth.logout();
    }
  }

  // ---------------------------------------------------------------------------
  // Quick tiles
  // ---------------------------------------------------------------------------

  /// Three paper cards jumping to the places you visit most, each carrying a
  /// live count.
  Widget _buildQuickTiles(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final wishlist = Provider.of<WishlistProvider>(context);
    final orders = Provider.of<OrderProvider>(context);

    return Row(
      children: [
        Expanded(
          child: _QuickTile(
            icon: Icons.receipt_long_outlined,
            label: 'Orders',
            count: orders.orders.length,
            onTap: () => _openOrders(context),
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

  Widget _buildAvatarHeader(BuildContext context, UserModel user) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: AppColors.lineSoft),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          _TappableAvatar(
            user: user,
            onTap: () {
              Navigator.push(
                context,
                AppPageRoute(
                  builder: (_) => const EditProfileScreen(),
                ),
              );
            },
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
                    color: AppColors.terracotta,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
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
        color: AppColors.paper,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: AppColors.lineSoft),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WELCOME TO ALMINA CLOTHING',
            style: AppTypography.overline.copyWith(
              color: AppColors.terracotta,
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
                AppPageRoute(builder: (_) => const LoginScreen()),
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
          padding: const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.xs),
          child: Text(
            title.toUpperCase(),
            style: AppTypography.overline.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Material(
          color: AppColors.paper,
          clipBehavior: Clip.antiAlias,
          elevation: 1,
          shadowColor: Colors.black.withValues(alpha: 0.06),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.cardRadius,
            side: BorderSide(color: AppColors.lineSoft),
          ),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: AppSpacing.lg,
                    color: AppColors.lineSoft,
                  ),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Avatar
// ---------------------------------------------------------------------------

/// The signed-in shopper's avatar, tappable to open the edit screen. A small
/// pencil badge makes the affordance legible.
class _TappableAvatar extends StatelessWidget {
  final UserModel user;
  final VoidCallback onTap;

  const _TappableAvatar({required this.user, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final initial =
        user.firstName.isNotEmpty ? user.firstName[0].toUpperCase() : 'V';

    return Semantics(
      button: true,
      label: 'Edit profile',
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 68,
                  width: 68,
                  decoration: const BoxDecoration(
                    color: AppColors.ink,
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
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    height: 24,
                    width: 24,
                    decoration: BoxDecoration(
                      color: AppColors.textLight,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.lineStrong),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.edit_rounded,
                      size: 13,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Rows
// ---------------------------------------------------------------------------

/// A quick-jump paper card with a [Icons]-sized mark, a label and a live count.
class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.label,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.paper,
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardRadius,
        side: BorderSide(color: AppColors.lineSoft),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.md,
            horizontal: AppSpacing.xs,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 24, color: AppColors.textPrimary),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                style: AppTypography.titleSmall.copyWith(fontSize: 14),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                '$count ${count == 1 ? 'item' : 'items'}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.terracotta,
                  fontWeight: FontWeight.w600,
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
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            _RowIcon(icon: icon),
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
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

/// A settings row whose trailing slot is a switch, for on/off preferences.
class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            _RowIcon(icon: icon),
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
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

/// The soft square that holds a row's icon.
class _RowIcon extends StatelessWidget {
  final IconData icon;

  const _RowIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      width: 38,
      decoration: BoxDecoration(
        color: AppColors.paperDeep,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 20, color: AppColors.textPrimary),
    );
  }
}


