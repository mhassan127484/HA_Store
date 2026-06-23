import 'package:flutter/material.dart';
import '../../config/theme/app_colors.dart';
import '../../core/extensions/theme_extensions.dart';

class _Order {
  final String id, date, status;
  final double total;
  final int items;
  final List<IconData> icons;
  const _Order(this.id, this.date, this.status, this.total, this.items, this.icons);
}

const _orders = <_Order>[];

const _tabs = ['All', 'Active', 'Delivered', 'Cancelled'];

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  List<_Order> _filtered(String tab) {
    if (tab == 'All') return _orders;
    if (tab == 'Active') return _orders.where((o) => o.status == 'Processing' || o.status == 'Shipped').toList();
    return _orders.where((o) => o.status == tab).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        title: const Text('My Orders'),
        bottom: TabBar(
          controller: _tab,
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
          labelColor: AppColors.accent,
          unselectedLabelColor: context.textSecondaryColor,
          indicatorColor: AppColors.accent,
          indicatorWeight: 2,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: _tabs.map((t) {
          final list = _filtered(t);
          if (list.isEmpty) return _buildEmpty(context);
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _OrderCard(order: list[i]),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 32),
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                  color: context.surfaceVariantColor, shape: BoxShape.circle),
              child: Icon(Icons.receipt_long_outlined,
                  size: 48, color: context.textSecondaryColor),
            ),
            const SizedBox(height: 20),
            const Text('No orders yet',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Your order history will appear here',
                style: TextStyle(color: context.textSecondaryColor)),
            const SizedBox(height: 32),
            _ActionCard(
              icon: Icons.location_on_outlined,
              title: 'Add Delivery Address',
              subtitle: 'Save an address for faster checkout',
              onTap: () => _showAddressDialog(context),
            ),
            const SizedBox(height: 12),
            _ActionCard(
              icon: Icons.credit_card_outlined,
              title: 'Add Payment Method',
              subtitle: 'Save a card for easy payments',
              onTap: () => _showPaymentDialog(context),
            ),
          ],
        ),
      );

  void _showAddressDialog(BuildContext context) {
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
            TextField(
              controller: streetCtrl,
              decoration: const InputDecoration(hintText: 'Street address'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: cityCtrl,
              decoration: const InputDecoration(hintText: 'City, State, ZIP'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Address saved!')),
                );
              },
              child: const Text('Save Address'),
            ),
          ],
        ),
      ),
    );
  }

  void _showPaymentDialog(BuildContext context) {
    final cardCtrl = TextEditingController();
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
            TextField(
              controller: cardCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'Card number',
                prefixIcon: Icon(Icons.credit_card),
              ),
            ),
            const SizedBox(height: 12),
            const Row(children: [
              Expanded(child: TextField(decoration: InputDecoration(hintText: 'MM/YY'))),
              SizedBox(width: 12),
              Expanded(child: TextField(decoration: InputDecoration(hintText: 'CVV'))),
            ]),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Payment method saved!')),
                );
              },
              child: const Text('Save Card'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final _Order order;

  static Color _statusColor(String s) => switch (s) {
        'Delivered' => AppColors.success,
        'Shipped' => AppColors.info,
        'Processing' => AppColors.warning,
        'Cancelled' => AppColors.error,
        _ => AppColors.textSecondary,
      };

  static IconData _statusIcon(String s) => switch (s) {
        'Delivered' => Icons.check_circle_rounded,
        'Shipped' => Icons.local_shipping_outlined,
        'Processing' => Icons.autorenew_rounded,
        'Cancelled' => Icons.cancel_outlined,
        _ => Icons.info_outline,
      };

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(order.status);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(order.id,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(_statusIcon(order.status), size: 13, color: color),
                    const SizedBox(width: 4),
                    Text(order.status,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(order.date, style: TextStyle(fontSize: 12, color: context.textSecondaryColor)),
          const SizedBox(height: 12),
          Row(
            children: [
              ...order.icons.take(3).map((ic) => Container(
                    width: 40, height: 40,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: context.surfaceVariantColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(ic, size: 20, color: context.textSecondaryColor),
                  )),
              if (order.items > 3)
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: context.surfaceVariantColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text('+${order.items - 3}',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${order.items} item${order.items > 1 ? 's' : ''}',
                      style: TextStyle(fontSize: 12, color: context.textSecondaryColor)),
                  const SizedBox(height: 2),
                  Text('\$${order.total.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                ],
              ),
              Row(
                children: [
                  if (order.status == 'Delivered')
                    OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(80, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Text('Reorder', style: TextStyle(fontSize: 12)),
                    ),
                  if (order.status == 'Shipped' || order.status == 'Processing')
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(80, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Text('Track', style: TextStyle(fontSize: 12)),
                    ),
                  if (order.status == 'Delivered') ...[
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(80, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Text('Review', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.borderColor),
          ),
          child: Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: AppColors.accent, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    const SizedBox(height: 3),
                    Text(subtitle,
                        style: TextStyle(
                            fontSize: 12, color: context.textSecondaryColor)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios,
                  size: 14, color: context.textSecondaryColor),
            ],
          ),
        ),
      );
}
