import 'package:flutter/material.dart';
import 'product_details.dart';
import 'home_page.dart';
import 'cart_page.dart';
import 'profile_page.dart';

class ShoesPage extends StatefulWidget {
  const ShoesPage({super.key});

  @override
  State<ShoesPage> createState() => _ShoesPageState();
}

class _ShoesPageState extends State<ShoesPage> {
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, String>> products = [
    {
      "name": "sports Shoes",
      "price": "Rs.4,500",
      "image": "assets/sports shoe.jpg",
    },
    {
      "name": "Women white sneakers",
      "price": "Rs.5,200",
      "image": "assets/womens white shoe.jpg",
    },
    {
      "name": "british style mens shoe",
      "price": "Rs.6,000",
      "image": "assets/british style mens shoe.jpg",
    },
    {
      "name": "mens black leather shoe",
      "price": "Rs.3,200",
      "image": "assets/black leather mens.jpg",
    },
    {
      "name": "black heels",
      "price": "Rs.4,200",
      "image": "assets/black heels.jpg",
    },
    {
      "name": "boot shoes",
      "price": "Rs.3,500",
      "image": "assets/boot shoes.jpg",
    },
    {
      "name": "elegant beige sandals",
      "price": "Rs.2,600",
      "image": "assets/elegant beinge sandal.jpg",
    },
    {
      "name": "casual canvas shoe",
      "price": "Rs.5,000",
      "image": "assets/casual canvas.jpg",
    },
  ];

  String searchText = "";

  @override
  Widget build(BuildContext context) {
    final filteredProducts = products.where((product) {
      return product["name"]!
          .toLowerCase()
          .contains(searchText.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
            );
          } else if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartPage()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfilePage()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: "Cart",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context),
                    ),

                    const Expanded(
                      child: Center(
                        child: Text(
                          "Shoes",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 48),
                  ],
                ),

                const SizedBox(height: 10),

                // SEARCH BAR
                TextField(
                  controller: searchController,
                  onChanged: (value) {
                    setState(() {
                      searchText = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "Search shoes",
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Expanded(
                  child: filteredProducts.isEmpty
                      ? const Center(
                          child: Text(
                            "No products found",
                            style: TextStyle(fontSize: 18),
                          ),
                        )
                      : GridView.builder(
                          itemCount: filteredProducts.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 15,
                            mainAxisSpacing: 15,
                            childAspectRatio: 0.72,
                          ),
                          itemBuilder: (context, index) {
                            final product = filteredProducts[index];

                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ProductDetailPage(
                                      name: product["name"]!,
                                      price: product["price"]!,
                                      image: product["image"]!,
                                    ),
                                  ),
                                );
                              },

                              child: Column(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(15),
                                    child: Image.asset(
                                      product["image"]!,
                                      height: 180,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Text(
                                    product["name"]!,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),

                                  Text(product["price"]!),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
