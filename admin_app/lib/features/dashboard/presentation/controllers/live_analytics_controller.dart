import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/response/live_analytics_response.dart';
import 'dashboard_providers.dart';

class LiveAnalyticsController extends StateNotifier<AsyncValue<LiveAnalyticsResponse>> {
  final Ref _ref;

  LiveAnalyticsController(this._ref) : super(const AsyncValue.loading()) {
    getAnalytics();
  }

  Future<void> getAnalytics() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(dashboardRepositoryProvider).getLiveAnalytics()
    );
  }
}

final liveAnalyticsControllerProvider = 
    StateNotifierProvider<LiveAnalyticsController, AsyncValue<LiveAnalyticsResponse>>((ref) {
  return LiveAnalyticsController(ref);
});
