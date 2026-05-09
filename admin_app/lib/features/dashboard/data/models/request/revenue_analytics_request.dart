class RevenueAnalyticsRequest {
  final String period; // day/week/month
  final String? city;
  final String? serviceType; // ride/rental/outstation

  RevenueAnalyticsRequest({
    required this.period,
    this.city,
    this.serviceType,
  });

  Map<String, dynamic> toJson() {
    return {
      'period': period,
      if (city != null) 'city': city,
      if (serviceType != null) 'serviceType': serviceType,
    };
  }
}
