class CreatePricingRuleResponse {
  final bool success;
  final String message;
  final String ruleId;

  CreatePricingRuleResponse({
    required this.success,
    required this.message,
    required this.ruleId,
  });

  factory CreatePricingRuleResponse.fromJson(Map<String, dynamic> json) {
    return CreatePricingRuleResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      ruleId: json['ruleId'] ?? '',
    );
  }
}
