import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/router/app_router.dart';
import '../../config/theme/app_colors.dart';
import '../../core/extensions/theme_extensions.dart';

class AdminProduct {
  final String name, category;
  final double price;
  final IconData icon;
  final String? imageUrl;
  int stock;
  AdminProduct(this.name, this.category, this.price, this.icon, this.stock,
      {this.imageUrl});
}

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});
  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  final _products = [
    AdminProduct('Air Runners Pro', 'Sports', 89.99, Icons.sports, 24),
    AdminProduct('Classic Watch', 'Fashion', 199.00, Icons.watch_outlined, 12),
    AdminProduct('Leather Bag', 'Fashion', 149.99, Icons.shopping_bag_outlined, 2),
    AdminProduct('Sunglasses', 'Fashion', 59.99, Icons.wb_sunny_outlined, 18),
    AdminProduct('Denim Jacket', 'Fashion', 79.99, Icons.checkroom_outlined, 8),
    AdminProduct('Wireless Buds', 'Electronics', 129.00, Icons.headset_outlined, 15),
    AdminProduct('Yoga Mat', 'Sports', 39.99, Icons.self_improvement, 3),
    AdminProduct('Coffee Maker', 'Home', 89.00, Icons.coffee_outlined, 10),
  ];

  List<AdminProduct> get _filtered => _query.isEmpty
      ? _products
      : _products
          .where((p) =>
              p.name.toLowerCase().contains(_query.toLowerCase()) ||
              p.category.toLowerCase().contains(_query.toLowerCase()))
          .toList();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        title: const Text('Products'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await context.push<Map<String, dynamic>>(
              AppRoutes.addProduct);
          if (result != null) {
            setState(() {
              _products.add(AdminProduct(
                result['name'] as String,
                result['category'] as String,
                double.tryParse(result['price'].toString()) ?? 0,
                Icons.inventory_2_outlined,
                int.tryParse(result['stock'].toString()) ?? 0,
                imageUrl: result['imageUrl'] as String?,
              ));
            });
          }
        },
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: filtered.isEmpty
          ? Center(
              child: Text('No products found',
                  style: TextStyle(color: context.textSecondaryColor)))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _ProductRow(
                product: filtered[i],
                onEdit: () async {
                  final p = filtered[i];
                  await context.push<Map<String, dynamic>>(
                    AppRoutes.addProduct,
                    extra: {
                      'name': p.name,
                      'category': p.category,
                      'price': p.price.toString(),
                      'stock': p.stock.toString(),
                    },
                  );
                },
                onDelete: () => _confirmDelete(filtered[i]),
              ),
            ),
    );
  }

  void _confirmDelete(AdminProduct p) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Remove "${p.name}" from the catalogue?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() => _products.remove(p));
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow(
      {required this.product,
      required this.onEdit,
      required this.onDelete});
  final AdminProduct product;
  final VoidCallback onEdit, onDelete;

  Widget _iconFallback(BuildContext context) => Container(
        width: 52,
        height: 52,
        color: context.surfaceVariantColor,
        child: Icon(product.icon, size: 26, color: context.textSecondaryColor),
      );

  @override
  Widget build(BuildContext context) {
    final isLow = product.stock <= 5;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: product.imageUrl != null
                ? CachedNetworkImage(
                    imageUrl: product.imageUrl!,
                    width: 52,
                    height: 52,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => Container(
                      width: 52,
                      height: 52,
                      color: context.surfaceVariantColor,
                      child: const Center(
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.accent)),
                    ),
                    errorWidget: (_, _, _) => _iconFallback(context),
                  )
                : _iconFallback(context),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: context.textPrimaryColor)),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(product.category,
                          style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accent)),
                    ),
                    const SizedBox(width: 8),
                    Text('\$${product.price.toStringAsFixed(2)}',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimaryColor)),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(
                      isLow
                          ? Icons.warning_amber_rounded
                          : Icons.check_circle_rounded,
                      size: 12,
                      color: isLow
                          ? AppColors.warning
                          : AppColors.success,
                    ),
                    const SizedBox(width: 4),
                    Text('${product.stock} in stock',
                        style: TextStyle(
                            fontSize: 11,
                            color: isLow
                                ? AppColors.warning
                                : AppColors.success,
                            fontWeight: FontWeight.w500)),
                  ],
                ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined,
                    size: 20, color: AppColors.info),
                onPressed: onEdit,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                    minWidth: 36, minHeight: 36),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    size: 20, color: AppColors.error),
                onPressed: onDelete,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                    minWidth: 36, minHeight: 36),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
