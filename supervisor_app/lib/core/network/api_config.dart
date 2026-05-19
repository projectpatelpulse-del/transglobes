class ApiConfig {
  // static const String baseUrl = 'https://api.transgloble.com/api/supervisor';
  static const String baseUrl =
   'http://localhost:8082/api/supervisor';
  // Auth Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String me = '/auth/me';
  static const String logout = '/auth/logout';
  
  // Operational Endpoints
  static const String queue = '/queue';
  static const String claimBooking = '/queue/%s/claim';
  static const String roadmap = '/roadmap';
  static const String roadmapDetail = '/roadmap/%s';
  static const String approveRoadmap = '/roadmap/%s/approve';
  static const String drivers = '/drivers/available';
  static const String shipments = '/shipments/active';
  static const String fleet = '/fleet';

  // Live Tracking Endpoints
  static const String liveFleet = '/live-tracking';
  static const String shipmentTracking = '/live-tracking/%s';
  static const String updateLiveLocation = '/live-tracking/update';
  static const String updateBooking = '/bookings/%s';
  static String getClaimUrl(String id) => claimBooking.replaceFirst('%s', id);
  static String getUpdateBookingUrl(String id) => updateBooking.replaceFirst('%s', id);
  static String getRoadmapUrl(String id) => roadmapDetail.replaceFirst('%s', id);
  static String getApproveUrl(String id) => approveRoadmap.replaceFirst('%s', id);
  static String getShipmentTrackingUrl(String id) => shipmentTracking.replaceFirst('%s', id);
}
