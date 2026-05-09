class UpdateUserRequest {
  final String userId;
  final String name;
  final String email;
  final String phone;
  final String status;

  UpdateUserRequest({
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'status': status,
    };
  }
}
