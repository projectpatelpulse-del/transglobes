import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_provider.dart';
import '../../data/repositories/admin_corporate_repository.dart';

final adminCorporateRepositoryProvider = Provider<AdminCorporateRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return AdminCorporateRepository(dio);
});
