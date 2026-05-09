class SuspendUserResponse {
  final bool success;
  final String message;
  final String userId;
  final String suspendedAt;

  SuspendUserResponse({
    required this.success,
    required this.message,
    required this.userId,
    required this.suspendedAt,
  });

  factory SuspendUserResponse.fromJson(Map<String, dynamic> json) {
    return SuspendUserResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      userId: json['userId'] ?? '',
      suspendedAt: json['suspendedAt'] ?? '',
    );
  }
}
