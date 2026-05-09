import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/response/corporate_details_response.dart';
import 'corporate_providers.dart';

class CorporateDetailsController extends StateNotifier<AsyncValue<CorporateDetailsResponse>> {
  final Ref _ref;

  CorporateDetailsController(this._ref) : super(const AsyncValue.loading());

  Future<void> getDetails(String corpId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(adminCorporateRepositoryProvider).getCorporateDetails(corpId)
    );
  }
}

final corporateDetailsControllerProvider = 
    StateNotifierProvider.family<CorporateDetailsController, AsyncValue<CorporateDetailsResponse>, String>((ref, corpId) {
  return CorporateDetailsController(ref);
});
