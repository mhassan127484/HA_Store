import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme/app_colors.dart';
import '../../core/extensions/theme_extensions.dart';
import '../../providers/theme_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _pushNotifs = true;
  bool _emailNotifs = true;
  bool _orderUpdates = true;
  bool _promotions = false;
  bool _biometric = false;

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _Section(title: 'Appearance', children: [
              _SettingTile(
                icon: Icons.dark_mode_outlined,
                label: 'Theme',
                subtitle: _themeName(themeMode),
                onTap: () => _showThemePicker(themeMode),
              ),
            ]),

            _Section(title: 'Notifications', children: [
              _SwitchTile(
                icon: Icons.notifications_outlined,
                label: 'Push Notifications',
                value: _pushNotifs,
                onChanged: (v) => setState(() => _pushNotifs = v),
              ),
              _SwitchTile(
                icon: Icons.email_outlined,
                label: 'Email Notifications',
                value: _emailNotifs,
                onChanged: (v) => setState(() => _emailNotifs = v),
              ),
              _SwitchTile(
                icon: Icons.local_shipping_outlined,
                label: 'Order Updates',
                value: _orderUpdates,
                onChanged: (v) => setState(() => _orderUpdates = v),
              ),
              _SwitchTile(
                icon: Icons.local_offer_outlined,
                label: 'Promotions & Deals',
                value: _promotions,
                onChanged: (v) => setState(() => _promotions = v),
              ),
            ]),

            _Section(title: 'Security', children: [
              _SwitchTile(
                icon: Icons.fingerprint,
                label: 'Biometric Login',
                subtitle: 'Use fingerprint or face ID',
                value: _biometric,
                onChanged: (v) => setState(() => _biometric = v),
              ),
              _SettingTile(
                icon: Icons.lock_outline,
                label: 'Change Password',
                onTap: () {},
              ),
              _SettingTile(
                icon: Icons.shield_outlined,
                label: 'Two-Factor Authentication',
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text('Active',
                      style: TextStyle(
                          fontSize: 11,
                          color: AppColors.success,
                          fontWeight: FontWeight.w600)),
                ),
                onTap: () {},
              ),
            ]),

            _Section(title: 'Data & Storage', children: [
              _SettingTile(
                icon: Icons.storage_outlined,
                label: 'Cache',
                subtitle: '23 MB',
                onTap: () => _clearCache(context),
              ),
              _SettingTile(
                icon: Icons.download_outlined,
                label: 'Download Quality',
                subtitle: 'High',
                onTap: () {},
              ),
            ]),

            _Section(title: 'About', children: [
              _SettingTile(
                icon: Icons.info_outline_rounded,
                label: 'App Version',
                trailing: Text('1.0.0',
                    style: TextStyle(
                        fontSize: 13, color: context.textSecondaryColor)),
                onTap: () {},
              ),
              _SettingTile(
                icon: Icons.policy_outlined,
                label: 'Privacy Policy',
                onTap: () {},
              ),
              _SettingTile(
                icon: Icons.description_outlined,
                label: 'Terms of Service',
                onTap: () {},
              ),
              _SettingTile(
                icon: Icons.star_outline_rounded,
                label: 'Rate the App',
                onTap: () {},
              ),
              _SettingTile(
                icon: Icons.bug_report_outlined,
                label: 'Report a Bug',
                onTap: () {},
              ),
            ]),

            const SizedBox(height: 24),
            Text('HA Store v1.0.0',
                style: TextStyle(fontSize: 12, color: context.textDisabledColor)),
            const SizedBox(height: 8),
            Text('Made with love by HA Team',
                style: TextStyle(fontSize: 12, color: context.textDisabledColor)),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  String _themeName(ThemeMode mode) => switch (mode) {
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
        ThemeMode.system => 'System default',
      };

  void _showThemePicker(ThemeMode current) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text('Choose Theme',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            ...ThemeMode.values.map((m) => ListTile(
                  leading: Icon(_themeIcon(m)),
                  title: Text(_themeName(m)),
                  trailing: current == m
                      ? const Icon(Icons.check_rounded, color: AppColors.accent)
                      : null,
                  onTap: () {
                    ref.read(themeModeProvider.notifier).setMode(m);
                    Navigator.pop(context);
                  },
                )),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  IconData _themeIcon(ThemeMode m) => switch (m) {
        ThemeMode.light => Icons.wb_sunny_outlined,
        ThemeMode.dark => Icons.nightlight_round,
        ThemeMode.system => Icons.phone_android_outlined,
      };

  void _clearCache(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text('This will clear 23 MB of cached data.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache cleared successfully')),
              );
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(title,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: context.textSecondaryColor,
                    letterSpacing: 0.8)),
          ),
          Container(
              color: context.surfaceColor,
              child: Column(children: children)),
        ],
      );
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.label,
    this.subtitle,
    this.trailing,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
              color: context.surfaceVariantColor,
              borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 20, color: context.textPrimaryColor),
        ),
        title: Text(label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        subtitle: subtitle != null
            ? Text(subtitle!,
                style: TextStyle(
                    fontSize: 12, color: context.textSecondaryColor))
            : null,
        trailing: trailing ??
            Icon(Icons.arrow_forward_ios,
                size: 14, color: context.textSecondaryColor),
        onTap: onTap,
      );
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.label,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });
  final IconData icon;
  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
              color: context.surfaceVariantColor,
              borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 20, color: context.textPrimaryColor),
        ),
        title: Text(label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        subtitle: subtitle != null
            ? Text(subtitle!,
                style: TextStyle(
                    fontSize: 12, color: context.textSecondaryColor))
            : null,
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AppColors.accent,
          activeTrackColor: AppColors.accent.withValues(alpha: 0.4),
        ),
      );
}
