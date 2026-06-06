import 'package:flutter/material.dart';
import '../api/api_service.dart';

class OrdersScreen extends StatefulWidget {
  @override
  _OrdersScreenState createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  List orders = [];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _loadOrders() async {
    final data = await ApiService.getMyOrders();
    setState(() => orders = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: orders.isEmpty
          ? const Center(child: Text("No orders placed yet."))
          : ListView.builder(
              itemCount: orders.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text("Order #${orders[index]['id']}"),
                  subtitle: Text("Total: Rs. ${orders[index]['total_amount']}"),
                  trailing: Text(orders[index]['order_date'].toString().substring(0, 10)),
                );
              },
            ),
    );
  }
}