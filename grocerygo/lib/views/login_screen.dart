import 'package:flutter/material.dart';
import 'signup_screen.dart';
import '../widgets/nav_wrapper.dart'; // IMPORT THIS
import '../api/api_service.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isLoading = false;

  void handleLogin() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    setState(() => isLoading = true);

    bool success = await ApiService.login(
      emailController.text.trim(), 
      passwordController.text.trim()
    );

    setState(() => isLoading = false);

    if (success) {
      // CRITICAL CHANGE: Navigate to NavWrapper, NOT HomeScreen
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (context) => NavWrapper())
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Login failed. Check credentials.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.shopping_basket, size: 80, color: Colors.green),
            const Text("Grocery Go", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green)),
            const SizedBox(height: 40),
            TextField(controller: emailController, decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: passwordController, obscureText: true, decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder())),
            const SizedBox(height: 25),
            isLoading 
              ? const CircularProgressIndicator(color: Colors.green)
              : ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: const Size(double.infinity, 50)),
                  onPressed: handleLogin,
                  child: const Text("Login", style: TextStyle(color: Colors.white)),
                ),
            TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => SignupScreen())),
              child: const Text("Don't have an account? Sign Up", style: TextStyle(color: Colors.green)),
            ),
          ],
        ),
      ),
    );
  }
}