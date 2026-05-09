class SuspendUserRequest {
  final String userId;
  final String reason;
  final String duration; // e.g. permanent, 7days

  SuspendUserRequest({
    required this.userId,
    required this.reason,
    required this.duration,
  });

  Map<String, dynamic> toJson() {
    return {
      'reason': reason,
      'duration': duration,
    };
  }
}
