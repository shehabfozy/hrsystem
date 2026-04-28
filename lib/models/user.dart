import 'user_role.dart';

class User {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String branchId;
  final String? password; // Simple password for demo

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.branchId,
    this.password,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role.index,
    'branchId': branchId,
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    name: json['name'],
    email: json['email'] ?? '',
    role: _parseRole(json['role']),
    branchId: json['branchId'],
  );

  factory User.fromFirestore(Map<String, dynamic> json, String id) => User(
    id: id,
    name: json['name'],
    email: json['email'] ?? '',
    role: _parseRole(json['role']),
    branchId: json['branchId'],
  );

  static UserRole _parseRole(dynamic roleData) {
    if (roleData is int) {
      return UserRole.values[roleData];
    }
    if (roleData is String) {
      return UserRole.values.firstWhere(
        (r) => r.name == roleData,
        orElse: () => UserRole.employee,
      );
    }
    return UserRole.employee;
  }
}
