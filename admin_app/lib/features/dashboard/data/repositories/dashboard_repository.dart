import 'package:dio/dio.dart';
import '../models/response/admin_dashboard_response.dart';
import '../models/response/live_analytics_response.dart';
import '../models/response/revenue_analytics_response.dart';
import '../models/request/revenue_analytics_request.dart';

class DashboardRepository {
  final Dio _dio;

  DashboardRepository(this._dio);

  Future<AdminDashboardResponse> getDashboardStats() async {
    final response = await _dio.get('admin/dashboard');
    return AdminDashboardResponse.fromJson(response.data);
  }

  Future<LiveAnalyticsResponse> getLiveAnalytics() async {
    final response = await _dio.get('admin/analytics/live');
    return LiveAnalyticsResponse.fromJson(response.data);
  }

  Future<RevenueAnalyticsResponse> getRevenueAnalytics(RevenueAnalyticsRequest request) async {
    final response = await _dio.get(
      'admin/analytics/revenue',
      queryParameters: request.toJson(),
    );
    return RevenueAnalyticsResponse.fromJson(response.data);
  }
}
