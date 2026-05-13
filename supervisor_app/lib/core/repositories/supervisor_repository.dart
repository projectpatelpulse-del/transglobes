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
}
