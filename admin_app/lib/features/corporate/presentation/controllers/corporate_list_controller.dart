import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/request/corporate_list_request.dart';
import '../../data/models/response/corporate_list_response.dart';
import 'corporate_providers.dart';

class CorporateListController extends StateNotifier<AsyncValue<CorporateListResponse>> {
  final Ref _ref;

  CorporateListController(this._ref) : super(const AsyncValue.loading());

  Future<void> getAccounts(CorporateListRequest request) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(adminCorporateRepositoryProvider).getCorporateAccounts(request)
    );
  }
}

final corporateListControllerProvider = 
    StateNotifierProvider<CorporateListController, AsyncValue<CorporateListResponse>>((ref) {
  return CorporateListController(ref);
});
