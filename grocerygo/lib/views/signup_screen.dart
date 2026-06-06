import 'package:flutter/material.dart';
import '../widgets/nav_wrapper.dart';
import '../api/api_service.dart';

class SignupScreen extends StatefulWidget {
  @override
  _SignupScreenState createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isLoading = false;

  void handleSignup() async {
    // 1. Validation
    if (nameController.text.isEmpty || emailController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    setState(() => isLoading = true);

    // 2. Sign Up Attempt
    bool signupSuccess = await ApiService.signUp(
      nameController.text.trim(), 
      emailController.text.trim(), 
      passwordController.text.trim()
    );

    // 3. Handle Login Flow
    if (signupSuccess) {
      bool loginSuccess = await ApiService.login(emailController.text.trim(), passwordController.text.trim());
      
      // Stop loading
      if (!mounted) return; // Safety check
      setState(() => isLoading = false);
      
      if (loginSuccess) {
        // Navigate to the App Shell (NavWrapper)
        Navigator.pushAndRemoveUntil(
          context, 
          MaterialPageRoute(builder: (context) => NavWrapper()), 
          (route) => false
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Account created! Please log in.")));
        Navigator.pop(context);
      }
    } else {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Signup failed. Email might exist.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Account"), 
        backgroundColor: Colors.green, 
        foregroundColor: Colors.white
      ),
      body: SingleChildScrollView( // Added to prevent overflow on small screens
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Icon(Icons.person_add, size: 80, color: Colors.green),
            const SizedBox(height: 20),
            TextField(
              controller: nameController, 
              decoration: const InputDecoration(labelText: "Full Name", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person))
            ),
            const SizedBox(height: 15),
            TextField(
              controller: emailController, 
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder(), prefixIcon: Icon(Icons.email))
            ),
            const SizedBox(height: 15),
            TextField(
              controller: passwordController, 
              obscureText: true, 
              decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock))
            ),
            const SizedBox(height: 25),
            isLoading
              ? const CircularProgressIndicator(color: Colors.green)
              : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green, 
                    minimumSize: const Size(double.infinity, 50)
                  ),
                  onPressed: handleSignup,
                  child: const Text("Sign Up", style: TextStyle(color: Colors.white, fontSize: 16)),
                ),
          ],
        ),
      ),
    );
  }
}