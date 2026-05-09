class RevenueAnalyticsResponse {
  final String period;
  final double totalRevenue;
  final int totalBookings;
  final double avgOrderValue;
  final Map<String, double> revenueByService;

  RevenueAnalyticsResponse({
    required this.period,
    required this.totalRevenue,
    required this.totalBookings,
    required this.avgOrderValue,
    required this.revenueByService,
  });

  factory RevenueAnalyticsResponse.fromJson(Map<String, dynamic> json) {
    final revenueMap = json['revenueByService'] as Map<String, dynamic>? ?? {};
    return RevenueAnalyticsResponse(
      period: json['period'] ?? '',
      totalRevenue: (json['totalRevenue'] ?? 0).toDouble(),
      totalBookings: json['totalBookings'] ?? 0,
      avgOrderValue: (json['avgOrderValue'] ?? 0).toDouble(),
      revenueByService: revenueMap.map((key, value) => MapEntry(key, (value ?? 0).toDouble())),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'period': period,
      'totalRevenue': totalRevenue,
      'totalBookings': totalBookings,
      'avgOrderValue': avgOrderValue,
      'revenueByService': revenueByService,
    };
  }
}
