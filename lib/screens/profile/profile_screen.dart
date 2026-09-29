import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';
import '../orders/orders_screen.dart';
import '../info/about_screen.dart';
import '../info/contact_screen.dart';
import '../../widgets/common/zeescents_app_bar.dart';
import '../../widgets/navigation/app_drawer.dart';

class ProfileScreen extends StatelessWidget {
  final Function(int)? onNavigateTab;

  const ProfileScreen({super.key, this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: AppDrawer(onNavigateTab: onNavigateTab),
      appBar: ZeeScentsAppBar(
        showLogo: true,
        showDrawerButton: true,
        onNavigateTab: onNavigateTab,
      ),
      body: RefreshIndicator(
        color: AppColors.accentGold,
        backgroundColor: Colors.white,
        onRefresh: () async {
          if (auth.isAuthenticated) {
            await auth.fetchProfile();
          }
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              // User Header or Sign-in Prompt
              if (auth.isAuthenticated && user != null) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: AppColors.primary,
                        child: Text(
                          user.firstName.isNotEmpty ? user.firstName[0].toUpperCase() : 'V',
                          style: AppTypography.headingLarge.copyWith(color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.fullName, style: AppTypography.headingSmall),
                            const SizedBox(height: 2),
                            Text(user.email, style: AppTypography.bodySmall),
                            if (user.phone != null && user.phone!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(user.phone!, style: AppTypography.bodySmall),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    children: [
                      Text('Welcome to Velour', style: AppTypography.headingSmall),
                      const SizedBox(height: 6),
                      Text(
                        'Sign in to track orders, save your favourite clothing pieces, and enjoy personalized shopping.',
                        style: AppTypography.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                        ),
                        child: const Text('Sign In or Register', style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 28),

              // Navigation Links Group
              _menuGroup(
                title: 'Account Activities',
                items: [
                  _menuItem(
                    icon: Icons.receipt_long_outlined,
                    title: 'Order History',
                    subtitle: 'Track deliveries and view order receipts',
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const OrdersScreen()));
                    },
                  ),
                ],
              ),

              const SizedBox(height: 20),

              _menuGroup(
                title: 'Velour Studio & Support',
                items: [
                  _menuItem(
                    icon: Icons.auto_awesome_outlined,
                    title: 'Our Story & Philosophy',
                    subtitle: 'Learn about our timeless cuts and sustainable craftsmanship',
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen()));
                    },
                  ),
                  _menuItem(
                    icon: Icons.support_agent_outlined,
                    title: 'Customer Care & Contact',
                    subtitle: 'Reach out regarding sizes, styling, or orders',
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ContactScreen()));
                    },
                  ),
                ],
              ),

              if (auth.isAuthenticated) ...[
                const SizedBox(height: 32),
                OutlinedButton.icon(
                  onPressed: () {
                    auth.logout();
                  },
                  icon: const Icon(Icons.logout_rounded, size: 18, color: AppColors.error),
                  label: Text('Sign Out', style: AppTypography.button.copyWith(color: AppColors.error)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.error, width: 1),
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                ),
              ],

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuGroup({required String title, required List<Widget> items}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: AppTypography.badge.copyWith(color: AppColors.textMuted, letterSpacing: 0.8),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary, size: 22),
      title: Text(title, style: AppTypography.headingSmall.copyWith(fontSize: 14)),
      subtitle: Text(subtitle, style: AppTypography.bodySmall),
      trailing: const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textMuted),
      onTap: onTap,
    );
  }
}
