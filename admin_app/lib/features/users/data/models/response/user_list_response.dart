class UserListResponse {
  final List<UserData> users;
  final UserPagination pagination;

  UserListResponse({
    required this.users,
    required this.pagination,
  });

  factory UserListResponse.fromJson(Map<String, dynamic> json) {
    return UserListResponse(
      users: (json['users'] as List? ?? [])
          .map((e) => UserData.fromJson(e))
          .toList(),
      pagination: UserPagination.fromJson(json['pagination'] ?? {}),
    );
  }
}

class UserData {
  final String userId;
  final String name;
  final String phone;
  final String email;
  final String status;
  final int totalRides;
  final String joinedAt;
  final bool isFraudulent;

  UserData({
    required this.userId,
    required this.name,
    required this.phone,
    required this.email,
    required this.status,
    required this.totalRides,
    required this.joinedAt,
    this.isFraudulent = false,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      userId: json['userId'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? json['mobileNumber'] ?? '',
      email: json['email'] ?? '',
      status: json['status'] ?? '',
      totalRides: json['totalRides'] ?? 0,
      joinedAt: json['joinedAt'] ?? json['createdAt'] ?? '',
      isFraudulent: json['isFraudulent'] ?? false,
    );
  }
}

class UserPagination {
  final int page;
  final int limit;
  final int total;

  UserPagination({
    required this.page,
    required this.limit,
    required this.total,
  });

  factory UserPagination.fromJson(Map<String, dynamic> json) {
    return UserPagination(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      total: json['total'] ?? 0,
    );
  }
}
