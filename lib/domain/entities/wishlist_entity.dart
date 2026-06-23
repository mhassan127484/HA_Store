class WishlistEntity {
  final String userId;
  final List<String> products;

  const WishlistEntity({
    required this.userId,
    this.products = const [],
  });
}
