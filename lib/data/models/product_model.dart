import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/product_entity.dart';

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.title,
    super.description,
    required super.price,
    super.comparePrice,
    super.images,
    required super.categoryId,
    super.stock,
    super.rating,
    super.featured,
    required super.createdAt,
  });

  factory ProductModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ProductModel(
      id: data['id'] ?? doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      comparePrice: (data['comparePrice'] ?? 0).toDouble(),
      images: List<String>.from(data['images'] ?? []),
      categoryId: data['categoryId'] ?? '',
      stock: (data['stock'] ?? 0).toInt(),
      rating: (data['rating'] ?? 0).toDouble(),
      featured: data['featured'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory ProductModel.fromEntity(ProductEntity entity) => ProductModel(
        id: entity.id,
        title: entity.title,
        description: entity.description,
        price: entity.price,
        comparePrice: entity.comparePrice,
        images: entity.images,
        categoryId: entity.categoryId,
        stock: entity.stock,
        rating: entity.rating,
        featured: entity.featured,
        createdAt: entity.createdAt,
      );

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'title': title,
        'description': description,
        'price': price,
        'comparePrice': comparePrice,
        'images': images,
        'categoryId': categoryId,
        'stock': stock,
        'rating': rating,
        'featured': featured,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}
