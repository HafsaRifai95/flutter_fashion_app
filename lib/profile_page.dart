import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firestore_service.dart';
import 'home_page.dart';
import 'cart_page.dart';
import 'login_page.dart';
import 'orders_page.dart';
import 'edit_profile_page.dart';
import 'address_page.dart';
import 'wishlist_data.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final FirestoreService _fs = FirestoreService();

  String get userId => FirebaseAuth.instance.currentUser!.uid;

  void logout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _fs.getUserProfile(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data?.data() as Map<String, dynamic>? ?? {};
          final username = data['username'] ?? '';
          final email = data['email'] ?? '';

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ListView(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.black,
                      child: Icon(Icons.person, size: 70, color: Colors.white),
                    ),
                    const SizedBox(height: 15),
                    Center(
                      child: Text(
                        username.isEmpty ? "No Name" : username,
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Center(
                      child: Text(
                        email.isEmpty ? "No Email" : email,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                    const SizedBox(height: 30),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfilePage()));
                      },
                      child: buildTile(Icons.person, "Edit Profile"),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const OrdersPage()));
                      },
                      child: buildTile(Icons.shopping_bag, "My Orders"),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const AddressPage()));
                      },
                      child: buildTile(Icons.location_on, "Address"),
                    ),
                    // Logout (REAL FUNCTION)
                    GestureDetector(
                      onTap: logout,
                      child: buildTile(Icons.logout, "Log Out"),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: const VelouraBottomNavigationBar(currentIndex: 3),
    );
  }

  Widget buildTile(IconData icon, String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 18),
      decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 15),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 18))),
          const Icon(Icons.arrow_forward_ios, size: 18),
        ],
      ),
    );
  }
}
