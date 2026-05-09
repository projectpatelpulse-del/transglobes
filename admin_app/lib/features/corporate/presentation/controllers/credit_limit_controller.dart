import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/request/credit_limit_request.dart';
import '../../data/models/response/credit_limit_response.dart';
import 'corporate_providers.dart';

class CreditLimitController extends StateNotifier<AsyncValue<CreditLimitResponse>> {
  final Ref _ref;

  CreditLimitController(this._ref) : super( AsyncValue.data(CreditLimitResponse(success: false, message: '', corpId: '', oldLimit: 0, newLimit: 0)));

  Future<void> updateLimit(CreditLimitRequest request) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(adminCorporateRepositoryProvider).updateCreditLimit(request)
    );
  }
}

final creditLimitControllerProvider = 
    StateNotifierProvider<CreditLimitController, AsyncValue<CreditLimitResponse>>((ref) {
  return CreditLimitController(ref);
});
