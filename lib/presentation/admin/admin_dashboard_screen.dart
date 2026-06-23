import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/router/app_router.dart';
import '../../config/theme/app_colors.dart';
import '../../core/extensions/theme_extensions.dart';

const _adminEmails = {'m.hassan@thetaut.com', 'admin@hastore.com'};

bool isAdminEmail(String? email) => _adminEmails.contains(email);

class _RecentOrder {
  final String id, status;
  final double amount;
  const _RecentOrder(this.id, this.status, this.amount);
}

class _LowStock {
  final String name;
  final int stock;
  final IconData icon;
  const _LowStock(this.name, this.stock, this.icon);
}

const _recentOrders = [
  _RecentOrder('#HA-20240', 'Processing', 149.99),
  _RecentOrder('#HA-20239', 'Shipped', 89.00),
  _RecentOrder('#HA-20238', 'Delivered', 259.98),
];

const _lowStockItems = [
  _LowStock('Yoga Mat', 3, Icons.self_improvement),
  _LowStock('Leather Bag', 2, Icons.shopping_bag_outlined),
];

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) context.go(AppRoutes.login);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, Color(0xFF2D2D2D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.admin_panel_settings_rounded,
                        color: AppColors.accent, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Welcome back,',
                            style: TextStyle(
                                color: Colors.white54, fontSize: 13)),
                        Text(
                          user?.displayName ?? user?.email ?? 'Admin',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('ADMIN',
                        style: TextStyle(
                            color: AppColors.accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Stats
            Text('Overview',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimaryColor)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: const [
                _StatCard(
                    label: 'Orders',
                    value: '0',
                    icon: Icons.receipt_long_outlined,
                    color: AppColors.info),
                _StatCard(
                    label: 'Revenue',
                    value: '\$0',
                    icon: Icons.attach_money_rounded,
                    color: AppColors.success),
                _StatCard(
                    label: 'Products',
                    value: '8',
                    icon: Icons.inventory_2_outlined,
                    color: AppColors.accent),
                _StatCard(
                    label: 'Users',
                    value: '1',
                    icon: Icons.people_outline_rounded,
                    color: AppColors.warning),
              ],
            ),
            const SizedBox(height: 24),

            // Quick Actions
            Text('Quick Actions',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimaryColor)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2.0,
              children: [
                _ActionCard(
                  icon: Icons.inventory_2_outlined,
                  label: 'Manage Products',
                  color: AppColors.accent,
                  onTap: () => context.push(AppRoutes.adminProducts),
                ),
                _ActionCard(
                  icon: Icons.receipt_long_outlined,
                  label: 'View Orders',
                  color: AppColors.info,
                  onTap: () => context.push(AppRoutes.orders),
                ),
                _ActionCard(
                  icon: Icons.bar_chart_rounded,
                  label: 'Analytics',
                  color: AppColors.success,
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Analytics — coming soon!')),
                  ),
                ),
                _ActionCard(
                  icon: Icons.notifications_active_outlined,
                  label: 'Push Notification',
                  color: AppColors.warning,
                  onTap: () => _showPushDialog(context),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Recent Orders
            Text('Recent Orders',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimaryColor)),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: context.surfaceColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.borderColor),
              ),
              child: Column(
                children: _recentOrders
                    .asMap()
                    .entries
                    .map((e) => _OrderRow(
                          order: e.value,
                          isLast: e.key == _recentOrders.length - 1,
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 24),

            // Low Stock
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: AppColors.warning, size: 18),
                const SizedBox(width: 6),
                Text('Low Stock Alerts',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimaryColor)),
              ],
            ),
            const SizedBox(height: 12),
            ..._lowStockItems.map((item) => _LowStockRow(item: item)),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showPushDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Send Push Notification'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(hintText: 'Title')),
            const SizedBox(height: 12),
            TextField(
                controller: bodyCtrl,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'Message')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Notification sent! (mock)')),
              );
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});
  final String label, value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: context.textPrimaryColor)),
                Text(label,
                    style: TextStyle(
                        fontSize: 11,
                        color: context.textSecondaryColor,
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        ),
      );
}

class _ActionCard extends StatelessWidget {
  const _ActionCard(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(label,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimaryColor)),
              ),
            ],
          ),
        ),
      );
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order, required this.isLast});
  final _RecentOrder order;
  final bool isLast;

  static Color _statusColor(String s) => switch (s) {
        'Delivered' => AppColors.success,
        'Shipped' => AppColors.info,
        'Processing' => AppColors.warning,
        _ => AppColors.textSecondary,
      };

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.id,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: context.textPrimaryColor)),
                      const SizedBox(height: 3),
                      Text('\$${order.amount.toStringAsFixed(2)}',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: context.textPrimaryColor)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(order.status)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(order.status,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _statusColor(order.status))),
                ),
              ],
            ),
          ),
          if (!isLast)
            Divider(height: 1, color: context.borderColor),
        ],
      );
}

class _LowStockRow extends StatelessWidget {
  const _LowStockRow({required this.item});
  final _LowStock item;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: AppColors.warning.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(item.icon,
                  size: 20, color: AppColors.warning),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(item.name,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: context.textPrimaryColor)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('${item.stock} left',
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.error)),
            ),
          ],
        ),
      );
}
