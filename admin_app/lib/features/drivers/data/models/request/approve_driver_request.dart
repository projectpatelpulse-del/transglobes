class ApproveDriverRequest {
  final String driverId;
  final String notes;

  ApproveDriverRequest({
    required this.driverId,
    required this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'notes': notes,
    };
  }
}
