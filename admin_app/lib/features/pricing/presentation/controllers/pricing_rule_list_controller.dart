import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/response/pricing_rule_list_response.dart';
import 'pricing_providers.dart';

class PricingRuleListController extends StateNotifier<AsyncValue<PricingRuleListResponse>> {
  final Ref _ref;

  PricingRuleListController(this._ref) : super(  AsyncValue.loading()) {
    getRules();
  }

  Future<void> getRules() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(adminPricingRepositoryProvider).getPricingRules()
    );
  }
}

final pricingRuleListControllerProvider = 
    StateNotifierProvider<PricingRuleListController, AsyncValue<PricingRuleListResponse>>((ref) {
  return PricingRuleListController(ref);
});
