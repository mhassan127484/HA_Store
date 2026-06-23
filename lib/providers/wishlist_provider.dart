import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WishlistItem {
  final String name;
  final double price;
  final double oldPrice;
  final double rating;
  final Color bg;
  final IconData icon;
  const WishlistItem({
    required this.name,
    required this.price,
    required this.oldPrice,
    required this.rating,
    required this.bg,
    required this.icon,
  });
}

final _mockItems = [
  WishlistItem(name: 'Air Runners Pro', price: 89.99, oldPrice: 129.99, rating: 4.8,
      bg: const Color(0xFFF3F4F6), icon: Icons.sports),
  WishlistItem(name: 'Leather Bag', price: 149.99, oldPrice: 199.99, rating: 4.7,
      bg: const Color(0xFFF0F4F0), icon: Icons.shopping_bag_outlined),
  WishlistItem(name: 'Wireless Buds', price: 129.00, oldPrice: 179.00, rating: 4.8,
      bg: const Color(0xFFE8F5E9), icon: Icons.headset_outlined),
  WishlistItem(name: 'Yoga Mat', price: 39.99, oldPrice: 0, rating: 4.4,
      bg: const Color(0xFFFFF3E0), icon: Icons.self_improvement),
];

class WishlistNotifier extends Notifier<List<WishlistItem>> {
  @override
  List<WishlistItem> build() => List.from(_mockItems);

  void remove(int index) {
    state = [...state]..removeAt(index);
  }

  void clear() {
    state = [];
  }
}

final wishlistProvider =
    NotifierProvider<WishlistNotifier, List<WishlistItem>>(WishlistNotifier.new);
