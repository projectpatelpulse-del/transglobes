class PricingRuleListResponse {
  final List<PricingRuleData> rules;

  PricingRuleListResponse({
    required this.rules,
  });

  factory PricingRuleListResponse.fromJson(Map<String, dynamic> json) {
    return PricingRuleListResponse(
      rules: (json['rules'] as List? ?? [])
          .map((e) => PricingRuleData.fromJson(e))
          .toList(),
    );
  }
}

class PricingRuleData {
  final String ruleId;
  final String name;
  final String serviceType;
  final String city;
  final double multiplier;
  final String activeHours;
  final List<String>? activeDays;
  final String status;

  PricingRuleData({
    required this.ruleId,
    required this.name,
    required this.serviceType,
    required this.city,
    required this.multiplier,
    required this.activeHours,
    this.activeDays,
    required this.status,
  });

  factory PricingRuleData.fromJson(Map<String, dynamic> json) {
    String ruleName = json['ruleName'] ?? json['name'] ?? '';
    String ruleId = json['_id'] ?? json['ruleId'] ?? '';
    
    // Convert applicableCities array to a single string for display, or fallback to 'city'
    String cityStr = json['city'] ?? '';
    if (json['applicableCities'] != null && (json['applicableCities'] as List).isNotEmpty) {
      cityStr = (json['applicableCities'] as List).join(', ');
    }

    // Convert applicableVehicles array to a single string for display, or fallback to 'serviceType'
    String serviceTypeStr = json['serviceType'] ?? '';
    if (json['applicableVehicles'] != null && (json['applicableVehicles'] as List).isNotEmpty) {
      serviceTypeStr = (json['applicableVehicles'] as List).join(', ');
    }

    String statusStr = json['status'] ?? '';
    if (json['isActive'] == true) {
      statusStr = 'active';
    } else if (json['isActive'] == false) statusStr = 'inactive';

    return PricingRuleData(
      ruleId: ruleId,
      name: ruleName,
      serviceType: serviceTypeStr,
      city: cityStr,
      multiplier: (json['multiplier'] ?? 1.0).toDouble(),
      activeHours: json['activeHours'] ?? '',
      activeDays: (json['dayOfWeek'] as List?)?.map((e) => e.toString()).toList() ?? (json['activeDays'] as List?)?.map((e) => e.toString()).toList(),
      status: statusStr,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': ruleId,
      'ruleId': ruleId,
      'name': name,
      'ruleName': name,
      'serviceType': serviceType,
      'city': city,
      'multiplier': multiplier,
      'activeHours': activeHours,
      if (activeDays != null) 'activeDays': activeDays,
      'status': status,
      'isActive': status == 'active',
    };
  }
}
