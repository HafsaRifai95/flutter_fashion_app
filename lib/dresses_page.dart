import 'package:flutter/material.dart';
import 'product_details.dart';
import 'home_page.dart';
import 'cart_page.dart';
import 'profile_page.dart';

class DressesPage extends StatefulWidget {
  const DressesPage({super.key});

  @override
  State<DressesPage> createState() => _DressesPageState();
}

class _DressesPageState extends State<DressesPage> {
  final List<Map<String, String>> products = [
    {"name": "Pastel Shirt", "price": "Rs.2,600", "image": "assets/shirt.jpg"},
    {
      "name": "Denim Skirt",
      "price": "Rs.5,200",
      "image": "assets/denim skirt.jpg",
    },
    {
      "name": "Wide-leg Denim",
      "price": "Rs.5,500",
      "image": "assets/denimss.jpg",
    },
    {
      "name": "Pink Shirt with white trouser",
      "price": "Rs.7,000",
      "image": "assets/dress pic.jpg",
    },
    {
      "name": "Crew Neck T-shirt",
      "price": "Rs.2,500",
      "image": "assets/sort sleeve tshirt.jpg",
    },
    {
      "name": "Floral Dress",
      "price": "Rs.3,500",
      "image": "assets/girls floral dress.jpg",
    },
    {
      "name": "linen white frock",
      "price": "Rs.5,000",
      "image": "assets/linene white frock.jpg",
    },
    {
      "name": "check shirt",
      "price": "Rs.3,200",
      "image": "assets/check shirt.jpg",
    },
  ];

  String searchText = "";

  @override
  Widget build(BuildContext context) {
    final filteredProducts = products.where((product) {
      final name = product["name"]!.toLowerCase();
      return name.contains(searchText.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const HomePage(),
              ),
            );
          } else if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const CartPage(),
              ),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ProfilePage(),
              ),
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
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          "Dresses",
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

                TextField(
                  onChanged: (value) {
                    setState(() {
                      searchText = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "Search products",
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
                                    builder: (context) => ProductDetailPage(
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
                                      height: 200,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Text(
                                    product["name"]!,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),

                                  const SizedBox(height: 4),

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
