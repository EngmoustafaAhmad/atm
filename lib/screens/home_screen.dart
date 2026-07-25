import 'package:flutter/material.dart';
import 'transaction_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Home')),
      body: Center(child: Text('Welcome to the Home Screen')),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.swap_horiz),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionScreen())),
      ),
      drawer: Drawer(
        child: ListView(
          children: [ListTile(title: Text('Profile'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen())))],
        ),
      ),
    );
  }
}
