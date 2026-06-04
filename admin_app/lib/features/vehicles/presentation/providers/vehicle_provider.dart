import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../domain/models/vehicle.dart';
import '../../data/repositories/vehicle_repository.dart';

import '../../../../core/network/dio_provider.dart';

final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return VehicleRepository(dio);
});

class VehiclesNotifier extends StateNotifier<AsyncValue<List<Vehicle>>> {
  final VehicleRepository _repository;

  VehiclesNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadVehicles();
  }

  Future<void> loadVehicles() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.getVehicles());
  }

  void removeVehicle(String vehicleId) {
    final currentList = state.value;
    if (currentList != null) {
      state = AsyncValue.data(
        currentList.where((v) => v.id != vehicleId).toList(),
      );
    }
  }
}

final vehiclesProvider =
    StateNotifierProvider<VehiclesNotifier, AsyncValue<List<Vehicle>>>((ref) {
  final repository = ref.watch(vehicleRepositoryProvider);
  return VehiclesNotifier(repository);
});

enum VehicleFilter { all, car, truck, bus }
enum InsuranceFilter { all, valid, expiringSoon, expired }

class VehicleFilterNotifier extends Notifier<VehicleFilter> {
  @override
  VehicleFilter build() => VehicleFilter.all;

  void setFilter(VehicleFilter filter) {
    state = filter;
  }
}

final vehicleFilterProvider =
    NotifierProvider<VehicleFilterNotifier, VehicleFilter>(
      () => VehicleFilterNotifier(),
    );

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => "";

  void updateQuery(String query) {
    state = query;
  }
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  () => SearchQueryNotifier(),
);

class StatusFilterNotifier extends Notifier<VehicleStatus?> {
  @override
  VehicleStatus? build() => null;

  void setFilter(VehicleStatus? status) {
    state = status;
  }
}

final statusFilterProvider =
    NotifierProvider<StatusFilterNotifier, VehicleStatus?>(
      () => StatusFilterNotifier(),
    );

class NeedsInspectionNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() {
    state = !state;
  }
}

final needsInspectionProvider = NotifierProvider<NeedsInspectionNotifier, bool>(
  () => NeedsInspectionNotifier(),
);

class InsuranceFilterNotifier extends Notifier<InsuranceFilter> {
  @override
  InsuranceFilter build() => InsuranceFilter.all;

  void setFilter(InsuranceFilter filter) {
    state = filter;
  }
}

final insuranceFilterProvider =
    NotifierProvider<InsuranceFilterNotifier, InsuranceFilter>(
  () => InsuranceFilterNotifier(),
);

final filteredVehiclesProvider = Provider<List<Vehicle>>((ref) {
  final filter = ref.watch(vehicleFilterProvider);
  final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
  final statusFilter = ref.watch(statusFilterProvider);
  final needsInspection = ref.watch(needsInspectionProvider);
  final insuranceFilter = ref.watch(insuranceFilterProvider);
  final vehiclesAsyncValue = ref.watch(vehiclesProvider);

  return vehiclesAsyncValue.maybeWhen(
    data: (vehicles) {
      return vehicles.where((v) {
        bool typeMatch = false;
        if (filter == VehicleFilter.all) {
          typeMatch = true;
        } else if (filter == VehicleFilter.car)
          typeMatch = v.type == VehicleType.car;
        else if (filter == VehicleFilter.truck)
          typeMatch = v.type == VehicleType.truck;
        else if (filter == VehicleFilter.bus)
          typeMatch = v.type == VehicleType.bus;

        bool searchMatch =
            v.name.toLowerCase().contains(searchQuery) ||
            v.plateNumber.toLowerCase().contains(searchQuery) ||
            v.vin.toLowerCase().contains(searchQuery);
            
        bool statusMatch = statusFilter == null || v.status == statusFilter;
        
        bool inspectionMatch = !needsInspection || v.needsInspection;
        
        bool insuranceMatch = true;
        if (insuranceFilter == InsuranceFilter.expired) {
          insuranceMatch = v.insuranceExpiry.isBefore(DateTime.now());
        } else if (insuranceFilter == InsuranceFilter.expiringSoon) {
          final thirtyDaysFromNow = DateTime.now().add(const Duration(days: 30));
          insuranceMatch = v.insuranceExpiry.isAfter(DateTime.now()) && 
                           v.insuranceExpiry.isBefore(thirtyDaysFromNow);
        } else if (insuranceFilter == InsuranceFilter.valid) {
          insuranceMatch = v.insuranceExpiry.isAfter(DateTime.now());
        }

        return typeMatch &&
            searchMatch &&
            statusMatch &&
            inspectionMatch &&
            insuranceMatch;
      }).toList();
    },
    orElse: () => [],
  );
});
