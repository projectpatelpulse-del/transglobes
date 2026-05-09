class BookingInterventionResponse {
  final bool success;
  final String message;
  final String bookingId;
  final String? refundStatus;

  BookingInterventionResponse({
    required this.success,
    required this.message,
    required this.bookingId,
    this.refundStatus,
  });

  factory BookingInterventionResponse.fromJson(Map<String, dynamic> json) {
    return BookingInterventionResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      bookingId: json['bookingId'] ?? '',
      refundStatus: json['refundStatus'],
    );
  }
}
