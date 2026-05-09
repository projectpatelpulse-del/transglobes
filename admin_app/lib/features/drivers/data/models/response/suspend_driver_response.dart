class SuspendDriverResponse {
  final bool success;
  final String message;
  final String driverId;
  final String suspendedUntil;

  SuspendDriverResponse({
    required this.success,
    required this.message,
    required this.driverId,
    required this.suspendedUntil,
  });

  factory SuspendDriverResponse.fromJson(Map<String, dynamic> json) {
    return SuspendDriverResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      driverId: json['driverId'] ?? '',
      suspendedUntil: json['suspendedUntil'] ?? '',
    );
  }
}
