import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/firestore_constants.dart';

/// Call [FirestoreSchemaService.seed()] once on first launch to
/// initialize all Firestore collections with their schema structure.
class FirestoreSchemaService {
  FirestoreSchemaService._();
  static final FirestoreSchemaService instance = FirestoreSchemaService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> seed() async {
    await Future.wait([
      _seedIfEmpty(
        collection: FirestoreCollections.products,
        docId: 'sample_product',
        data: {
          'id': 'sample_product',
          'title': 'Sample Product',
          'description': '',
          'price': 0.0,
          'comparePrice': 0.0,
          'images': <String>[],
          'categoryId': '',
          'stock': 0,
          'rating': 0.0,
          'featured': false,
          'createdAt': FieldValue.serverTimestamp(),
        },
      ),
      _seedIfEmpty(
        collection: FirestoreCollections.categories,
        docId: 'sample_category',
        data: {
          'id': 'sample_category',
          'name': 'Sample Category',
          'imageUrl': '',
        },
      ),
    ]);
  }

  /// Creates [data] at [collection]/[docId] only when the collection is empty.
  Future<void> _seedIfEmpty({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    final snap = await _db.collection(collection).limit(1).get();
    if (snap.docs.isEmpty) {
      await _db.collection(collection).doc(docId).set(data);
    }
  }

  // ── users ──────────────────────────────────────────────────────────────────

  Future<void> createUser(String uid, Map<String, dynamic> data) =>
      _db.collection(FirestoreCollections.users).doc(uid).set({
        'uid': uid,
        'name': '',
        'email': '',
        'photoUrl': '',
        'phoneNumber': '',
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        ...data,
      }, SetOptions(merge: true));

  Future<DocumentSnapshot<Map<String, dynamic>>> getUser(String uid) =>
      _db.collection(FirestoreCollections.users).doc(uid).get();

  // ── products ───────────────────────────────────────────────────────────────

  Stream<QuerySnapshot<Map<String, dynamic>>> watchProducts({
    String? categoryId,
    bool? featured,
  }) {
    Query<Map<String, dynamic>> query =
        _db.collection(FirestoreCollections.products);
    if (categoryId != null) query = query.where('categoryId', isEqualTo: categoryId);
    if (featured != null) query = query.where('featured', isEqualTo: featured);
    return query.snapshots();
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> getProduct(String id) =>
      _db.collection(FirestoreCollections.products).doc(id).get();

  // ── categories ─────────────────────────────────────────────────────────────

  Stream<QuerySnapshot<Map<String, dynamic>>> watchCategories() =>
      _db.collection(FirestoreCollections.categories).snapshots();

  // ── orders ─────────────────────────────────────────────────────────────────

  Future<void> createOrder(Map<String, dynamic> data) async {
    final ref = _db.collection(FirestoreCollections.orders).doc();
    await ref.set({
      'orderId': ref.id,
      'userId': '',
      'products': <Map<String, dynamic>>[],
      'subtotal': 0.0,
      'shipping': 0.0,
      'tax': 0.0,
      'total': 0.0,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      ...data,
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchUserOrders(String userId) =>
      _db
          .collection(FirestoreCollections.orders)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .snapshots();

  // ── wishlist ───────────────────────────────────────────────────────────────

  Future<void> addToWishlist(String userId, String productId) =>
      _db.collection(FirestoreCollections.wishlist).doc(userId).set(
    {'products': FieldValue.arrayUnion([productId])},
    SetOptions(merge: true),
  );

  Future<void> removeFromWishlist(String userId, String productId) =>
      _db.collection(FirestoreCollections.wishlist).doc(userId).update(
    {'products': FieldValue.arrayRemove([productId])},
  );

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchWishlist(String userId) =>
      _db.collection(FirestoreCollections.wishlist).doc(userId).snapshots();

  // ── cart ───────────────────────────────────────────────────────────────────

  Future<void> updateCart(String userId, List<Map<String, dynamic>> items) =>
      _db
          .collection(FirestoreCollections.cart)
          .doc(userId)
          .set({'items': items}, SetOptions(merge: true));

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchCart(String userId) =>
      _db.collection(FirestoreCollections.cart).doc(userId).snapshots();

  Future<void> clearCart(String userId) =>
      _db.collection(FirestoreCollections.cart).doc(userId).set({'items': []});
}
