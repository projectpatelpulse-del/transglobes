import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/request/approve_driver_request.dart';
import '../../data/models/response/approve_driver_response.dart';
import 'driver_providers.dart';

class ApproveDriverController extends StateNotifier<AsyncValue<ApproveDriverResponse>> {
  final Ref _ref;

  ApproveDriverController(this._ref) : super( AsyncValue.data(ApproveDriverResponse(success: false, message: '', driverId: '', approvedAt: '')));

  Future<void> approveDriver(ApproveDriverRequest request) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(adminDriverRepositoryProvider).approveDriver(request)
    );
  }
}

final approveDriverControllerProvider = 
    StateNotifierProvider<ApproveDriverController, AsyncValue<ApproveDriverResponse>>((ref) {
  return ApproveDriverController(ref);
});
