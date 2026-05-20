import 'package:flutter/material.dart';
import 'wishlist_data.dart';

class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Wishlist", style: TextStyle(fontWeight: FontWeight.bold)),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      bottomNavigationBar: const VelouraBottomNavigationBar(currentIndex: 1),
      body: WishlistData.wishlistItems.isEmpty
          ? const Center(
              child: Text(
                "Your wishlist is empty",
              ),
            )
          : ListView.builder(
              itemCount: WishlistData.wishlistItems.length,
              itemBuilder: (context, index) {
                final item = WishlistData.wishlistItems[index];

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    leading: Image.asset(
                      item["image"]!,
                      width: 50,
                      fit: BoxFit.cover,
                    ),
                    title: Text(item["name"]!),
                    subtitle: Text(item["price"]!),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        setState(() {
                          WishlistData.wishlistItems.removeAt(index);
                        });
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
