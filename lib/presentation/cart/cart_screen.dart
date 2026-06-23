import 'package:flutter/material.dart';
import '../../config/theme/app_colors.dart';
import '../../core/extensions/theme_extensions.dart';

class _CartItem {
  final String name;
  final double price;
  final Color bg;
  final IconData icon;
  int qty;
  _CartItem(this.name, this.price, this.bg, this.icon, this.qty);
}

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _items = <_CartItem>[];

  final _promoCtrl = TextEditingController();
  bool _promoApplied = false;

  double get _subtotal => _items.fold(0, (s, i) => s + i.price * i.qty);
  double get _shipping => _subtotal > 150 ? 0 : 9.99;
  double get _discount => _promoApplied ? _subtotal * 0.1 : 0;
  double get _total => _subtotal + _shipping - _discount;

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  void _showCheckout(BuildContext context) {
    int selectedPayment = 0;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                    width: 36, height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                        color: ctx.borderColor,
                        borderRadius: BorderRadius.circular(2))),
              ),
              const Text('Checkout',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 20),

              // Delivery address
              Text('Delivery Address',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                      color: ctx.textSecondaryColor)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: ctx.surfaceVariantColor,
                    borderRadius: BorderRadius.circular(14)),
                child: const Row(
                  children: [
                    Icon(Icons.location_on_outlined, color: AppColors.accent, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text('123 Main Street, New York, NY 10001',
                          style: TextStyle(fontSize: 13)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Payment method
              Text('Payment Method',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                      color: ctx.textSecondaryColor)),
              const SizedBox(height: 8),
              ...['Visa •••• 4242', 'Mastercard •••• 8888', 'Cash on Delivery']
                  .asMap()
                  .entries
                  .map((e) => GestureDetector(
                        onTap: () => setModalState(() => selectedPayment = e.key),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: selectedPayment == e.key
                                ? AppColors.accent.withValues(alpha: 0.07)
                                : ctx.surfaceColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selectedPayment == e.key
                                  ? AppColors.accent
                                  : ctx.borderColor,
                            ),
                          ),
                          child: Row(children: [
                            Icon(
                              e.key == 2
                                  ? Icons.money_outlined
                                  : Icons.credit_card,
                              size: 18,
                              color: selectedPayment == e.key
                                  ? AppColors.accent
                                  : ctx.textSecondaryColor,
                            ),
                            const SizedBox(width: 10),
                            Text(e.value,
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: selectedPayment == e.key
                                        ? FontWeight.w600
                                        : FontWeight.w400)),
                            const Spacer(),
                            if (selectedPayment == e.key)
                              const Icon(Icons.check_circle_rounded,
                                  color: AppColors.accent, size: 18),
                          ]),
                        ),
                      )),
              const SizedBox(height: 8),

              // Order total
              const Divider(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  Text('\$${_total.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 18)),
                ],
              ),
              const SizedBox(height: 16),

              // Place order
              ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  setState(() => _items.clear());
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Order Placed!'),
                      content: const Text(
                          'Your order has been placed successfully. '
                          'You will receive a confirmation shortly.'),
                      actions: [
                        ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Great!'),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text('Place Order'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('My Cart (${_items.length})'),
        actions: [
          if (_items.isNotEmpty)
            TextButton(
              onPressed: () => setState(_items.clear),
              child: const Text('Clear', style: TextStyle(color: AppColors.error)),
            ),
        ],
      ),
      body: _items.isEmpty ? _buildEmpty(context) : _buildCart(context),
    );
  }

  Widget _buildEmpty(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                  color: context.surfaceVariantColor, shape: BoxShape.circle),
              child: Icon(Icons.shopping_cart_outlined,
                  size: 48, color: context.textSecondaryColor),
            ),
            const SizedBox(height: 20),
            const Text('Your cart is empty',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Add items to get started',
                style: TextStyle(color: context.textSecondaryColor)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(minimumSize: const Size(160, 48)),
              child: const Text('Shop Now'),
            ),
          ],
        ),
      );

  Widget _buildCart(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: _items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _CartTile(
              item: _items[i],
              onRemove: () => setState(() => _items.removeAt(i)),
              onQtyChanged: (q) => setState(() => _items[i].qty = q),
            ),
          ),
        ),
        _buildSummary(context),
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 16, offset: Offset(0, -4))],
      ),
      child: Column(
        children: [
          // Promo code
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _promoCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Promo code',
                    prefixIcon: Icon(Icons.local_offer_outlined, size: 18),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () {
                  if (_promoCtrl.text.toUpperCase() == 'SAVE10') {
                    setState(() => _promoApplied = true);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('10% discount applied!')),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Invalid promo code'), backgroundColor: AppColors.error),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(minimumSize: const Size(80, 48)),
                child: const Text('Apply'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          _SummaryRow('Subtotal', '\$${_subtotal.toStringAsFixed(2)}'),
          const SizedBox(height: 8),
          _SummaryRow('Shipping', _shipping == 0 ? 'Free' : '\$${_shipping.toStringAsFixed(2)}'),
          if (_promoApplied) ...[
            const SizedBox(height: 8),
            _SummaryRow('Discount (10%)', '-\$${_discount.toStringAsFixed(2)}', isDiscount: true),
          ],
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),
          _SummaryRow('Total', '\$${_total.toStringAsFixed(2)}', isBold: true),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _showCheckout(context),
            child: const Text('Proceed to Checkout'),
          ),
          if (_shipping == 0)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('🎉 You qualify for free shipping!',
                  style: TextStyle(fontSize: 12, color: AppColors.success, fontWeight: FontWeight.w600)),
            )
          else
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Add \$${(150 - _subtotal).toStringAsFixed(2)} more for free shipping',
                style: TextStyle(fontSize: 12, color: context.textSecondaryColor),
              ),
            ),
        ],
      ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.item, required this.onRemove, required this.onQtyChanged});
  final _CartItem item;
  final VoidCallback onRemove;
  final ValueChanged<int> onQtyChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(color: item.bg, borderRadius: BorderRadius.circular(12)),
            child: Icon(item.icon, size: 32, color: context.textSecondaryColor.withValues(alpha: 0.5)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(height: 4),
                Text('\$${item.price.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.primary)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _QtyBtn(icon: Icons.remove, onTap: item.qty > 1 ? () => onQtyChanged(item.qty - 1) : null),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text('${item.qty}',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    ),
                    _QtyBtn(icon: Icons.add, onTap: () => onQtyChanged(item.qty + 1)),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  const _QtyBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 28, height: 28,
          decoration: BoxDecoration(
            color: onTap != null ? context.surfaceVariantColor : context.borderColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16,
              color: onTap != null ? context.textPrimaryColor : context.textDisabledColor),
        ),
      );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.isBold = false, this.isDiscount = false});
  final String label, value;
  final bool isBold, isDiscount;
  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                fontSize: isBold ? 16 : 14,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
                color: context.textSecondaryColor,
              )),
          Text(value,
              style: TextStyle(
                fontSize: isBold ? 18 : 14,
                fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
                color: isDiscount ? AppColors.success : context.textPrimaryColor,
              )),
        ],
      );
}
