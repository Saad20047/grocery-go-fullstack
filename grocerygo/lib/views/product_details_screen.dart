import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/cart_controller.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  _ProductDetailsScreenState createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.product['name'])),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Placeholder for category image
            Container(
              height: 200, width: double.infinity, color: Colors.grey[200],
              child: Center(child: Text(widget.product['cat'] ?? "📦", style: const TextStyle(fontSize: 60))),
            ),
            const SizedBox(height: 20),
            Text(widget.product['name'], style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text("Rs. ${widget.product['price']}", style: const TextStyle(fontSize: 18, color: Colors.green)),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(onPressed: () => setState(() => _quantity > 1 ? _quantity-- : null), icon: const Icon(Icons.remove)),
                Text("$_quantity", style: const TextStyle(fontSize: 20)),
                IconButton(onPressed: () => setState(() => _quantity++), icon: const Icon(Icons.add)),
              ],
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Integration with CartController
                  final cart = Provider.of<CartController>(context, listen: false);
                  for (int i = 0; i < _quantity; i++) {
                    cart.addToCart(widget.product);
                  }
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Added to cart!")));
                },
                child: const Text("ADD TO CART"),
              ),
            )
          ],
        ),
      ),
    );
  }
}