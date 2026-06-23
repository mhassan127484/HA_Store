import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/order_entity.dart';

class OrderItemModel extends OrderItemEntity {
  const OrderItemModel({
    required super.productId,
    required super.title,
    required super.price,
    required super.quantity,
    super.imageUrl,
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> map) => OrderItemModel(
        productId: map['productId'] ?? '',
        title: map['title'] ?? '',
        price: (map['price'] ?? 0).toDouble(),
        quantity: (map['quantity'] ?? 1).toInt(),
        imageUrl: map['imageUrl'] ?? '',
      );

  factory OrderItemModel.fromEntity(OrderItemEntity e) => OrderItemModel(
        productId: e.productId,
        title: e.title,
        price: e.price,
        quantity: e.quantity,
        imageUrl: e.imageUrl,
      );

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'title': title,
        'price': price,
        'quantity': quantity,
        'imageUrl': imageUrl,
      };
}

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.orderId,
    required super.userId,
    super.products,
    required super.subtotal,
    super.shipping,
    super.tax,
    required super.total,
    super.status,
    required super.createdAt,
  });

  factory OrderModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final rawProducts = List<Map<String, dynamic>>.from(data['products'] ?? []);
    return OrderModel(
      orderId: data['orderId'] ?? doc.id,
      userId: data['userId'] ?? '',
      products: rawProducts.map(OrderItemModel.fromMap).toList(),
      subtotal: (data['subtotal'] ?? 0).toDouble(),
      shipping: (data['shipping'] ?? 0).toDouble(),
      tax: (data['tax'] ?? 0).toDouble(),
      total: (data['total'] ?? 0).toDouble(),
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'orderId': orderId,
        'userId': userId,
        'products': products
            .map((p) => OrderItemModel.fromEntity(p).toMap())
            .toList(),
        'subtotal': subtotal,
        'shipping': shipping,
        'tax': tax,
        'total': total,
        'status': status,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}
