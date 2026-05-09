class CreditLimitResponse {
  final bool success;
  final String message;
  final String corpId;
  final double oldLimit;
  final double newLimit;

  CreditLimitResponse({
    required this.success,
    required this.message,
    required this.corpId,
    required this.oldLimit,
    required this.newLimit,
  });

  factory CreditLimitResponse.fromJson(Map<String, dynamic> json) {
    return CreditLimitResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      corpId: json['corpId'] ?? '',
      oldLimit: (json['oldLimit'] ?? 0).toDouble(),
      newLimit: (json['newLimit'] ?? 0).toDouble(),
    );
  }
}
