import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/cart_controller.dart';
import '../api/api_service.dart';
import 'order_success_screen.dart';

class CartScreen extends StatefulWidget {
  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool isCheckingOut = false;

  void placeOrder(BuildContext context, double total) async {
    final cart = Provider.of<CartController>(context, listen: false);
    if (cart.cartItems.isEmpty) return;

    setState(() => isCheckingOut = true);
    bool success = await ApiService.submitOrder(cart.cartItems, total);
    setState(() => isCheckingOut = false);

    if (success) {
      cart.clearCart();
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => OrderSuccessScreen()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Checkout Failed.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("MY CART")),
      body: Consumer<CartController>(
        builder: (context, cart, child) => cart.cartItems.isEmpty
            ? const Center(child: Text("Your cart is empty!"))
            : Column(
                children: [
                  Expanded(
                    child: // Inside lib/views/cart_screen.dart (ListView.builder)

ListView.builder(
  itemCount: cart.cartItems.length,
  itemBuilder: (context, index) {
    var item = cart.cartItems[index];
    
    // Safely parse price for display
    double price = double.tryParse(item['price'].toString()) ?? 0.0;
    
    return ListTile(
      leading: Text(item['img'] ?? '📦', style: const TextStyle(fontSize: 30)),
      title: Text(item['name']),
      // Use the parsed 'price' variable here
      subtitle: Text("Rs. $price x ${item['qty']}"), 
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove, color: Colors.red), 
            onPressed: () => cart.removeFromCart(index)
          ),
          Text("${item['qty']}", style: const TextStyle(fontWeight: FontWeight.bold)),
          IconButton(
            icon: const Icon(Icons.add, color: Colors.green), 
            onPressed: () => cart.addToCart(item)
          ),
        ],
      ),
    );
  },
),
                  ),
                  Container(
                    padding: const EdgeInsets.all(20),
                    child: ElevatedButton(
                      onPressed: () => placeOrder(context, cart.totalPrice),
                      child: Text("CHECKOUT Rs. ${cart.totalPrice}"),
                    ),
                  )
                ],
              ),
      ),
    );
  }
}