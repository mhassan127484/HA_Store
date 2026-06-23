class OrderItemEntity {
  final String productId;
  final String title;
  final double price;
  final int quantity;
  final String imageUrl;

  const OrderItemEntity({
    required this.productId,
    required this.title,
    required this.price,
    required this.quantity,
    this.imageUrl = '',
  });
}

class OrderEntity {
  final String orderId;
  final String userId;
  final List<OrderItemEntity> products;
  final double subtotal;
  final double shipping;
  final double tax;
  final double total;
  final String status;
  final DateTime createdAt;

  const OrderEntity({
    required this.orderId,
    required this.userId,
    this.products = const [],
    required this.subtotal,
    this.shipping = 0,
    this.tax = 0,
    required this.total,
    this.status = 'pending',
    required this.createdAt,
  });
}
