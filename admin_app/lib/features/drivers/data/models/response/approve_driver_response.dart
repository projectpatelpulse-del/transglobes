class ApproveDriverResponse {
  final bool success;
  final String message;
  final String driverId;
  final String approvedAt;

  ApproveDriverResponse({
    required this.success,
    required this.message,
    required this.driverId,
    required this.approvedAt,
  });

  factory ApproveDriverResponse.fromJson(Map<String, dynamic> json) {
    return ApproveDriverResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      driverId: json['driverId'] ?? '',
      approvedAt: json['approvedAt'] ?? '',
    );
  }
}
