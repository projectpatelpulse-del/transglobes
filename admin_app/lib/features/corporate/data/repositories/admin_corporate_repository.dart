import 'package:dio/dio.dart';
import '../models/request/corporate_list_request.dart';
import '../models/response/corporate_list_response.dart';
import '../models/response/corporate_details_response.dart';
import '../models/request/update_corporate_request.dart';
import '../models/response/update_corporate_response.dart';
import '../models/request/credit_limit_request.dart';
import '../models/response/credit_limit_response.dart';

class AdminCorporateRepository {
  final Dio _dio;

  AdminCorporateRepository(this._dio);

  Future<CorporateListResponse> getCorporateAccounts(CorporateListRequest request) async {
    final response = await _dio.get(
      'admin/corporate',
      queryParameters: request.toJson(),
    );
    return CorporateListResponse.fromJson(response.data);
  }

  Future<CorporateDetailsResponse> getCorporateDetails(String corpId) async {
    final response = await _dio.get('admin/corporate/$corpId');
    return CorporateDetailsResponse.fromJson(response.data);
  }

  Future<UpdateCorporateResponse> updateCorporate(UpdateCorporateRequest request) async {
    final response = await _dio.put(
      'admin/corporate/${request.corpId}',
      data: request.toJson(),
    );
    return UpdateCorporateResponse.fromJson(response.data);
  }

  Future<CreditLimitResponse> updateCreditLimit(CreditLimitRequest request) async {
    final response = await _dio.put(
      'admin/corporate/${request.corpId}/credit-limit',
      data: request.toJson(),
    );
    return CreditLimitResponse.fromJson(response.data);
  }
}
