import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firestore_service.dart';
import 'home_page.dart';
import 'checkout_page.dart';
import 'profile_page.dart';
import 'wishlist_data.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final FirestoreService _fs = FirestoreService();

  String get userId => FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: StreamBuilder<QuerySnapshot>(
              stream: _fs.getCartItems(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final cartDocs = snapshot.data?.docs ?? [];

                // Calculate subtotal
                double subtotal = 0;
                for (var doc in cartDocs) {
                  final data = doc.data() as Map<String, dynamic>;
                  String priceText = data['price'].toString().replaceAll('Rs.', '').replaceAll(',', '').trim();
                  double price = double.tryParse(priceText) ?? 0;
                  int qty = (data['quantity'] is int) ? data['quantity'] : int.tryParse(data['quantity'].toString()) ?? 1;
                  subtotal += price * qty;
                }

                return Column(
                  children: [
                    const SizedBox(height: 10),
                    const Text("Cart", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    Expanded(
                      child: cartDocs.isEmpty
                          ? const Center(child: Text("Your Cart is Empty"))
                          : ListView.builder(
                              itemCount: cartDocs.length,
                              itemBuilder: (context, index) {
                                final doc = cartDocs[index];
                                final item = doc.data() as Map<String, dynamic>;
                                int qty = (item['quantity'] is int) ? item['quantity'] : int.tryParse(item['quantity'].toString()) ?? 1;

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 15),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                                  child: Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.asset(item['image'] ?? '', width: 80, height: 80, fit: BoxFit.cover),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(item['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                                            const SizedBox(height: 5),
                                            Text("Rs. ${item['price']}"),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                GestureDetector(
                                                  onTap: () { if (qty > 1) _fs.updateCartQuantity(userId, doc.id, qty - 1); },
                                                  child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(6)), child: const Icon(Icons.remove)),
                                                ),
                                                Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text("$qty", style: const TextStyle(fontWeight: FontWeight.bold))),
                                                GestureDetector(
                                                  onTap: () { _fs.updateCartQuantity(userId, doc.id, qty + 1); },
                                                  child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(6)), child: const Icon(Icons.add, color: Colors.white)),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () { _fs.removeFromCart(userId, doc.id); },
                                        icon: const Icon(Icons.close, color: Colors.red),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    const Divider(),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Subtotal"), Text("Rs. ${subtotal.toStringAsFixed(0)}")]),
                    const SizedBox(height: 10),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text("Total", style: TextStyle(fontWeight: FontWeight.bold)),
                      Text("Rs. ${subtotal.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                    ]),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.black, minimumSize: const Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                      onPressed: () { Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckoutPage())); },
                      child: const Text("Checkout"),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
      bottomNavigationBar: const VelouraBottomNavigationBar(currentIndex: 2),
    );
  }
}
