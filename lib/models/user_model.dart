class UserModel {
  final String id;
  final String name;
  final String email;

  UserModel({required this.id, required this.name, required this.email});

  factory UserModel.fromMap(Map<String, dynamic> m) =>
      UserModel(id: m['id'] ?? '', name: m['name'] ?? '', email: m['email'] ?? '');

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'email': email};
}
