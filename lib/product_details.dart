import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firestore_service.dart';
import 'wishlist_data.dart';

class ProductDetailPage extends StatefulWidget {
  final String name;
  final String price; // ✅ BACK TO STRING
  final String image;

  const ProductDetailPage({
    super.key,
    required this.name,
    required this.price,
    required this.image,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final FirestoreService _firestoreService = FirestoreService();
  int quantity = 1;
  String selectedSize = "M";
  bool isFavorite = false;
  String? detectedCategory;

  @override
  void initState() {
    super.initState();
    isFavorite = WishlistData.wishlistItems.any(
      (item) => item["name"] == widget.name,
    );

    final nameLower = widget.name.toLowerCase();
    final imgLower = widget.image.toLowerCase();
    if (nameLower.contains('shoe') ||
        nameLower.contains('heel') ||
        nameLower.contains('sneaker') ||
        nameLower.contains('boot') ||
        imgLower.contains('shoes') ||
        imgLower.contains('shoe')) {
      detectedCategory = 'Shoes';
    } else if (nameLower.contains('bag') ||
        nameLower.contains('purse') ||
        nameLower.contains('clutch') ||
        nameLower.contains('handbag') ||
        imgLower.contains('bags') ||
        imgLower.contains('bag')) {
      detectedCategory = 'Bags';
    } else {
      detectedCategory = 'Dresses';
    }

    // Query database asynchronously to make sure it matches Firestore backend
    FirebaseFirestore.instance
        .collection('products')
        .where('name', isEqualTo: widget.name)
        .get()
        .then((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        final dbCat = snapshot.docs.first.data()['category'] as String?;
        if (dbCat != null && mounted) {
          setState(() {
            detectedCategory = dbCat;
            _setDefaultSize();
          });
        }
      }
    });

    _setDefaultSize();
  }

  void _setDefaultSize() {
    final cat = detectedCategory?.toLowerCase() ?? '';
    if (cat == 'shoes') {
      selectedSize = "38";
    } else {
      selectedSize = "M";
    }
  }

  List<String> getSizeOptions() {
    final cat = detectedCategory?.toLowerCase() ?? '';
    if (cat == 'shoes') {
      return ["36", "37", "38", "39", "40"];
    } else {
      return ["S", "M", "L", "XL"];
    }
  }

  void addToCart() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await _firestoreService.addToCart(user.uid, {
      "name": widget.name,
      "price": widget.price,
      "image": widget.image,
      "quantity": quantity,
      if (detectedCategory?.toLowerCase() != 'bags') "size": selectedSize,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${widget.name} added to cart"),
        backgroundColor: Colors.black,
      ),
    );
  }

  void toggleWishlist() {
    setState(() {
      isFavorite = !isFavorite;
    });

    if (isFavorite) {
      if (!WishlistData.wishlistItems.any(
        (item) => item["name"] == widget.name,
      )) {
        WishlistData.wishlistItems.add({
          "name": widget.name,
          "price": widget.price,
          "image": widget.image,
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Added to Wishlist"),
          backgroundColor: Colors.black,
        ),
      );
    } else {
      WishlistData.wishlistItems.removeWhere(
        (item) => item["name"] == widget.name,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Removed from Wishlist"),
          backgroundColor: Colors.black,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            onPressed: toggleWishlist,
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.asset(
                  widget.image,
                  height: 350,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 20),
              Text(widget.name,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              // ✅ ORIGINAL PRICE DISPLAY
              Text(widget.price, style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 20),
              if (detectedCategory?.toLowerCase() != 'bags') ...[
                const Text("Size",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Row(
                  children: getSizeOptions().map((size) {
                    bool isSelected = selectedSize == size;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedSize = size;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.black : Colors.white,
                          border: Border.all(color: Colors.black),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(size,
                            style: TextStyle(
                                color:
                                    isSelected ? Colors.white : Colors.black)),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
              ],
              const Text("Quantity",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Row(
                children: [
                  IconButton(
                      onPressed: () {
                        if (quantity > 1)
                          setState(() {
                            quantity--;
                          });
                      },
                      icon: const Icon(Icons.remove)),
                  Text("$quantity", style: const TextStyle(fontSize: 18)),
                  IconButton(
                      onPressed: () {
                        setState(() {
                          quantity++;
                        });
                      },
                      icon: const Icon(Icons.add)),
                ],
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: addToCart,
                child: const Text("Add to Cart"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
