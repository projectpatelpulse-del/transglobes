import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/request/update_pricing_rule_request.dart';
import '../../data/models/response/pricing_action_responses.dart';
import 'pricing_providers.dart';

class UpdatePricingRuleController extends StateNotifier<AsyncValue<UpdatePricingRuleResponse>> {
  final Ref _ref;

  UpdatePricingRuleController(this._ref) : super( AsyncValue.data(UpdatePricingRuleResponse(success: false, message: '', ruleId: '')));

  Future<void> updateRule(UpdatePricingRuleRequest request) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(adminPricingRepositoryProvider).updatePricingRule(request)
    );
  }
}

final updatePricingRuleControllerProvider = 
    StateNotifierProvider<UpdatePricingRuleController, AsyncValue<UpdatePricingRuleResponse>>((ref) {
  return UpdatePricingRuleController(ref);
});
