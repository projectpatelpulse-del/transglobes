import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../data/models/request/broadcast_notification_request.dart';
import '../../data/models/response/broadcast_notification_response.dart';
import 'notification_providers.dart';

class BroadcastNotificationController extends StateNotifier<AsyncValue<BroadcastNotificationResponse>> {
  final Ref _ref;

  BroadcastNotificationController(this._ref) : super( AsyncValue.data(BroadcastNotificationResponse(success: false, message: '', notificationId: '', scheduledAt: '', estimatedRecipients: 0)));

  Future<void> broadcast(BroadcastNotificationRequest request) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => 
      _ref.read(adminNotificationRepositoryProvider).broadcastNotification(request)
    );
  }
}

final broadcastNotificationControllerProvider = 
    StateNotifierProvider<BroadcastNotificationController, AsyncValue<BroadcastNotificationResponse>>((ref) {
  return BroadcastNotificationController(ref);
});
