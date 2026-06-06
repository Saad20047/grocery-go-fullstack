import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/cart_controller.dart';
import '../api/api_service.dart';
import 'product_details_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = "All";
  List<dynamic> allProducts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  void loadProducts() async {
    setState(() => isLoading = true);
    var products = await ApiService.fetchProducts();
    
    // DEBUG: Look at your Debug Console for this print. 
    // It shows exactly what the API sent.
    print("API DEBUG: Loaded ${products.length} products."); 
    if (products.isNotEmpty) {
      print("API DEBUG: Sample product data: ${products[0]}");
    }

    if (mounted) {
      setState(() {
        allProducts = products;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Robust Filtering Logic: 
    // 1. Checks if 'cat' exists.
    // 2. Converts both to lowercase to avoid case-sensitivity issues (Fruits vs fruits).
    List filteredProducts = selectedCategory == "All"
        ? allProducts
        : allProducts.where((p) {
            final productCat = (p['cat'] ?? "").toString().toLowerCase();
            return productCat == selectedCategory.toLowerCase();
          }).toList();

    return isLoading
        ? const Center(child: CircularProgressIndicator(color: Colors.green))
        : Column(
            children: [
              // Category Filter Bar
              Container(
                height: 60,
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: ["All", "Fruits", "Dairy", "Veggies", "Meat"].map((cat) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: selectedCategory == cat,
                        onSelected: (bool selected) => setState(() => selectedCategory = cat),
                        selectedColor: Colors.green,
                        labelStyle: TextStyle(color: selectedCategory == cat ? Colors.white : Colors.black),
                      ),
                    );
                  }).toList(),
                ),
              ),
              
              // Product Grid
              Expanded(
                child: filteredProducts.isEmpty
                    ? const Center(child: Text("No products found in this category."))
                    : GridView.builder(
                        padding: const EdgeInsets.all(10),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2, 
                          childAspectRatio: 0.75, 
                          mainAxisSpacing: 10, 
                          crossAxisSpacing: 10,
                        ),
                        itemCount: filteredProducts.length,
                        itemBuilder: (context, index) {
                          final product = filteredProducts[index];
                          return GestureDetector(
                            onTap: () => Navigator.push(
                                context, 
                                MaterialPageRoute(builder: (context) => ProductDetailsScreen(product: product))
                            ),
                            child: Card(
                              elevation: 3,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(product['img'] ?? '📦', style: const TextStyle(fontSize: 40)),
                                  Text(product['name'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Text("Rs. ${product['price'] ?? '0'}"),
                                  const SizedBox(height: 5),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                                    onPressed: () {
                                      Provider.of<CartController>(context, listen: false).addToCart(product);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text("${product['name']} added!"), 
                                          duration: const Duration(seconds: 1)
                                        )
                                      );
                                    },
                                    child: const Text("Add"),
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
  }
}