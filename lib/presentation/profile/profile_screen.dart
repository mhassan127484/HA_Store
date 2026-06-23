import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../config/router/app_router.dart';
import '../../config/theme/app_colors.dart';
import '../../core/extensions/theme_extensions.dart';
import '../../presentation/admin/admin_dashboard_screen.dart' show isAdminEmail;
import '../../providers/wishlist_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistCount = ref.watch(wishlistProvider).length;
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName ?? 'Guest User';
    final email = user?.email ?? '';
    final initials = name.split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join().toUpperCase();

    final isAdmin = isAdminEmail(user?.email);
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              color: context.surfaceColor,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
              child: Column(
                children: [
                  // Avatar
                  user?.photoURL != null
                      ? CircleAvatar(backgroundImage: NetworkImage(user!.photoURL!), radius: 44)
                      : Container(
                          width: 88, height: 88,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [AppColors.accent, Color(0xFFCC5000)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(initials.isEmpty ? 'U' : initials,
                                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)),
                          ),
                        ),
                  const SizedBox(height: 14),
                  Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(email, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit Profile'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(140, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Stats
            Container(
              color: context.surfaceColor,
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  const _Stat(label: 'Orders', value: '0'),
                  const _Divider(),
                  _Stat(label: 'Wishlist', value: '$wishlistCount'),
                  const _Divider(),
                  const _Stat(label: 'Reviews', value: '0'),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Account section
            _Section(title: 'Account', items: [
              _MenuItem(icon: Icons.receipt_long_outlined, label: 'My Orders',
                  onTap: () => context.push(AppRoutes.orders)),
              _MenuItem(icon: Icons.location_on_outlined, label: 'My Addresses',
                  onTap: () => _showAddressSheet(context)),
              _MenuItem(icon: Icons.credit_card_outlined, label: 'Payment Methods',
                  onTap: () => _showPaymentSheet(context)),
              _MenuItem(icon: Icons.star_outline_rounded, label: 'My Reviews', onTap: () {}),
            ]),
            const SizedBox(height: 8),

            // Preferences
            _Section(title: 'Preferences', items: [
              _MenuItem(icon: Icons.settings_outlined, label: 'Settings',
                  onTap: () => context.push(AppRoutes.settings)),
              _MenuItem(icon: Icons.notifications_outlined, label: 'Notifications',
                  onTap: () => context.push(AppRoutes.notifications)),
              _MenuItem(icon: Icons.language_outlined, label: 'Language', trailing: 'English', onTap: () {}),
            ]),
            const SizedBox(height: 8),

            // Support
            _Section(title: 'Support', items: [
              _MenuItem(icon: Icons.help_outline_rounded, label: 'Help Center', onTap: () {}),
              _MenuItem(icon: Icons.policy_outlined, label: 'Privacy Policy', onTap: () {}),
              _MenuItem(icon: Icons.description_outlined, label: 'Terms of Service', onTap: () {}),
              _MenuItem(icon: Icons.info_outline_rounded, label: 'About HA Store', trailing: 'v1.0.0', onTap: () {}),
            ]),
            const SizedBox(height: 8),

            // Admin section (only visible to admin users)
            if (isAdmin) ...[
              _Section(title: 'Admin', items: [
                _MenuItem(
                  icon: Icons.admin_panel_settings_outlined,
                  label: 'Admin Dashboard',
                  onTap: () => context.push(AppRoutes.adminDashboard),
                ),
              ]),
              const SizedBox(height: 8),
            ],

            // Logout
            Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton.icon(
                onPressed: () => _confirmLogout(context),
                icon: const Icon(Icons.logout, color: AppColors.error),
                label: const Text('Log Out', style: TextStyle(color: AppColors.error)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.error),
                  minimumSize: const Size(double.infinity, 52),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showAddressSheet(BuildContext context) {
    final streetCtrl = TextEditingController();
    final cityCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add Address',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            TextField(controller: streetCtrl,
                decoration: const InputDecoration(hintText: 'Street address')),
            const SizedBox(height: 12),
            TextField(controller: cityCtrl,
                decoration: const InputDecoration(hintText: 'City, State, ZIP')),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Address saved!')));
              },
              child: const Text('Save Address'),
            ),
          ],
        ),
      ),
    );
  }

  void _showPaymentSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add Payment Method',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            const TextField(
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                  hintText: 'Card number',
                  prefixIcon: Icon(Icons.credit_card)),
            ),
            const SizedBox(height: 12),
            const Row(children: [
              Expanded(
                  child: TextField(
                      decoration: InputDecoration(hintText: 'MM/YY'))),
              SizedBox(width: 12),
              Expanded(
                  child: TextField(
                      decoration: InputDecoration(hintText: 'CVV'))),
            ]),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Payment method saved!')));
              },
              child: const Text('Save Card'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              try {
                await GoogleSignIn().signOut();
              } catch (_) {}
              await FirebaseAuth.instance.signOut();
              if (context.mounted) context.go(AppRoutes.login);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ],
      );
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 40, color: context.borderColor);
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.items});
  final String title;
  final List<_MenuItem> items;
  @override
  Widget build(BuildContext context) => Container(
        color: context.surfaceColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(title,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                      color: context.textSecondaryColor, letterSpacing: 0.8)),
            ),
            ...items,
          ],
        ),
      );
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.icon, required this.label, required this.onTap, this.trailing});
  final IconData icon;
  final String label;
  final String? trailing;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
        leading: Container(
          width: 38, height: 38,
          decoration: BoxDecoration(
              color: context.surfaceVariantColor,
              borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 20, color: context.textPrimaryColor),
        ),
        title: Text(label,
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: context.textPrimaryColor)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trailing != null)
              Text(trailing!,
                  style: TextStyle(
                      fontSize: 12,
                      color: context.textSecondaryColor)),
            const SizedBox(width: 4),
            Icon(Icons.arrow_forward_ios,
                size: 14, color: context.textSecondaryColor),
          ],
        ),
        onTap: onTap,
      );
}
