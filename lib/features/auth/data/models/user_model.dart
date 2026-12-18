class UserModel {
  final int id;
  final String name;
  final String phone;
  final String email;
  final bool isActive;
  final String role;
  final List<String> permissions;

  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.isActive,
    required this.role,
    required this.permissions,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String,
      isActive: json['is_active'] as bool,
      role: json['role'] as String,
      permissions: (json['permissions'] as List<dynamic>)
          .map((permission) => permission.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'is_active': isActive,
      'role': role,
      'permissions': permissions,
    };
  }
}
