class UpdatePricingRuleRequest {
  final String ruleId;
  final double? multiplier;
  final String? status;

  UpdatePricingRuleRequest({
    required this.ruleId,
    this.multiplier,
    this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      if (multiplier != null) 'multiplier': multiplier,
      if (status != null) 'status': status,
    };
  }
}
