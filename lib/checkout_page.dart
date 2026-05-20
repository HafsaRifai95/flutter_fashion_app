import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firestore_service.dart';
import 'home_page.dart';
import 'cart_page.dart';
import 'profile_page.dart';
import 'wishlist_data.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final FirestoreService _fs = FirestoreService();
  String paymentMethod = "Cash on delivery";
  String? selectedAddressId;

  String get userId => FirebaseAuth.instance.currentUser!.uid;

  // ── Show saved address picker dialog bottom sheet ──
  void _showAddressSelectorSheet(BuildContext context, List<DocumentSnapshot> docs) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: Colors.white,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Select Shipping Address",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: docs.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (ctx, index) {
                          final doc = docs[index];
                          final d = doc.data() as Map<String, dynamic>;

                          return RadioListTile<String>(
                            value: doc.id,
                            groupValue: selectedAddressId,
                            title: Text(
                              d['name'] ?? '',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(d['address'] ?? ''),
                                Text("${d['city'] ?? ''} ${d['zip'] ?? ''}".trim()),
                                Text(d['phone'] ?? ''),
                              ],
                            ),
                            activeColor: Colors.black,
                            onChanged: (val) {
                              setState(() {
                                selectedAddressId = val;
                              });
                              Navigator.pop(ctx);
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _showAddAddressSheet(context);
                        },
                        icon: const Icon(Icons.add, color: Colors.black),
                        label: const Text("ADD NEW ADDRESS", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.black),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ── Show bottom sheet to add a new address directly to Firestore ──
  void _showAddAddressSheet(BuildContext parentContext) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final cityCtrl = TextEditingController();
    final zipCtrl = TextEditingController();

    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFFF5F5F5),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const Text(
                        'Add New Address',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _sheetField(nameCtrl, 'Full Name', Icons.person_outline,
                          validator: (v) =>
                              v == null || v.trim().isEmpty ? 'Required' : null),
                      const SizedBox(height: 12),
                      _sheetField(phoneCtrl, 'Phone', Icons.phone_outlined,
                          keyboard: TextInputType.phone,
                          validator: (v) =>
                              v == null || v.trim().isEmpty ? 'Required' : null),
                      const SizedBox(height: 12),
                      _sheetField(
                          addressCtrl, 'Street Address', Icons.home_outlined,
                          maxLines: 2,
                          validator: (v) =>
                              v == null || v.trim().isEmpty ? 'Required' : null),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _sheetField(
                                cityCtrl, 'City', Icons.location_city_outlined),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _sheetField(
                                zipCtrl, 'ZIP Code', Icons.pin_outlined,
                                keyboard: TextInputType.number),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  if (!formKey.currentState!.validate()) return;
                                  setSheetState(() => isSaving = true);

                                  final data = {
                                    'name': nameCtrl.text.trim(),
                                    'phone': phoneCtrl.text.trim(),
                                    'address': addressCtrl.text.trim(),
                                    'city': cityCtrl.text.trim(),
                                    'zip': zipCtrl.text.trim(),
                                  };

                                  try {
                                    final newDocRef = await _fs.addAddress(userId, data);
                                    setState(() {
                                      selectedAddressId = newDocRef.id;
                                    });
                                    if (ctx.mounted) Navigator.pop(ctx);
                                  } catch (e) {
                                    if (ctx.mounted) {
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(content: Text('Error: $e')),
                                      );
                                    }
                                  } finally {
                                    setSheetState(() => isSaving = false);
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          child: isSaving
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'ADD ADDRESS',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _sheetField(
    TextEditingController controller,
    String label,
    IconData icon, {
    String? Function(String?)? validator,
    TextInputType keyboard = TextInputType.text,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboard,
        maxLines: maxLines,
        style: const TextStyle(fontSize: 15),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.black54, fontSize: 14),
          prefixIcon: Icon(icon, color: Colors.black87),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
        ),
      ),
    );
  }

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
              builder: (context, cartSnapshot) {
                final cartDocs = cartSnapshot.data?.docs ?? [];

                // Calculate subtotal from Firestore cart
                double subtotal = 0;
                List<Map<String, dynamic>> cartItems = [];
                for (var doc in cartDocs) {
                  final data = doc.data() as Map<String, dynamic>;
                  cartItems.add(data);
                  String priceText = data['price'].toString().replaceAll('Rs.', '').replaceAll(',', '').trim();
                  double price = double.tryParse(priceText) ?? 0;
                  int qty = (data['quantity'] is int) ? data['quantity'] : int.tryParse(data['quantity'].toString()) ?? 1;
                  subtotal += price * qty;
                }

                double delivery = cartDocs.isEmpty ? 0 : 350;
                double total = subtotal + delivery;

                return StreamBuilder<QuerySnapshot>(
                  stream: _fs.getAddresses(userId),
                  builder: (context, addressSnapshot) {
                    final addressDocs = addressSnapshot.data?.docs ?? [];

                    DocumentSnapshot? selectedDoc;
                    if (addressDocs.isNotEmpty) {
                      if (selectedAddressId != null && addressDocs.any((d) => d.id == selectedAddressId)) {
                        selectedDoc = addressDocs.firstWhere((d) => d.id == selectedAddressId);
                      } else {
                        selectedDoc = addressDocs.first;
                      }
                    }

                    return ListView(
                      children: [
                        // TOP BAR
                        Row(
                          children: [
                            IconButton(onPressed: () { Navigator.pop(context); }, icon: const Icon(Icons.arrow_back)),
                            const Expanded(child: Center(child: Text("CheckOut", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)))),
                            const SizedBox(width: 48),
                          ],
                        ),
                        const SizedBox(height: 20),
                        const Text("Delivery Details", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 15),

                        // Delivery details conditional render
                        if (addressDocs.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.02),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.location_off_outlined, size: 48, color: Colors.grey.shade400),
                                const SizedBox(height: 10),
                                const Text(
                                  "No shipping addresses saved yet",
                                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  onPressed: () => _showAddAddressSheet(context),
                                  icon: const Icon(Icons.add, size: 18),
                                  label: const Text("ADD SHIPPING ADDRESS"),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.black,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else ...[
                          Builder(
                            builder: (context) {
                              final d = selectedDoc!.data() as Map<String, dynamic>;
                              return Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(Icons.location_on, color: Colors.black87),
                                            const SizedBox(width: 8),
                                            Text(
                                              d['name'] ?? '',
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                            ),
                                          ],
                                        ),
                                        TextButton(
                                          onPressed: () => _showAddressSelectorSheet(context, addressDocs),
                                          style: TextButton.styleFrom(
                                            foregroundColor: Colors.blue.shade700,
                                            textStyle: const TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                          child: const Text("Change"),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      d['address'] ?? '',
                                      style: const TextStyle(color: Colors.black87, fontSize: 15),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "${d['city'] ?? ''} ${d['zip'] ?? ''}".trim(),
                                      style: const TextStyle(color: Colors.black54, fontSize: 14),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      d['phone'] ?? '',
                                      style: const TextStyle(color: Colors.black54, fontSize: 14),
                                    ),
                                  ],
                                ),
                              );
                            }
                          ),
                        ],

                        const SizedBox(height: 25),
                        const Text("Payment Method", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Column(
                            children: [
                              RadioListTile<String>(
                                value: "Cash on delivery", groupValue: paymentMethod,
                                activeColor: Colors.black,
                                onChanged: (value) { setState(() { paymentMethod = value!; }); },
                                title: const Text("Cash on delivery", style: TextStyle(fontWeight: FontWeight.w500)),
                              ),
                              const Divider(height: 1),
                              RadioListTile<String>(
                                value: "Card", groupValue: paymentMethod,
                                activeColor: Colors.black,
                                onChanged: (value) { setState(() { paymentMethod = value!; }); },
                                title: const Text("Card", style: TextStyle(fontWeight: FontWeight.w500)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 25),
                        const Text("Order Summary", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Column(
                            children: [
                              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Subtotal", style: TextStyle(color: Colors.black54)), Text("Rs. ${subtotal.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.w500))]),
                              const SizedBox(height: 12),
                              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Delivery", style: TextStyle(color: Colors.black54)), Text("Rs. ${delivery.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.w500))]),
                              const Divider(height: 30),
                              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                const Text("Total", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                Text("Rs. ${total.toStringAsFixed(0)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.red)),
                              ]),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 55),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                            elevation: 0,
                          ),
                          onPressed: () async {
                            if (cartItems.isEmpty) return;
                            if (selectedDoc == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Please select or add a shipping address first")),
                              );
                              return;
                            }
                            
                            final shippingAddress = selectedDoc.data() as Map<String, dynamic>;

                            await _fs.placeOrder(
                              userId,
                              cartItems,
                              total,
                              shippingAddress: shippingAddress,
                            );
                            await _fs.clearCart(userId);
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Order Placed Successfully")));
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
                          },
                          child: const Text("Place Order", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    );
                  },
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
