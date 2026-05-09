class BroadcastNotificationResponse {
  final bool success;
  final String message;
  final String notificationId;
  final String scheduledAt;
  final int estimatedRecipients;

  BroadcastNotificationResponse({
    required this.success,
    required this.message,
    required this.notificationId,
    required this.scheduledAt,
    required this.estimatedRecipients,
  });

  factory BroadcastNotificationResponse.fromJson(Map<String, dynamic> json) {
    return BroadcastNotificationResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      notificationId: json['notificationId'] ?? '',
      scheduledAt: json['scheduledAt'] ?? '',
      estimatedRecipients: json['estimatedRecipients'] ?? 0,
    );
  }
}
