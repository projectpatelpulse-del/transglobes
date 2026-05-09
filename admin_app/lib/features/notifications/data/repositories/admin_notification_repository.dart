import 'package:dio/dio.dart';
import '../models/request/broadcast_notification_request.dart';
import '../models/response/broadcast_notification_response.dart';

class AdminNotificationRepository {
  final Dio _dio;

  AdminNotificationRepository(this._dio);

  Future<BroadcastNotificationResponse> broadcastNotification(BroadcastNotificationRequest request) async {
    final response = await _dio.post(
      'admin/notifications/broadcast',
      data: request.toJson(),
    );
    return BroadcastNotificationResponse.fromJson(response.data);
  }
}
