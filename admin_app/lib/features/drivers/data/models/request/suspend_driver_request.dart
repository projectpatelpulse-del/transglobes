class SuspendDriverRequest {
  final String driverId;
  final String reason;
  final String duration; // e.g. 7days

  SuspendDriverRequest({
    required this.driverId,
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
