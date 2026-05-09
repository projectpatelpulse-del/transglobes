import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/request/update_user_request.dart';
import '../../data/models/response/update_user_response.dart';
import 'user_providers.dart';

class UpdateUserController extends StateNotifier<AsyncValue<UpdateUserResponse>> {
  final Ref _ref;

  UpdateUserController(this._ref) : super( AsyncValue.data(UpdateUserResponse(success: false, message: '')));

  Future<void> updateUser(UpdateUserRequest request) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(adminUserRepositoryProvider).updateUser(request)
    );
  }
}

final updateUserControllerProvider = 
    StateNotifierProvider<UpdateUserController, AsyncValue<UpdateUserResponse>>((ref) {
  return UpdateUserController(ref);
});
