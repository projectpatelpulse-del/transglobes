import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/request/create_pricing_rule_request.dart';
import '../../data/models/response/create_pricing_rule_response.dart';
import 'pricing_providers.dart';

class CreatePricingRuleController extends StateNotifier<AsyncValue<CreatePricingRuleResponse>> {
  final Ref _ref;

  CreatePricingRuleController(this._ref) : super( AsyncValue.data(CreatePricingRuleResponse(success: false, message: '', ruleId: '')));

  Future<void> createRule(CreatePricingRuleRequest request) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(adminPricingRepositoryProvider).createPricingRule(request)
    );
  }
}

final createPricingRuleControllerProvider = 
    StateNotifierProvider<CreatePricingRuleController, AsyncValue<CreatePricingRuleResponse>>((ref) {
  return CreatePricingRuleController(ref);
});
