import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme/app_colors.dart';
import '../../core/extensions/theme_extensions.dart';
import '../../providers/wishlist_provider.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(wishlistProvider);
    final notifier = ref.read(wishlistProvider.notifier);

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('Wishlist (${items.length})'),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: notifier.clear,
              child: const Text('Clear all', style: TextStyle(color: AppColors.error)),
            ),
        ],
      ),
      body: items.isEmpty
          ? _buildEmpty(context)
          : _buildGrid(context, items, notifier),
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
              child: Icon(Icons.favorite_outline,
                  size: 48, color: context.textSecondaryColor),
            ),
            const SizedBox(height: 20),
            const Text('Your wishlist is empty',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Save items you love',
                style: TextStyle(color: context.textSecondaryColor)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(minimumSize: const Size(160, 48)),
              child: const Text('Explore Products'),
            ),
          ],
        ),
      );

  Widget _buildGrid(
          BuildContext context, List<WishlistItem> items, WishlistNotifier notifier) =>
      GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.7,
        ),
        itemBuilder: (_, i) => _WCard(
          item: items[i],
          onRemove: () => notifier.remove(i),
        ),
      );
}

class _WCard extends StatelessWidget {
  const _WCard({required this.item, required this.onRemove});
  final WishlistItem item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final hasDiscount = item.oldPrice > 0;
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
                    color: item.bg,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: Center(
                    child: Icon(item.icon,
                        size: 44,
                        color: context.textSecondaryColor.withValues(alpha: 0.4)),
                  ),
                ),
                Positioned(
                  top: 8, right: 8,
                  child: GestureDetector(
                    onTap: onRemove,
                    child: Container(
                      width: 30, height: 30,
                      decoration: BoxDecoration(
                          color: context.surfaceColor, shape: BoxShape.circle),
                      child: const Icon(Icons.favorite_rounded,
                          size: 16, color: AppColors.error),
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
                  Text(item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.3)),
                  Row(children: [
                    const Icon(Icons.star_rounded,
                        size: 12, color: Color(0xFFFACC15)),
                    const SizedBox(width: 3),
                    Text('${item.rating}',
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w600)),
                  ]),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('\$${item.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w800)),
                          if (hasDiscount)
                            Text('\$${item.oldPrice.toStringAsFixed(0)}',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: context.textSecondaryColor,
                                    decoration: TextDecoration.lineThrough)),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {},
                        child: Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.add,
                              color: AppColors.secondary, size: 18),
                        ),
                      ),
                    ],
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
