import 'package:dio/dio.dart';
import '../models/request/user_list_request.dart';
import '../models/response/user_list_response.dart';
import '../models/request/update_user_request.dart';
import '../models/response/update_user_response.dart';
import '../models/request/suspend_user_request.dart';
import '../models/response/suspend_user_response.dart';

class AdminUserRepository {
  final Dio _dio;

  AdminUserRepository(this._dio);

  Future<UserListResponse> getUsers(UserListRequest request) async {
    final response = await _dio.get(
      'admin/users',
      queryParameters: request.toJson(),
    );
    return UserListResponse.fromJson(response.data);
  }

  Future<UpdateUserResponse> updateUser(UpdateUserRequest request) async {
    final response = await _dio.put(
      'admin/users/${request.userId}',
      data: request.toJson(),
    );
    return UpdateUserResponse.fromJson(response.data);
  }

  Future<SuspendUserResponse> suspendUser(SuspendUserRequest request) async {
    final response = await _dio.post(
      'admin/users/${request.userId}/suspend',
      data: request.toJson(),
    );
    return SuspendUserResponse.fromJson(response.data);
  }
}
