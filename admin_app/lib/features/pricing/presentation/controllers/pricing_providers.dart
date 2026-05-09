import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_provider.dart';
import '../../data/repositories/admin_pricing_repository.dart';

final adminPricingRepositoryProvider = Provider<AdminPricingRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return AdminPricingRepository(dio);
});
