import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/response/pricing_action_responses.dart';
import 'pricing_providers.dart';

class DeletePricingRuleController extends StateNotifier<AsyncValue<DeletePricingRuleResponse>> {
  final Ref _ref;

  DeletePricingRuleController(this._ref) : super(  AsyncValue.data(DeletePricingRuleResponse(success: false, message: '', ruleId: '')));

  Future<void> deleteRule(String ruleId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(adminPricingRepositoryProvider).deletePricingRule(ruleId)
    );
  }
}

final deletePricingRuleControllerProvider = 
    StateNotifierProvider<DeletePricingRuleController, AsyncValue<DeletePricingRuleResponse>>((ref) {
  return DeletePricingRuleController(ref);
});
