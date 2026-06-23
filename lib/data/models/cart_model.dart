import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/cart_entity.dart';

class CartItemModel extends CartItemEntity {
  const CartItemModel({
    required super.productId,
    required super.title,
    required super.price,
    required super.quantity,
    super.imageUrl,
  });

  factory CartItemModel.fromMap(Map<String, dynamic> map) => CartItemModel(
        productId: map['productId'] ?? '',
        title: map['title'] ?? '',
        price: (map['price'] ?? 0).toDouble(),
        quantity: (map['quantity'] ?? 1).toInt(),
        imageUrl: map['imageUrl'] ?? '',
      );

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'title': title,
        'price': price,
        'quantity': quantity,
        'imageUrl': imageUrl,
      };
}

class CartModel extends CartEntity {
  const CartModel({
    required super.userId,
    super.items,
  });

  factory CartModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final rawItems = List<Map<String, dynamic>>.from(data['items'] ?? []);
    return CartModel(
      userId: doc.id,
      items: rawItems.map(CartItemModel.fromMap).toList(),
    );
  }

  factory CartModel.fromEntity(CartEntity entity) => CartModel(
        userId: entity.userId,
        items: entity.items
            .map((i) => CartItemModel(
                  productId: i.productId,
                  title: i.title,
                  price: i.price,
                  quantity: i.quantity,
                  imageUrl: i.imageUrl,
                ))
            .toList(),
      );

  Map<String, dynamic> toFirestore() => {
        'items': items.map((i) => CartItemModel(
              productId: i.productId,
              title: i.title,
              price: i.price,
              quantity: i.quantity,
              imageUrl: i.imageUrl,
            ).toMap()).toList(),
      };
}
