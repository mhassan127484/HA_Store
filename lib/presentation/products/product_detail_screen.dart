import 'package:flutter/material.dart';
import '../../config/theme/app_colors.dart';
import '../../core/extensions/theme_extensions.dart';
import '../../core/models/product_args.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.args});
  final ProductArgs args;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _wishlisted = false;
  int _qty = 1;
  int _selectedSize = 1;
  int _selectedColor = 0;

  static const _sizes = ['XS', 'S', 'M', 'L', 'XL'];
  static const _colors = [
    Color(0xFF1A1A1A),
    Color(0xFF0984E3),
    Color(0xFFE17055),
    Color(0xFF00B894),
  ];

  @override
  Widget build(BuildContext context) {
    final p = widget.args;
    final hasDiscount = p.oldPrice > 0;
    final pct = hasDiscount ? ((p.oldPrice - p.price) / p.oldPrice * 100).round() : 0;

    return Scaffold(
      backgroundColor: context.bgColor,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 320,
                pinned: true,
                backgroundColor: p.bg,
                leading: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                        color: Colors.white, shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_back,
                        color: AppColors.primary, size: 20),
                  ),
                ),
                actions: [
                  GestureDetector(
                    onTap: () => setState(() => _wishlisted = !_wishlisted),
                    child: Container(
                      margin: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                          color: Colors.white, shape: BoxShape.circle),
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        _wishlisted
                            ? Icons.favorite_rounded
                            : Icons.favorite_outline,
                        color: _wishlisted ? AppColors.error : AppColors.textSecondary,
                        size: 20,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
                      decoration: const BoxDecoration(
                          color: Colors.white, shape: BoxShape.circle),
                      padding: const EdgeInsets.all(8),
                      child: const Icon(Icons.share_outlined,
                          color: AppColors.textSecondary, size: 20),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    color: p.bg,
                    child: Stack(
                      children: [
                        if (hasDiscount)
                          Positioned(
                            top: 80, left: 16,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.error,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text('-$pct%',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13)),
                            ),
                          ),
                        Center(
                          child: Icon(p.icon, size: 120,
                              color: AppColors.textSecondary.withValues(alpha: 0.35)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Container(
                  decoration: BoxDecoration(
                    color: context.surfaceColor,
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(p.tag,
                                    style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.accent)),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: context.surfaceVariantColor,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(p.category,
                                    style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: context.textSecondaryColor)),
                              ),
                            ]),
                            const SizedBox(height: 12),
                            Text(p.name,
                                style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    height: 1.2)),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('\$${p.price.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                            fontSize: 26,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.primary)),
                                    if (hasDiscount)
                                      Text('\$${p.oldPrice.toStringAsFixed(2)}',
                                          style: TextStyle(
                                              fontSize: 14,
                                              color: context.textSecondaryColor,
                                              decoration:
                                                  TextDecoration.lineThrough)),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF9E7),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: const Color(0xFFFACC15)
                                            .withValues(alpha: 0.3)),
                                  ),
                                  child: Row(children: [
                                    const Icon(Icons.star_rounded,
                                        size: 16, color: Color(0xFFFACC15)),
                                    const SizedBox(width: 4),
                                    Text('${p.rating}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14)),
                                    Text(' (${p.reviews})',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: context.textSecondaryColor)),
                                  ]),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                      const Divider(height: 1),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Size',
                                    style: TextStyle(
                                        fontSize: 15, fontWeight: FontWeight.w700)),
                                TextButton(
                                  onPressed: () {},
                                  style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero),
                                  child: const Text('Size guide',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.accent)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: List.generate(
                                _sizes.length,
                                (i) => GestureDetector(
                                  onTap: () =>
                                      setState(() => _selectedSize = i),
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 180),
                                    margin: const EdgeInsets.only(right: 10),
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: _selectedSize == i
                                          ? AppColors.primary
                                          : context.surfaceColor,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: _selectedSize == i
                                            ? AppColors.primary
                                            : context.borderColor,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(_sizes[i],
                                          style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13,
                                              color: _selectedSize == i
                                                  ? Colors.white
                                                  : context.textSecondaryColor)),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Color',
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 10),
                            Row(
                              children: List.generate(
                                _colors.length,
                                (i) => GestureDetector(
                                  onTap: () =>
                                      setState(() => _selectedColor = i),
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 180),
                                    margin: const EdgeInsets.only(right: 10),
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: _colors[i],
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: _selectedColor == i
                                            ? AppColors.accent
                                            : Colors.transparent,
                                        width: 2.5,
                                      ),
                                      boxShadow: _selectedColor == i
                                          ? [
                                              BoxShadow(
                                                  color: _colors[i]
                                                      .withValues(alpha: 0.4),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 2))
                                            ]
                                          : null,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Quantity',
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w700)),
                            Row(children: [
                              _QtyBtn(
                                icon: Icons.remove,
                                onTap: _qty > 1
                                    ? () => setState(() => _qty--)
                                    : null,
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: Text('$_qty',
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700)),
                              ),
                              _QtyBtn(
                                icon: Icons.add,
                                onTap: () => setState(() => _qty++),
                              ),
                            ]),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Description',
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 8),
                            Text(
                              'Premium quality product crafted with care. '
                              'Designed for everyday use with durability and style in mind. '
                              'Available in multiple sizes and colors to fit your lifestyle.',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: context.textSecondaryColor,
                                  height: 1.6),
                            ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: context.surfaceVariantColor,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.local_shipping_outlined,
                                  color: AppColors.accent, size: 22),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Free Delivery',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13)),
                                    Text('On orders above \$150',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: context.textSecondaryColor)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),

          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                  16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
              decoration: BoxDecoration(
                color: context.surfaceColor,
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 16,
                      offset: Offset(0, -4))
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${widget.args.name} added to cart!'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 52)),
                      child: const Text('Add to Cart'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Proceeding to checkout...'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 52)),
                      child: const Text('Buy Now'),
                    ),
                  ),
                ],
              ),
            ),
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
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: onTap != null
                ? context.surfaceVariantColor
                : context.borderColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon,
              size: 18,
              color: onTap != null
                  ? context.textPrimaryColor
                  : context.textDisabledColor),
        ),
      );
}
