import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/request/revenue_analytics_request.dart';
import '../../data/models/response/revenue_analytics_response.dart';
import 'dashboard_providers.dart';

class RevenueAnalyticsController extends StateNotifier<AsyncValue<RevenueAnalyticsResponse>> {
  final Ref _ref;

  RevenueAnalyticsController(this._ref) : super(const AsyncValue.loading()) {
    getRevenue(RevenueAnalyticsRequest(period: 'month'));
  }

  Future<void> getRevenue(RevenueAnalyticsRequest request) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(dashboardRepositoryProvider).getRevenueAnalytics(request)
    );
  }
}

final revenueAnalyticsControllerProvider = 
    StateNotifierProvider<RevenueAnalyticsController, AsyncValue<RevenueAnalyticsResponse>>((ref) {
  return RevenueAnalyticsController(ref);
});
