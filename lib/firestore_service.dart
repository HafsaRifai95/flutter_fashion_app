import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final _firestore = FirebaseFirestore.instance;

  // ── Products ──

  /// Stream all products
  Stream<QuerySnapshot> getProducts() {
    return _firestore.collection('products').snapshots();
  }

  /// Stream products filtered by category
  Stream<QuerySnapshot> getProductsByCategory(String category) {
    return _firestore
        .collection('products')
        .where('category', isEqualTo: category)
        .snapshots();
  }

  // ── Cart (per-user subcollection) ──

  /// Stream cart items for a user
  Stream<QuerySnapshot> getCartItems(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .snapshots();
  }

  /// Add an item to the user's cart
  Future<void> addToCart(String userId, Map<String, dynamic> item) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .add(item);
  }

  /// Remove a cart item by document ID
  Future<void> removeFromCart(String userId, String docId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc(docId)
        .delete();
  }

  /// Update the quantity of a cart item
  Future<void> updateCartQuantity(
      String userId, String docId, int quantity) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc(docId)
        .update({'quantity': quantity});
  }

  /// Clear all cart items for a user
  Future<void> clearCart(String userId) async {
    final cartSnapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .get();

    for (final doc in cartSnapshot.docs) {
      await doc.reference.delete();
    }
  }

  // ── Orders (per-user subcollection) ──

  /// Place an order for a user
  Future<void> placeOrder(
      String userId, List<Map<String, dynamic>> items, double total, {Map<String, dynamic>? shippingAddress}) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('orders')
        .add({
      'items': items,
      'total': total,
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'Placed',
      if (shippingAddress != null) 'shippingAddress': shippingAddress,
    });
  }

  /// Stream all orders for a user
  Stream<QuerySnapshot> getOrders(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // ── User Profile ──

  /// Stream user profile document
  Stream<DocumentSnapshot> getUserProfile(String userId) {
    return _firestore.collection('users').doc(userId).snapshots();
  }

  /// Update user profile fields (merge to keep existing data)
  Future<void> updateUserProfile(
      String userId, Map<String, dynamic> data) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .set(data, SetOptions(merge: true));
  }

  // ── Addresses (per-user subcollection) ──

  /// Stream all addresses for a user
  Stream<QuerySnapshot> getAddresses(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .snapshots();
  }

  /// Add a new address
  Future<DocumentReference<Map<String, dynamic>>> addAddress(String userId, Map<String, dynamic> data) async {
    return await _firestore
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .add(data);
  }

  /// Update an existing address
  Future<void> updateAddress(
      String userId, String docId, Map<String, dynamic> data) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .doc(docId)
        .update(data);
  }

  /// Delete an address
  Future<void> deleteAddress(String userId, String docId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .doc(docId)
        .delete();
  }

  // ── Wishlist (per-user subcollection) ──

  /// Stream wishlist items for a user
  Stream<QuerySnapshot> getWishlistItems(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .snapshots();
  }

  /// Add item to wishlist
  Future<void> addToWishlist(
      String userId, Map<String, dynamic> item) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .add(item);
  }

  /// Remove a wishlist item by document ID
  Future<void> removeFromWishlist(String userId, String docId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .doc(docId)
        .delete();
  }

  /// Remove a wishlist item by product name
  Future<void> removeFromWishlistByName(
      String userId, String productName) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .where('name', isEqualTo: productName)
        .get();
    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  /// Check if a product is in the wishlist
  Future<bool> isInWishlist(String userId, String productName) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .where('name', isEqualTo: productName)
        .get();
    return snapshot.docs.isNotEmpty;
  }
}

