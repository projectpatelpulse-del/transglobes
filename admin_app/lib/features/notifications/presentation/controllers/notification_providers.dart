import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_provider.dart';
import '../../data/repositories/admin_notification_repository.dart';

final adminNotificationRepositoryProvider = Provider<AdminNotificationRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return AdminNotificationRepository(dio);
});
