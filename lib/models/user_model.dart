import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String cardNumber;
  final String pin;
  final String email;
  final double balance;

  UserModel({
    required this.uid,
    required this.name,
    required this.cardNumber,
    required this.pin,
    required this.email,
    required this.balance,
  });

  factory UserModel.fromDocument(DocumentSnapshot doc) {
    final Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      name: data['name'] ?? '',
      cardNumber: data['cardNumber'] ?? '',
      pin: data['pin'] ?? '',
      email: data['email'] ?? '',
      balance: (data['balance'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'cardNumber': cardNumber,
      'pin': pin,
      'email': email,
      'balance': balance,
    };
  }
}