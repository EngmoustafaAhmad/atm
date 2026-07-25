import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/user_model.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    final FirestoreService firestoreService = FirestoreService();
    final User? currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: currentUser == null
          ? const Center(child: Text('No session active'))
          : FutureBuilder(
              future: firestoreService.getUserProfile(currentUser.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                if (!snapshot.hasData || !snapshot.data!.exists) return const Center(child: Text('Error loading data'));

                UserModel user = UserModel.fromDocument(snapshot.data!);

                return ListView(
                  padding: const EdgeInsets.all(24.0),
                  children: [
                    const CircleAvatar(radius: 40, backgroundColor: Colors.blue, child: Icon(Icons.person, size: 40, color: Colors.white)),
                    const SizedBox(height: 24),
                    _tile('Name', user.name),
                    _tile('Card Number', user.cardNumber),
                    _tile('Email', user.email),
                    _tile('Balance', '${user.balance.toStringAsFixed(2)} EGP'),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                      onPressed: () async {
                        await authService.signOut();
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: const Text('Log Out'),
                    )
                  ],
                );
              },
            ),
    );
  }

  Widget _tile(String title, String val) {
    return ListTile(title: Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)), subtitle: Text(val, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)));
  }
}