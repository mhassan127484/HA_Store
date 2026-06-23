import 'package:flutter/material.dart';
import '../../config/theme/app_colors.dart';
import '../../core/extensions/theme_extensions.dart';

class _Product {
  final String name;
  final double price;
  final double oldPrice;
  final double rating;
  final int reviews;
  final Color bg;
  final IconData icon;
  final String tag;
  const _Product(this.name, this.price, this.oldPrice, this.rating,
      this.reviews, this.bg, this.icon, this.tag);
}

const _all = [
  _Product('Air Runners Pro', 89.99, 129.99, 4.8, 234, Color(0xFFF3F4F6), Icons.sports, 'Featured'),
  _Product('Classic Watch', 199.00, 299.00, 4.9, 89, Color(0xFFF5F0EB), Icons.watch_outlined, 'Featured'),
  _Product('Leather Bag', 149.99, 199.99, 4.7, 156, Color(0xFFF0F4F0), Icons.shopping_bag_outlined, 'Sale'),
  _Product('Sunglasses', 59.99, 99.99, 4.6, 312, Color(0xFFF3F8FF), Icons.wb_sunny_outlined, 'Sale'),
  _Product('Denim Jacket', 79.99, 0, 4.5, 45, Color(0xFFEDE7F6), Icons.checkroom_outlined, 'New'),
  _Product('Wireless Buds', 129.00, 179.00, 4.8, 201, Color(0xFFE8F5E9), Icons.headset_outlined, 'New'),
  _Product('Yoga Mat', 39.99, 0, 4.4, 78, Color(0xFFFFF3E0), Icons.self_improvement, 'New'),
  _Product('Coffee Maker', 89.00, 119.00, 4.7, 133, Color(0xFFE3F2FD), Icons.coffee_outlined, 'Sale'),
  _Product('Running Shoes', 109.99, 149.99, 4.6, 89, Color(0xFFFCE4EC), Icons.directions_run, 'Featured'),
  _Product('Smart Speaker', 79.00, 0, 4.3, 211, Color(0xFFE8EAF6), Icons.speaker_outlined, 'New'),
];

const _filters = ['All', 'Featured', 'New', 'Sale'];
const _sorts = ['Relevance', 'Price: Low–High', 'Price: High–Low', 'Rating', 'Newest'];

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  int _filterIdx = 0;
  int _sortIdx = 0;
  bool _isGrid = true;

  List<_Product> get _visible {
    if (_filterIdx == 0) return _all;
    final tag = _filters[_filterIdx];
    return _all.where((p) => p.tag == tag).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: Icon(_isGrid ? Icons.view_list_outlined : Icons.grid_view_outlined),
            onPressed: () => setState(() => _isGrid = !_isGrid),
          ),
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: () => _showSortSheet(),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final selected = _filterIdx == i;
                return GestureDetector(
                  onTap: () => setState(() => _filterIdx = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : context.surfaceColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? AppColors.primary : context.borderColor,
                      ),
                    ),
                    child: Text(
                      _filters[i],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: selected ? AppColors.secondary : context.textSecondaryColor,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: _visible.isEmpty
                ? const Center(child: Text('No products found'))
                : _isGrid
                    ? GridView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _visible.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                        itemBuilder: (_, i) => _ProductCard(product: _visible[i]),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _visible.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => _ProductListTile(product: _visible[i]),
                      ),
          ),
        ],
      ),
    );
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text('Sort by',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            ...List.generate(_sorts.length, (i) => ListTile(
                  title: Text(_sorts[i]),
                  trailing: _sortIdx == i
                      ? const Icon(Icons.check, color: AppColors.accent)
                      : null,
                  onTap: () {
                    setState(() => _sortIdx = i);
                    Navigator.pop(context);
                  },
                )),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatefulWidget {
  const _ProductCard({required this.product});
  final _Product product;
  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  bool _wishlisted = false;
  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final hasDiscount = p.oldPrice > 0;
    final pct = hasDiscount ? ((p.oldPrice - p.price) / p.oldPrice * 100).round() : 0;
    return Container(
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: p.bg,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: Center(
                    child: Icon(p.icon, size: 44,
                        color: context.textSecondaryColor.withValues(alpha: 0.4)),
                  ),
                ),
                if (hasDiscount)
                  Positioned(
                    top: 10, left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                          color: AppColors.error, borderRadius: BorderRadius.circular(6)),
                      child: Text('-$pct%',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                    ),
                  ),
                Positioned(
                  top: 8, right: 8,
                  child: GestureDetector(
                    onTap: () => setState(() => _wishlisted = !_wishlisted),
                    child: Container(
                      width: 30, height: 30,
                      decoration: BoxDecoration(
                          color: context.surfaceColor, shape: BoxShape.circle),
                      child: Icon(
                        _wishlisted ? Icons.favorite_rounded : Icons.favorite_outline,
                        size: 16,
                        color: _wishlisted ? AppColors.error : context.textSecondaryColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600, height: 1.3)),
                  Row(children: [
                    const Icon(Icons.star_rounded, size: 12, color: Color(0xFFFACC15)),
                    const SizedBox(width: 3),
                    Text('${p.rating}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                    Text(' (${p.reviews})',
                        style: TextStyle(
                            fontSize: 11, color: context.textSecondaryColor)),
                  ]),
                  Row(children: [
                    Text('\$${p.price.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                    if (hasDiscount) ...[
                      const SizedBox(width: 4),
                      Text('\$${p.oldPrice.toStringAsFixed(0)}',
                          style: TextStyle(
                              fontSize: 11,
                              color: context.textSecondaryColor,
                              decoration: TextDecoration.lineThrough)),
                    ],
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductListTile extends StatelessWidget {
  const _ProductListTile({required this.product});
  final _Product product;
  @override
  Widget build(BuildContext context) {
    final p = product;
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
            width: 80, height: 80,
            decoration: BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(12)),
            child: Icon(p.icon, size: 36,
                color: context.textSecondaryColor.withValues(alpha: 0.5)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.star_rounded, size: 13, color: Color(0xFFFACC15)),
                  const SizedBox(width: 3),
                  Text('${p.rating} (${p.reviews})',
                      style: TextStyle(
                          fontSize: 12, color: context.textSecondaryColor)),
                ]),
                const SizedBox(height: 6),
                Text('\$${p.price.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_shopping_cart_outlined),
            color: AppColors.accent,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
