import 'package:flutter/material.dart';

class CartController extends ChangeNotifier {
  List<Map<String, dynamic>> _cartItems = [];

  List<Map<String, dynamic>> get cartItems => _cartItems;

  int get totalItems => _cartItems.fold(0, (sum, item) => sum + (item['qty'] as int));

// Inside lib/controllers/cart_controller.dart

double get totalPrice {
  return _cartItems.fold(0.0, (sum, item) {
    // Force parse the price to double
    double price = double.tryParse(item['price'].toString()) ?? 0.0;
    return sum + (price * (item['qty'] as int));
  });
}

  void addToCart(Map<String, dynamic> product) {
    int index = _cartItems.indexWhere((item) => item['id'] == product['id']);
    if (index != -1) {
      _cartItems[index]['qty']++;
    } else {
      _cartItems.add({...product, 'qty': 1});
    }
    notifyListeners(); // This updates the UI everywhere
  }

  void removeFromCart(int index) {
    _cartItems.removeAt(index);
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  
}