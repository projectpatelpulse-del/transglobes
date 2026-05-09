class CreatePricingRuleRequest {
  final String name;
  final String serviceType;
  final String city;
  final double multiplier;
  final String activeHours;
  final List<String> activeDays;

  CreatePricingRuleRequest({
    required this.name,
    required this.serviceType,
    required this.city,
    required this.multiplier,
    required this.activeHours,
    required this.activeDays,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'serviceType': serviceType,
      'city': city,
      'multiplier': multiplier,
      'activeHours': activeHours,
      'activeDays': activeDays,
    };
  }
}
