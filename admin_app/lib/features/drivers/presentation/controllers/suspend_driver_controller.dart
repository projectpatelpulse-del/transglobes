import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/request/suspend_driver_request.dart';
import '../../data/models/response/suspend_driver_response.dart';
import 'driver_providers.dart';

class SuspendDriverController extends StateNotifier<AsyncValue<SuspendDriverResponse>> {
  final Ref _ref;

  SuspendDriverController(this._ref) : super( AsyncValue.data(SuspendDriverResponse(success: false, message: '', driverId: '', suspendedUntil: '')));

  Future<void> suspendDriver(SuspendDriverRequest request) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(adminDriverRepositoryProvider).suspendDriver(request)
    );
  }
}

final suspendDriverControllerProvider = 
    StateNotifierProvider<SuspendDriverController, AsyncValue<SuspendDriverResponse>>((ref) {
  return SuspendDriverController(ref);
});
