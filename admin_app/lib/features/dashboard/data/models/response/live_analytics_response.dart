class LiveAnalyticsResponse {
  final int activeRides;
  final int driversOnline;
  final int requestsInQueue;
  final String avgWaitTime;
  final List<CityBreakdown> cityBreakdown;

  LiveAnalyticsResponse({
    required this.activeRides,
    required this.driversOnline,
    required this.requestsInQueue,
    required this.avgWaitTime,
    required this.cityBreakdown,
  });

  factory LiveAnalyticsResponse.fromJson(Map<String, dynamic> json) {
    return LiveAnalyticsResponse(
      activeRides: json['activeRides'] ?? 0,
      driversOnline: json['driversOnline'] ?? 0,
      requestsInQueue: json['requestsInQueue'] ?? 0,
      avgWaitTime: json['avgWaitTime'] ?? '',
      cityBreakdown: (json['cityBreakdown'] as List? ?? [])
          .map((e) => CityBreakdown.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'activeRides': activeRides,
      'driversOnline': driversOnline,
      'requestsInQueue': requestsInQueue,
      'avgWaitTime': avgWaitTime,
      'cityBreakdown': cityBreakdown.map((e) => e.toJson()).toList(),
    };
  }
}

class CityBreakdown {
  final String city;
  final int activeRides;

  CityBreakdown({
    required this.city,
    required this.activeRides,
  });

  factory CityBreakdown.fromJson(Map<String, dynamic> json) {
    return CityBreakdown(
      city: json['city'] ?? '',
      activeRides: json['activeRides'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'city': city,
      'activeRides': activeRides,
    };
  }
}
