import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/request/update_corporate_request.dart';
import '../../data/models/response/update_corporate_response.dart';
import 'corporate_providers.dart';

class UpdateCorporateController extends StateNotifier<AsyncValue<UpdateCorporateResponse>> {
  final Ref _ref;

  UpdateCorporateController(this._ref) : super( AsyncValue.data(UpdateCorporateResponse(success: false, message: '', corpId: '')));

  Future<void> updateCorporate(UpdateCorporateRequest request) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(adminCorporateRepositoryProvider).updateCorporate(request)
    );
  }
}

final updateCorporateControllerProvider = 
    StateNotifierProvider<UpdateCorporateController, AsyncValue<UpdateCorporateResponse>>((ref) {
  return UpdateCorporateController(ref);
});
