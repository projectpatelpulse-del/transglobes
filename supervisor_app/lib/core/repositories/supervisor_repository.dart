import '../services/api_service.dart';
import '../network/api_config.dart';

class SupervisorRepository {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> getQueue({Map<String, dynamic>? filters}) async {
    final response = await _api.get(ApiConfig.queue, queryParameters: filters);
    return response.data;
  }

  Future<Map<String, dynamic>> claimBooking(String bookingId) async {
    final response = await _api.post(ApiConfig.getClaimUrl(bookingId));
    return response.data;
  }

  Future<Map<String, dynamic>> updateBooking(String bookingId, Map<String, dynamic> data) async {
    final response = await _api.put(ApiConfig.getUpdateBookingUrl(bookingId), data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> getActiveShipments() async {
    final response = await _api.get(ApiConfig.shipments);
    return response.data;
  }

  Future<Map<String, dynamic>> getAvailableDrivers({String? vehicleType}) async {
    final response = await _api.get(
      ApiConfig.drivers,
      queryParameters: vehicleType != null ? {'vehicleType': vehicleType} : null,
    );
    return response.data;
  }

  Future<Map<String, dynamic>> getFleet() async {
    final response = await _api.get(ApiConfig.fleet);
    return response.data;
  }

  Future<Map<String, dynamic>> addVehicle(Map<String, dynamic> data) async {
    final response = await _api.post(ApiConfig.fleet, data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> createRoadmap(String bookingId, List segments, double totalPrice) async {
    final response = await _api.post(
      ApiConfig.roadmap,
      data: {
        'bookingId': bookingId,
        'segments': segments,
        'totalPrice': totalPrice,
      },
    );
    return response.data;
  }

  Future<Map<String, dynamic>> getLiveFleet() async {
    final response = await _api.get(ApiConfig.liveFleet);
    return response.data;
  }

  Future<Map<String, dynamic>> getShipmentTracking(String bookingId) async {
    final response = await _api.get(ApiConfig.getShipmentTrackingUrl(bookingId));
    return response.data;
  }

  Future<Map<String, dynamic>> updateLiveLocation(Map<String, dynamic> data) async {
    final response = await _api.post(ApiConfig.updateLiveLocation, data: data);
    return response.data;
  }
}
