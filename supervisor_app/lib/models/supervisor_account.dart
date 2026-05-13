class SupervisorAccount {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? profilePhoto;

  SupervisorAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.profilePhoto,
  });

  factory SupervisorAccount.fromMap(Map<String, dynamic> map) {
    return SupervisorAccount(
      id: map['id']?.toString() ?? map['_id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      role: map['role']?.toString() ?? 'supervisor',
      profilePhoto: map['profilePhoto']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'profilePhoto': profilePhoto,
    };
  }
}
