class CartItemEntity {
  final String productId;
  final String title;
  final double price;
  final int quantity;
  final String imageUrl;

  const CartItemEntity({
    required this.productId,
    required this.title,
    required this.price,
    required this.quantity,
    this.imageUrl = '',
  });
}

class CartEntity {
  final String userId;
  final List<CartItemEntity> items;

  const CartEntity({
    required this.userId,
    this.items = const [],
  });
}
