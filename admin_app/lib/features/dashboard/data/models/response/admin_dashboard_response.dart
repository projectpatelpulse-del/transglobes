class AdminDashboardResponse {
  final int totalUsers;
  final int activeDrivers;
  final int todayBookings;
  final double todayRevenue;
  final int pendingDriverApprovals;
  final int activeRides;

  AdminDashboardResponse({
    required this.totalUsers,
    required this.activeDrivers,
    required this.todayBookings,
    required this.todayRevenue,
    required this.pendingDriverApprovals,
    required this.activeRides,
  });

  factory AdminDashboardResponse.fromJson(Map<String, dynamic> json) {
    return AdminDashboardResponse(
      totalUsers: json['totalUsers'] ?? 0,
      activeDrivers: json['activeDrivers'] ?? 0,
      todayBookings: json['todayBookings'] ?? 0,
      todayRevenue: (json['todayRevenue'] ?? 0).toDouble(),
      pendingDriverApprovals: json['pendingDriverApprovals'] ?? 0,
      activeRides: json['activeRides'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalUsers': totalUsers,
      'activeDrivers': activeDrivers,
      'todayBookings': todayBookings,
      'todayRevenue': todayRevenue,
      'pendingDriverApprovals': pendingDriverApprovals,
      'activeRides': activeRides,
    };
  }
}
