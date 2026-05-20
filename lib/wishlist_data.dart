import 'dart:collection';
import 'package:flutter/material.dart';

import 'home_page.dart';
import 'wishlist_page.dart';
import 'cart_page.dart';
import 'profile_page.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firestore_service.dart';

class WishlistData {
  static final ObservableWishlistList wishlistItems = ObservableWishlistList();

  static ValueNotifier<int> get countNotifier => ObservableWishlistList.countNotifier;
}

class ObservableWishlistList extends ListBase<Map<String, dynamic>> {
  final List<Map<String, dynamic>> _innerList = [];
  static final ValueNotifier<int> countNotifier = ValueNotifier<int>(0);

  @override
  int get length => _innerList.length;

  @override
  set length(int newLength) {
    _innerList.length = newLength;
    countNotifier.value = _innerList.length;
  }

  @override
  Map<String, dynamic> operator [](int index) => _innerList[index];

  @override
  void operator []=(int index, Map<String, dynamic> value) {
    _innerList[index] = value;
  }

  @override
  void add(Map<String, dynamic> element) {
    _innerList.add(element);
    countNotifier.value = _innerList.length;
  }

  @override
  void addAll(Iterable<Map<String, dynamic>> iterable) {
    _innerList.addAll(iterable);
    countNotifier.value = _innerList.length;
  }

  @override
  bool remove(Object? element) {
    final result = _innerList.remove(element);
    countNotifier.value = _innerList.length;
    return result;
  }

  @override
  Map<String, dynamic> removeAt(int index) {
    final result = _innerList.removeAt(index);
    countNotifier.value = _innerList.length;
    return result;
  }

  @override
  void removeWhere(bool Function(Map<String, dynamic> element) test) {
    _innerList.removeWhere(test);
    countNotifier.value = _innerList.length;
  }

  @override
  void clear() {
    _innerList.clear();
    countNotifier.value = 0;
  }
}

class VelouraBottomNavigationBar extends StatelessWidget {
  final int currentIndex;

  const VelouraBottomNavigationBar({
    super.key,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.black,
      unselectedItemColor: Colors.grey,
      backgroundColor: Colors.white,
      currentIndex: currentIndex,
      onTap: (index) {
        if (index == currentIndex) return;

        switch (index) {
          case 0:
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
            );
            break;
          case 1:
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const WishlistPage()),
            );
            break;
          case 2:
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const CartPage()),
            );
            break;
          case 3:
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ProfilePage()),
            );
            break;
        }
      },
      items: [
        const BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: "Home",
        ),
        BottomNavigationBarItem(
          icon: ValueListenableBuilder<int>(
            valueListenable: WishlistData.countNotifier,
            builder: (context, wishlistCount, _) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(currentIndex == 1 ? Icons.favorite : Icons.favorite_border),
                  if (wishlistCount > 0)
                    Positioned(
                      right: -8,
                      top: -8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Center(
                          child: Text(
                            '$wishlistCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          label: "Wishlist",
        ),
        BottomNavigationBarItem(
          icon: userId == null
              ? const Icon(Icons.shopping_bag_outlined)
              : StreamBuilder<QuerySnapshot>(
                  stream: FirestoreService().getCartItems(userId),
                  builder: (context, snapshot) {
                    final cartDocs = snapshot.data?.docs ?? [];
                    int cartCount = 0;
                    for (var doc in cartDocs) {
                      final data = doc.data() as Map<String, dynamic>;
                      int qty = (data['quantity'] is int)
                          ? data['quantity']
                          : int.tryParse(data['quantity'].toString()) ?? 1;
                      cartCount += qty;
                    }

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Icon(currentIndex == 2 ? Icons.shopping_bag : Icons.shopping_bag_outlined),
                        if (cartCount > 0)
                          Positioned(
                            right: -8,
                            top: -8,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 1),
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 16,
                                minHeight: 16,
                              ),
                              child: Center(
                                child: Text(
                                  '$cartCount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
          label: "Cart",
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: "Profile",
        ),
      ],
    );
  }
}
