import 'package:dio/dio.dart';
import '../../domain/models/vehicle.dart';

class VehicleRepository {
  final Dio _dio;
  VehicleRepository(this._dio);

  Future<List<Vehicle>> getVehicles() async {
    try {
      final response = await _dio.get('admin/vehicles/list');
      if (response.statusCode == 200) {
        final List<dynamic> vehiclesData = response.data['data'];
        return vehiclesData.map((json) => Vehicle.fromMap(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching vehicles: $e');
      return [];
    }
  }

  Future<bool> createVehicle(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('admin/vehicles/add', data: data);
      return response.statusCode == 201 || response.statusCode == 200 || response.data?['success'] == true;
    } catch (e) {
      print('Error creating vehicle: $e');
      return false;
    }
  }

  Future<bool> updateVehicle(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('admin/vehicles/$id', data: data);
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating vehicle: $e');
      return false;
    }
  }

  Future<bool> deleteVehicle(String id) async {
    try {
      final response = await _dio.delete('admin/vehicles/$id');
      return response.statusCode == 200 || response.data?['success'] == true;
    } catch (e) {
      print('Error deleting vehicle: $e');
      return false;
    }
  }
}
