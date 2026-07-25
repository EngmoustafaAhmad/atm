import 'package:flutter/material.dart';
import 'home_screen.dart';

class LoginScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: Center(
        child: ElevatedButton(
          child: Text('Go to Home'),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => HomeScreen()),
          ),
        ),
      ),
    );
  }
}
