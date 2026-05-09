class BookingInterventionRequest {
  final String bookingId;
  final String action; // e.g. cancel
  final String reason;
  final double? refundAmount;

  BookingInterventionRequest({
    required this.bookingId,
    required this.action,
    required this.reason,
    this.refundAmount,
  });

  Map<String, dynamic> toJson() {
    return {
      'action': action,
      'reason': reason,
      if (refundAmount != null) 'refundAmount': refundAmount,
    };
  }
}
