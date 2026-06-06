import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/cart_controller.dart';
import 'views/login_screen.dart';
import 'widgets/nav_wrapper.dart';
import 'views/cart_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartController()),
      ],
      child: const GroceryGo(),
    ),
  );
}

class GroceryGo extends StatelessWidget {
  const GroceryGo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Grocery Go',
      theme: ThemeData(
        primarySwatch: Colors.green, 
        useMaterial3: true,
      ),
      // Set the initial route
      initialRoute: '/',
      routes: {
        '/': (context) => LoginScreen(),
        '/main': (context) => NavWrapper(),
        '/cart': (context) => CartScreen(),
      },
    );
  }
}