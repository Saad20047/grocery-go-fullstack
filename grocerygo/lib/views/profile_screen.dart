import 'package:flutter/material.dart';
import '../api/api_service.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? user;
  final TextEditingController oldPass = TextEditingController();
  final TextEditingController newPass = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() async {
    final data = await ApiService.getUserProfile();
    setState(() => user = data);
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) return const Center(child: CircularProgressIndicator());

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50)),
          Text(user!['full_name'], style: const TextStyle(fontSize: 20)),
          Text(user!['email']),
          ListTile(title: Text("Total Orders: ${user!['total_orders']}")),
          const Divider(),
          TextField(controller: oldPass, decoration: const InputDecoration(labelText: "Old Password")),
          TextField(controller: newPass, decoration: const InputDecoration(labelText: "New Password")),
          ElevatedButton(
            onPressed: () async {
              bool success = await ApiService.changePassword(oldPass.text, newPass.text);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? "Password Updated" : "Failed")));
            },
            child: const Text("Update Password"),
          ),
          TextButton(
            onPressed: () async {
              await ApiService.deleteAccount();
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
            child: const Text("Delete Account", style: TextStyle(color: Colors.red)),
          )
        ],
      ),
    );
  }
}