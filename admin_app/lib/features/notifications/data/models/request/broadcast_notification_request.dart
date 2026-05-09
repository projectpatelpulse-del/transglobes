class BroadcastNotificationRequest {
  final String title;
  final String message;
  final String targetAudience; // e.g. all
  final List<String> channels; // e.g. push, sms
  final String scheduledAt;

  BroadcastNotificationRequest({
    required this.title,
    required this.message,
    required this.targetAudience,
    required this.channels,
    required this.scheduledAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'message': message,
      'targetAudience': targetAudience,
      'channels': channels,
      'scheduledAt': scheduledAt,
    };
  }
}
