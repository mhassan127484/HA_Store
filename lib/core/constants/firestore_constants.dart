class FirestoreCollections {
  static const String users = 'users';
  static const String products = 'products';
  static const String categories = 'categories';
  static const String orders = 'orders';
  static const String wishlist = 'wishlist';
  static const String cart = 'cart';
}

class FirestoreFields {
  // users
  static const String uid = 'uid';
  static const String name = 'name';
  static const String email = 'email';
  static const String photoUrl = 'photoUrl';
  static const String phoneNumber = 'phoneNumber';
  static const String isActive = 'isActive';
  static const String createdAt = 'createdAt';
  static const String updatedAt = 'updatedAt';

  // products
  static const String id = 'id';
  static const String title = 'title';
  static const String description = 'description';
  static const String price = 'price';
  static const String comparePrice = 'comparePrice';
  static const String images = 'images';
  static const String categoryId = 'categoryId';
  static const String stock = 'stock';
  static const String rating = 'rating';
  static const String featured = 'featured';

  // orders
  static const String orderId = 'orderId';
  static const String userId = 'userId';
  static const String products = 'products';
  static const String subtotal = 'subtotal';
  static const String shipping = 'shipping';
  static const String tax = 'tax';
  static const String total = 'total';
  static const String status = 'status';

  // wishlist / cart
  static const String items = 'items';

  // shared
  static const String imageUrl = 'imageUrl';
  static const String productId = 'productId';
  static const String quantity = 'quantity';
}
