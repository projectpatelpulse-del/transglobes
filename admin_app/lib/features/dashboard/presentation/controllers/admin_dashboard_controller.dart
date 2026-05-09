import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/response/admin_dashboard_response.dart';
import 'dashboard_providers.dart';

class AdminDashboardController extends StateNotifier<AsyncValue<AdminDashboardResponse>> {
  final Ref _ref;

  AdminDashboardController(this._ref) : super(const AsyncValue.loading()) {
    getStats();
  }

  Future<void> getStats() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(dashboardRepositoryProvider).getDashboardStats()
    );
  }
}

final adminDashboardControllerProvider = 
    StateNotifierProvider<AdminDashboardController, AsyncValue<AdminDashboardResponse>>((ref) {
  return AdminDashboardController(ref);
});
