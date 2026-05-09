import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/request/driver_list_request.dart';
import '../../data/models/response/driver_list_response.dart';
import 'driver_providers.dart';

class DriverListController extends StateNotifier<AsyncValue<DriverListResponse>> {
  final Ref _ref;

  DriverListController(this._ref) : super(const AsyncValue.loading()) {
    getDrivers(DriverListRequest());
  }

  Future<void> getDrivers(DriverListRequest request) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(adminDriverRepositoryProvider).getDrivers(request)
    );
  }
}

final driverListControllerProvider = 
    StateNotifierProvider<DriverListController, AsyncValue<DriverListResponse>>((ref) {
  return DriverListController(ref);
});
