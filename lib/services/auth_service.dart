import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Secret suffix to bypass Firebase Auth minimum 6-character password constraint
  final String _passSuffix = "__atmsecurepass";

  Stream<User?> get userStream => _auth.authStateChanges();

  Future<User?> loginWithCard(String cardNumber, String pin) async {
    try {
      QuerySnapshot query = await _db
          .collection('Users')
          .where('cardNumber', isEqualTo: cardNumber)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        throw Exception("Card number not registered.");
      }

      var userDoc = query.docs.first;
      Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;

      if (userData['pin'] != pin) {
        throw Exception("Incorrect PIN entered.");
      }

      String email = userData['email'];
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: pin + _passSuffix,
      );

      return result.user;
    } catch (e) {
      print("Login Error: $e");
      rethrow;
    }
  }

  Future<User?> registerWithCard({
    required String name,
    required String cardNumber,
    required String pin,
    required String email,
    required double initialDeposit,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: pin + _passSuffix,
      );

      User? user = result.user;

      if (user != null) {
        await _db.collection('Users').doc(user.uid).set({
          'name': name,
          'cardNumber': cardNumber,
          'pin': pin,
          'email': email,
          'balance': initialDeposit,
        });
      }
      return user;
    } catch (e) {
      print("Registration Error: $e");
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}