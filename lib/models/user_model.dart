enum UserRole {
  customer,
  staff,
  admin,
}

class AppUser {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String phoneNumber;
  final String? matricNumber; // For UTHM students/staff

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.phoneNumber,
    this.matricNumber,
  });

  bool get isStaff => role == UserRole.staff || role == UserRole.admin;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.name,
      'phoneNumber': phoneNumber,
      'matricNumber': matricNumber,
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'User',
      email: json['email'] as String? ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => UserRole.customer,
      ),
      phoneNumber: json['phoneNumber'] as String? ?? '',
      matricNumber: json['matricNumber'] as String?,
    );
  }
}
