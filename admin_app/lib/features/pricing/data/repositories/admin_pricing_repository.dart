import 'package:dio/dio.dart';
import '../models/response/pricing_rule_list_response.dart';
import '../models/request/create_pricing_rule_request.dart';
import '../models/response/create_pricing_rule_response.dart';
import '../models/request/update_pricing_rule_request.dart';
import '../models/response/pricing_action_responses.dart';

class AdminPricingRepository {
  final Dio _dio;

  AdminPricingRepository(this._dio);

  Future<PricingRuleListResponse> getPricingRules() async {
    final response = await _dio.get('admin/pricing-rules');
    return PricingRuleListResponse.fromJson(response.data);
  }

  Future<CreatePricingRuleResponse> createPricingRule(CreatePricingRuleRequest request) async {
    final response = await _dio.post(
      'admin/pricing-rules',
      data: request.toJson(),
    );
    return CreatePricingRuleResponse.fromJson(response.data);
  }

  Future<UpdatePricingRuleResponse> updatePricingRule(UpdatePricingRuleRequest request) async {
    final response = await _dio.put(
      'admin/pricing-rules/${request.ruleId}',
      data: request.toJson(),
    );
    return UpdatePricingRuleResponse.fromJson(response.data);
  }

  Future<DeletePricingRuleResponse> deletePricingRule(String ruleId) async {
    final response = await _dio.delete('admin/pricing-rules/$ruleId');
    return DeletePricingRuleResponse.fromJson(response.data);
  }
}
