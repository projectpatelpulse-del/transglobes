class UpdatePricingRuleResponse {
  final bool success;
  final String message;
  final String ruleId;

  UpdatePricingRuleResponse({
    required this.success,
    required this.message,
    required this.ruleId,
  });

  factory UpdatePricingRuleResponse.fromJson(Map<String, dynamic> json) {
    return UpdatePricingRuleResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      ruleId: json['ruleId'] ?? '',
    );
  }
}

class DeletePricingRuleResponse {
  final bool success;
  final String message;
  final String ruleId;

  DeletePricingRuleResponse({
    required this.success,
    required this.message,
    required this.ruleId,
  });

  factory DeletePricingRuleResponse.fromJson(Map<String, dynamic> json) {
    return DeletePricingRuleResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      ruleId: json['ruleId'] ?? '',
    );
  }
}
