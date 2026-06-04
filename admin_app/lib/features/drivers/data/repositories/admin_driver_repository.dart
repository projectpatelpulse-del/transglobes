import 'package:dio/dio.dart';
import '../models/request/driver_list_request.dart';
import '../models/response/driver_list_response.dart';
import '../models/request/approve_driver_request.dart';
import '../models/response/approve_driver_response.dart';
import '../models/request/suspend_driver_request.dart';
import '../models/response/suspend_driver_response.dart';

class AdminDriverRepository {
  final Dio _dio;

  AdminDriverRepository(this._dio);

  Future<DriverListResponse> getDrivers(DriverListRequest request) async {
    final response = await _dio.get(
      'admin/drivers',
      queryParameters: request.toJson(),
    );
    return DriverListResponse.fromJson(response.data);
  }

  Future<ApproveDriverResponse> approveDriver(ApproveDriverRequest request) async {
    final response = await _dio.post(
      'admin/drivers/${request.driverId}/approve',
      data: request.toJson(),
    );
    return ApproveDriverResponse.fromJson(response.data);
  }

  Future<SuspendDriverResponse> suspendDriver(SuspendDriverRequest request) async {
    final response = await _dio.post(
      'admin/drivers/${request.driverId}/suspend',
      data: request.toJson(),
    );
    return SuspendDriverResponse.fromJson(response.data);
  }

  Future<bool> warnDriver(String driverId, String reason) async {
    final response = await _dio.put(
      'admin/drivers/$driverId/warn',
      data: {'reason': reason},
    );
    return response.statusCode == 200 || response.data?['success'] == true;
  }

  Future<bool> blockDriver(String driverId, bool block) async {
    final response = await _dio.patch(
      'admin/drivers/$driverId/block',
      data: {'block': block},
    );
    return response.statusCode == 200 || response.data?['success'] == true;
  }
}
