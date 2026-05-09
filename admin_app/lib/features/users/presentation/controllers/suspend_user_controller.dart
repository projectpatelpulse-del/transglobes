import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/request/suspend_user_request.dart';
import '../../data/models/response/suspend_user_response.dart';
import 'user_providers.dart';

class SuspendUserController extends StateNotifier<AsyncValue<SuspendUserResponse>> {
  final Ref _ref;

  SuspendUserController(this._ref) : super(  AsyncValue.data(SuspendUserResponse(success: false, message: '', userId: '', suspendedAt: '')));

  Future<void> suspendUser(SuspendUserRequest request) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(adminUserRepositoryProvider).suspendUser(request)
    );
  }
}

final suspendUserControllerProvider = 
    StateNotifierProvider<SuspendUserController, AsyncValue<SuspendUserResponse>>((ref) {
  return SuspendUserController(ref);
});
