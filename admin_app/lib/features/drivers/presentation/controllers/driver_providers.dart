import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_provider.dart';
import '../../data/repositories/admin_driver_repository.dart';

final adminDriverRepositoryProvider = Provider<AdminDriverRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return AdminDriverRepository(dio);
});
