import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/request/user_list_request.dart';
import '../../data/models/response/user_list_response.dart';
import 'user_providers.dart';

class UserListController extends StateNotifier<AsyncValue<UserListResponse>> {
  final Ref _ref;

  UserListController(this._ref) : super(const AsyncValue.loading()) {
    getUsers(UserListRequest());
  }

  Future<void> getUsers(UserListRequest request) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(adminUserRepositoryProvider).getUsers(request)
    );
  }

  void removeUser(String userId) {
    final currentData = state.value;
    if (currentData != null) {
      final updatedUsers = currentData.users.where((u) => u.userId != userId).toList();
      state = AsyncValue.data(
        UserListResponse(
          users: updatedUsers,
          pagination: currentData.pagination,
        ),
      );
    }
  }
}

final userListControllerProvider = 
    StateNotifierProvider<UserListController, AsyncValue<UserListResponse>>((ref) {
  return UserListController(ref);
});
