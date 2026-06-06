import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/cart_controller.dart';
import '../views/home_screen.dart';
import '../views/orders_screen.dart';
import '../views/profile_screen.dart';
import '../api/api_service.dart';

class NavWrapper extends StatefulWidget {
  @override
  _NavWrapperState createState() => _NavWrapperState();
}

class _NavWrapperState extends State<NavWrapper> {
  int _selectedIndex = 0;
  final List<Widget> _pages = [HomeScreen(), OrdersScreen(), ProfileScreen()];
  Map<String, dynamic>? profile;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  void _fetchUserData() async {
    final data = await ApiService.getUserProfile();
    if (mounted) setState(() => profile = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: ListView(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(profile?['full_name'] ?? "Loading..."),
              accountEmail: Text(profile?['email'] ?? ""),
              currentAccountPicture: const CircleAvatar(child: Icon(Icons.person)),
              decoration: const BoxDecoration(color: Colors.green),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: () {
                ApiService.userToken = null;
                Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        title: const Text("GROCERY GO"),
        actions: [
          // This Consumer ensures the badge updates whenever CartController changes
          Consumer<CartController>(
            builder: (context, cart, _) => Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart),
                  onPressed: () => Navigator.pushNamed(context, '/cart'),
                ),
                if (cart.totalItems > 0)
                  Positioned(
                    right: 8, top: 8,
                    child: CircleAvatar(radius: 8, backgroundColor: Colors.red, 
                      child: Text("${cart.totalItems}", style: const TextStyle(fontSize: 10, color: Colors.white))),
                  )
              ],
            ),
          )
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed, // Added to prevent layout shifts
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.store), label: "Shop"),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: "Orders"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}