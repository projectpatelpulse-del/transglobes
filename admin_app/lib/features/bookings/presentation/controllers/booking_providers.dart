import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_provider.dart';
import '../../data/repositories/admin_booking_repository.dart';

final adminBookingRepositoryProvider = Provider<AdminBookingRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return AdminBookingRepository(dio);
});
