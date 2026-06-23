import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/wishlist_entity.dart';

class WishlistModel extends WishlistEntity {
  const WishlistModel({
    required super.userId,
    super.products,
  });

  factory WishlistModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return WishlistModel(
      userId: doc.id,
      products: List<String>.from(data['products'] ?? []),
    );
  }

  factory WishlistModel.fromEntity(WishlistEntity entity) => WishlistModel(
        userId: entity.userId,
        products: entity.products,
      );

  Map<String, dynamic> toFirestore() => {
        'products': products,
      };
}
