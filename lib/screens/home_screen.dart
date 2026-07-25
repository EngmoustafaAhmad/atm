import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/user_model.dart';
import 'transaction_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    final FirestoreService firestoreService = FirestoreService();
    final User? currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ATM Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async => await authService.signOut(),
          ),
        ],
      ),
      body: currentUser == null
          ? const Center(child: Text('No user logged in.'))
          : StreamBuilder<DocumentSnapshot>(
              stream: firestoreService.streamUserProfile(currentUser.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || !snapshot.data!.exists) {
                  return const Center(child: Text('Error loading account details.'));
                }

                UserModel userModel = UserModel.fromDocument(snapshot.data!);

                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Welcome, ${userModel.name}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      Card(
                        color: Colors.blue,
                        elevation: 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Available Balance', style: TextStyle(color: Colors.white70, fontSize: 16)),
                              const SizedBox(height: 8),
                              Text('${userModel.balance.toStringAsFixed(2)} EGP', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      const Text('Select Operation', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _actionBtn(context, Icons.money_off, 'Withdraw', Colors.redAccent, TransactionScreen(isDeposit: false))),
                          const SizedBox(width: 16),
                          Expanded(child: _actionBtn(context, Icons.attach_money, 'Deposit', Colors.green, TransactionScreen(isDeposit: true))),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _actionBtn(context, Icons.person, 'View Profile', Colors.grey[700]!, const ProfileScreen()),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _actionBtn(BuildContext context, IconData icon, String label, Color color, Widget dest) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: color, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => dest)),
      icon: Icon(icon),
      label: Text(label, style: const TextStyle(fontSize: 16)),
    );
  }
}
