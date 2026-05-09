class UpdateCorporateResponse {
  final bool success;
  final String message;
  final String corpId;

  UpdateCorporateResponse({
    required this.success,
    required this.message,
    required this.corpId,
  });

  factory UpdateCorporateResponse.fromJson(Map<String, dynamic> json) {
    return UpdateCorporateResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      corpId: json['corpId'] ?? '',
    );
  }
}
