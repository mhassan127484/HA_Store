class ProductEntity {
  final String id;
  final String title;
  final String description;
  final double price;
  final double comparePrice;
  final List<String> images;
  final String categoryId;
  final int stock;
  final double rating;
  final bool featured;
  final DateTime createdAt;

  const ProductEntity({
    required this.id,
    required this.title,
    this.description = '',
    required this.price,
    this.comparePrice = 0,
    this.images = const [],
    required this.categoryId,
    this.stock = 0,
    this.rating = 0,
    this.featured = false,
    required this.createdAt,
  });
}
