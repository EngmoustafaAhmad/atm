import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Emits real-time updates for a specific user's document
  Stream<DocumentSnapshot> streamUserProfile(String userId) {
    return _db.collection('Users').doc(userId).snapshots();
  }

  /// Fetches a user's document once (useful for the profile screen)
  Future<DocumentSnapshot> getUserProfile(String userId) {
    return _db.collection('Users').doc(userId).get();
  }

  /// Executes a secure transaction for a deposit or withdrawal
  Future<void> executeBankingTransaction({
    required String userId,
    required String transactionType, // 'withdraw' or 'deposit'
    required double amount,
  }) async {
    final DocumentReference userRef = _db.collection('Users').doc(userId);
    final DocumentReference transactionRef = _db.collection('Transactions').doc();

    try {
      await _db.runTransaction((transaction) async {
        DocumentSnapshot userSnapshot = await transaction.get(userRef);

        if (!userSnapshot.exists) {
          throw Exception("User account record not found.");
        }

        Map<String, dynamic> userData = userSnapshot.data() as Map<String, dynamic>;
        double currentBalance = (userData['balance'] ?? 0).toDouble();

        if (transactionType == 'withdraw' && currentBalance < amount) {
          throw Exception("Insufficient funds. Available: $currentBalance EGP");
        }

        double newBalance = transactionType == 'deposit'
            ? currentBalance + amount
            : currentBalance - amount;

        transaction.update(userRef, {'balance': newBalance});
        transaction.set(transactionRef, {
          'userId': userId,
          'type': transactionType,
          'amount': amount,
          'date': FieldValue.serverTimestamp(),
        });
      });
    } catch (e) {
      print("Firestore Transaction Error: $e");
      rethrow;
    }
  }
}