import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  static const String baseUrl = "http://192.168.0.114:5000/api";
  static String? userToken;

  // --- AUTHENTICATION & USERS ---

  static Future<bool> signUp(String fullName, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/signup'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"full_name": fullName, "email": email, "password": password}),
      );
      return response.statusCode == 201;
    } catch (e) {
      print("SignUp Error: $e");
      return false;
    }
  }

  static Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/login'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        userToken = data['token']; 
        return true;
      }
      return false;
    } catch (e) {
      print("Login Error: $e");
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getUserProfile() async {
    if (userToken == null) return null;
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users/profile'),
        headers: {"Authorization": "Bearer $userToken"},
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
      return null;
    } catch (e) {
      print("Profile Error: $e");
      return null;
    }
  }

  static Future<bool> changePassword(String oldPassword, String newPassword) async {
    if (userToken == null) return false;
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/users/change-password'),
        headers: {"Content-Type": "application/json", "Authorization": "Bearer $userToken"},
        body: jsonEncode({"old_password": oldPassword, "new_password": newPassword}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Change Password Error: $e");
      return false;
    }
  }

  static Future<bool> deleteAccount() async {
    if (userToken == null) return false;
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/users/purge-profile'),
        headers: {"Authorization": "Bearer $userToken"},
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Delete Account Error: $e");
      return false;
    }
  }

  // --- PRODUCTS ---

  static Future<List<dynamic>> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/products'));
      if (response.statusCode == 200) return jsonDecode(response.body);
      return [];
    } catch (e) {
      print("Fetch Products Error: $e");
      return [];
    }
  }

  static Future<bool> addProduct(String name, double price, String img, String cat) async {
    if (userToken == null) return false;
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/products'),
        headers: {"Content-Type": "application/json", "Authorization": "Bearer $userToken"},
        body: jsonEncode({"name": name, "price": price, "img": img, "cat": cat}),
      );
      return response.statusCode == 201;
    } catch (e) {
      print("Add Product Error: $e");
      return false;
    }
  }

  static Future<bool> updateProduct(int id, String name, double price, String img, String cat) async {
    if (userToken == null) return false;
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/products/$id'),
        headers: {"Content-Type": "application/json", "Authorization": "Bearer $userToken"},
        body: jsonEncode({"name": name, "price": price, "img": img, "cat": cat}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Update Product Error: $e");
      return false;
    }
  }

  static Future<bool> deleteProduct(int id) async {
    if (userToken == null) return false;
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/products/$id'),
        headers: {"Authorization": "Bearer $userToken"},
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Delete Product Error: $e");
      return false;
    }
  }

  // --- ORDERS ---

  static Future<bool> submitOrder(List<Map<String, dynamic>> cart, double grandTotal) async {
    if (userToken == null) return false;
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/orders/checkout'),
        headers: {"Content-Type": "application/json", "Authorization": "Bearer $userToken"},
        body: jsonEncode({
          "cartItems": cart.map((item) => {"id": item['id'], "qty": item['qty'], "price": item['price']}).toList(),
          "total_amount": grandTotal
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      print("Checkout Error: $e");
      return false;
    }
  }

  static Future<List<dynamic>> getMyOrders() async {
    if (userToken == null) return [];
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/orders/my-orders'),
        headers: {"Authorization": "Bearer $userToken"},
      );
      if (response.statusCode == 200) return jsonDecode(response.body);
      return [];
    } catch (e) {
      print("Get Orders Error: $e");
      return [];
    }
  }
}