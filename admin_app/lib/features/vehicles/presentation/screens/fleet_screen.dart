import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/models/vehicle.dart';
import '../../presentation/providers/vehicle_provider.dart';
import '../../../../shared/widgets/network_avatar.dart';
import '../../../../core/theme/app_theme.dart';
import '../widgets/add_vehicle_dialog.dart';
import '../widgets/edit_vehicle_dialog.dart';

class FleetScreen extends ConsumerStatefulWidget {
  const FleetScreen({super.key});

  @override
  ConsumerState<FleetScreen> createState() => _FleetScreenState();
}

class _FleetScreenState extends ConsumerState<FleetScreen> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vehiclesAsyncValue = ref.watch(vehiclesProvider);
    final currentFilter = ref.watch(vehicleFilterProvider);

    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildTabs(ref, currentFilter),
            _buildFilterPills(),
            Expanded(
              child: vehiclesAsyncValue.when(
                data: (vehicles) {
                  final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
                  final statusFilter = ref.watch(statusFilterProvider);
                  final needsInspection = ref.watch(needsInspectionProvider);
                  final insuranceFilter = ref.watch(insuranceFilterProvider);

                  final filteredVehicles = vehicles.where((v) {
                    bool typeMatch = false;
                    if (currentFilter == VehicleFilter.all) {
                      typeMatch = true;
                    } else if (currentFilter == VehicleFilter.car) {
                      typeMatch = v.type == VehicleType.car;
                    } else if (currentFilter == VehicleFilter.truck) {
                      typeMatch = v.type == VehicleType.truck;
                    } else if (currentFilter == VehicleFilter.bus) {
                      typeMatch = v.type == VehicleType.bus;
                    }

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

                  if (filteredVehicles.isEmpty) {
                    return const Center(
                      child: Text(
                        "No vehicles found matching criteria.",
                        style: TextStyle(color: AppTheme.textSecondaryDark),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(vehiclesProvider);
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: filteredVehicles.length,
                      itemBuilder: (context, index) {
                        final vehicle = filteredVehicles[index];
                        final isExpired =
                            vehicle.status == VehicleStatus.expired;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () {
                              _showVehicleDetails(context, vehicle);
                            },
                            child: (isExpired || vehicle.needsInspection)
                                ? _buildInspectionCard(vehicle)
                                : _buildVehicleCard(vehicle),
                          ),
                        );
                      },
                    ),
                  );
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(color: Color(0xFF135BEC)),
                ),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Color(0xFFF43F5E),
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Failed to load fleet data.",
                        style: TextStyle(color: AppTheme.textPrimaryDark),
                      ),
                      TextButton(
                        onPressed: () => ref.invalidate(vehiclesProvider),
                        child: const Text(
                          "Retry",
                          style: TextStyle(color: Color(0xFF135BEC)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddVehicleDialog(context);
        },
        backgroundColor: const Color(0xFF135BEC),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildHeader() {
    if (_isSearching) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.lineSoft),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search,
                      color: Color(0xFF64748B),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        style: const TextStyle(
                          color: AppTheme.textPrimaryDark,
                          fontSize: 14,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Search plate, vin, name...',
                          hintStyle: TextStyle(
                            color: AppTheme.textSecondaryDark,
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (val) {
                          ref
                              .read(searchQueryProvider.notifier)
                              .updateQuery(val);
                        },
                      ),
                    ),
                    if (_searchController.text.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          ref
                              .read(searchQueryProvider.notifier)
                              .updateQuery('');
                          setState(() {});
                        },
                        child: const Icon(
                          Icons.close,
                          color: AppTheme.textSecondaryDark,
                          size: 16,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () {
                setState(() {
                  _isSearching = false;
                  _searchController.clear();
                  ref.read(searchQueryProvider.notifier).updateQuery('');
                });
              },
              child: const Text(
                "Cancel",
                style: TextStyle(
                  color: Color(0xFF135BEC),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (MediaQuery.of(context).size.width < 900)
            GestureDetector(
              onTap: () => Scaffold.of(context).openDrawer(),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.lineSoft),
                ),
                child: const Icon(Icons.menu, color: AppTheme.textPrimaryDark, size: 20),
              ),
            ),
          const SizedBox(width: 8),
          const Text(
            "Transglobe Fleet",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimaryDark,
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                _isSearching = true;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.lineSoft),
              ),
              child: const Icon(Icons.search, color: AppTheme.textPrimaryDark, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs(WidgetRef ref, VehicleFilter currentFilter) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.lineSoft, width: 1)),
      ),
      child: Row(
        children: [
          _buildTab("All", VehicleFilter.all, currentFilter, ref),
          _buildTab("Cars", VehicleFilter.car, currentFilter, ref),
          _buildTab("Trucks", VehicleFilter.truck, currentFilter, ref),
          _buildTab("Buses", VehicleFilter.bus, currentFilter, ref),
        ],
      ),
    );
  }

  Widget _buildTab(
    String title,
    VehicleFilter filter,
    VehicleFilter currentFilter,
    WidgetRef ref,
  ) {
    final isActive = filter == currentFilter;
    return Expanded(
      child: GestureDetector(
        onTap: () => ref.read(vehicleFilterProvider.notifier).setFilter(filter),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 12),
          child: Container(
            decoration: isActive
                ? const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Color(0xFF135BEC), width: 2),
                    ),
                  )
                : null,
            padding: const EdgeInsets.only(bottom: 8),
            alignment: Alignment.center,
            child: Text(
              title,
              style: TextStyle(
                color: isActive
                    ? const Color(0xFF135BEC)
                    : AppTheme.textSecondaryDark,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showStatusFilterSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Filter by Status",
                style: TextStyle(
                  color: AppTheme.textPrimaryDark,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildStatusFilterOption(ref, "All Statuses", null),
              _buildStatusFilterOption(ref, "Active", VehicleStatus.active),
              _buildStatusFilterOption(
                ref,
                "Maintenance",
                VehicleStatus.maintenance,
              ),
              _buildStatusFilterOption(ref, "Inactive", VehicleStatus.inactive),
              _buildStatusFilterOption(ref, "Expired", VehicleStatus.expired),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusFilterOption(
    WidgetRef ref,
    String label,
    VehicleStatus? status,
  ) {
    final currentStatus = ref.watch(statusFilterProvider);
    final isSelected = currentStatus == status;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: const TextStyle(color: Colors.black)),
      trailing: isSelected
          ? const Icon(Icons.check, color: Color(0xFF135BEC))
          : null,
      onTap: () {
        ref.read(statusFilterProvider.notifier).setFilter(status);
        Navigator.pop(context);
      },
    );
  }

  void _showInsuranceFilterSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Filter by Insurance",
                style: TextStyle(
                  color: AppTheme.textPrimaryDark,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildInsuranceFilterOption(ref, "All Insurance", InsuranceFilter.all),
              _buildInsuranceFilterOption(ref, "Valid", InsuranceFilter.valid),
              _buildInsuranceFilterOption(ref, "Expiring Soon", InsuranceFilter.expiringSoon),
              _buildInsuranceFilterOption(ref, "Expired", InsuranceFilter.expired),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInsuranceFilterOption(
    WidgetRef ref,
    String label,
    InsuranceFilter filter,
  ) {
    final currentFilter = ref.watch(insuranceFilterProvider);
    final isSelected = currentFilter == filter;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: const TextStyle(color: Colors.black)),
      trailing: isSelected
          ? const Icon(Icons.check, color: Color(0xFF135BEC))
          : null,
      onTap: () {
        ref.read(insuranceFilterProvider.notifier).setFilter(filter);
        Navigator.pop(context);
      },
    );
  }

  Widget _buildFilterPills() {
    final statusFilter = ref.watch(statusFilterProvider);
    final needsInspection = ref.watch(needsInspectionProvider);
    final insuranceFilter = ref.watch(insuranceFilterProvider);

    String statusLabel = "Status";
    if (statusFilter == VehicleStatus.active) statusLabel = "Active";
    if (statusFilter == VehicleStatus.inactive) statusLabel = "Inactive";
    if (statusFilter == VehicleStatus.maintenance) statusLabel = "Maintenance";
    if (statusFilter == VehicleStatus.expired) statusLabel = "Expired";

    String insuranceLabel = "Insurance";
    if (insuranceFilter == InsuranceFilter.valid) insuranceLabel = "Valid";
    if (insuranceFilter == InsuranceFilter.expiringSoon) insuranceLabel = "Soon";
    if (insuranceFilter == InsuranceFilter.expired) insuranceLabel = "Expired";

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _showStatusFilterSheet(context, ref),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: statusFilter != null
                    ? const Color(0xFF135BEC)
                    : const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Text(
                    statusLabel,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.expand_more, color: Colors.white, size: 16),
                ],
              ),
            ),
          ),
          GestureDetector(
            onTap: () => _showInsuranceFilterSheet(context, ref),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: insuranceFilter != InsuranceFilter.all
                    ? const Color(0xFF135BEC)
                    : const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Text(
                    insuranceLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.expand_more, color: Colors.white, size: 16),
                ],
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              ref.read(needsInspectionProvider.notifier).toggle();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: needsInspection
                    ? const Color(0xFF135BEC)
                    : const Color(0xFF135BEC).withOpacity(0.1),
                border: Border.all(
                  color: const Color(0xFF135BEC).withOpacity(0.5),
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "Needs Inspection",
                style: TextStyle(
                  color: needsInspection
                      ? Colors.white
                      : const Color(0xFF135BEC),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showVehicleDetails(BuildContext context, Vehicle vehicle) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: Color(0xFF101622),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D364A),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: NetworkAvatarBox(
                          imageUrl: vehicle.imageUrl,
                          name: vehicle.name,
                          size: 120,
                          shape: BoxShape.rectangle,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      vehicle.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      vehicle.plateNumber,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF135BEC),
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 32),
                    _buildDetailRow("Vehicle Type", vehicle.type.name.toUpperCase()),
                    const Divider(color: Color(0xFF2D364A), height: 32),
                    if (vehicle.brand.isNotEmpty) ...[
                      _buildDetailRow("Brand", vehicle.brand),
                      const Divider(color: Color(0xFF2D364A), height: 32),
                    ],
                    if (vehicle.model.isNotEmpty) ...[
                      _buildDetailRow("Model", vehicle.model),
                      const Divider(color: Color(0xFF2D364A), height: 32),
                    ],
                    if (vehicle.year.isNotEmpty) ...[
                      _buildDetailRow("Year", vehicle.year),
                      const Divider(color: Color(0xFF2D364A), height: 32),
                    ],
                    if (vehicle.type == VehicleType.truck) ...[
                      _buildDetailRow("Load Capacity", "${vehicle.truckLoadCapacity} Tons"),
                      const Divider(color: Color(0xFF2D364A), height: 32),
                    ],
                    _buildDetailRow("Price Per Km", "₹${vehicle.pricePerKm}"),
                    const Divider(color: Color(0xFF2D364A), height: 32),
                    _buildDetailRow("Loading/Unloading Charges", "₹${vehicle.loadingUnloadingCharges}"),
                    const Divider(color: Color(0xFF2D364A), height: 32),
                    _buildDetailRow("VIN Number", vehicle.vin),
                    const Divider(color: Color(0xFF2D364A), height: 32),
                    _buildDetailRow(
                      "Status",
                      vehicle.status.name.toUpperCase(),
                      color: _getStatusColor(vehicle.status),
                    ),
                    const Divider(color: Color(0xFF2D364A), height: 32),
                    _buildDetailRow(
                      "Insurance Expiry",
                      DateFormat(
                        'MMM dd, yyyy',
                      ).format(vehicle.insuranceExpiry),
                    ),
                    const Divider(color: Color(0xFF2D364A), height: 32),
                    if (vehicle.mileage != null) ...[
                      _buildDetailRow(
                        "Mileage",
                        "${NumberFormat('#,###').format(vehicle.mileage)} km",
                      ),
                      const Divider(color: Color(0xFF2D364A), height: 32),
                    ],
                    if (vehicle.batteryLevel != null) ...[
                      _buildDetailRow(
                        "Battery Level",
                        "${(vehicle.batteryLevel! * 100).toInt()}%",
                      ),
                      const Divider(color: Color(0xFF2D364A), height: 32),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF135BEC),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          _showEditVehicleDialog(context, vehicle);
                        },
                        child: const Text(
                          'Edit Vehicle',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFF43F5E)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          _showDeleteConfirmationDialog(context, ref, vehicle);
                        },
                        child: const Text(
                          'Delete Vehicle',
                          style: TextStyle(
                            color: Color(0xFFF43F5E),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    Color color = Colors.white,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _showAddVehicleDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddVehicleDialog(),
    );
  }

  void _showEditVehicleDialog(BuildContext context, Vehicle vehicle) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditVehicleDialog(vehicle: vehicle),
    );
  }

  Color _getStatusColor(VehicleStatus status) {
    switch (status) {
      case VehicleStatus.active:
        return const Color(0xFF10B981); // Success
      case VehicleStatus.inactive:
        return const Color(0xFF64748B); // Neutral
      case VehicleStatus.maintenance:
        return const Color(0xFFF59E0B); // Warning
      case VehicleStatus.expired:
        return const Color(0xFFF43F5E); // Danger
    }
  }

  void _showDeleteConfirmationDialog(BuildContext parentContext, WidgetRef ref, Vehicle vehicle) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF101622),
        title: const Text('Delete Vehicle', style: TextStyle(color: Colors.white)),
        content: Text('Are you sure you want to delete ${vehicle.name} (${vehicle.plateNumber})?', 
            style: const TextStyle(color: Color(0xFF94A3B8))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF94A3B8))),
          ),
          TextButton(
            onPressed: () async {

  // close confirmation dialog only
  Navigator.pop(dialogContext);

  ScaffoldMessenger.of(parentContext).showSnackBar(
    const SnackBar(
      content: Text('Deleting vehicle...'),
      duration: Duration(seconds: 1),
    ),
  );

  try {
    final success = await ref
        .read(vehicleRepositoryProvider)
        .deleteVehicle(vehicle.id);

    if (success) {

      // remove instantly from local state
      ref
          .read(vehiclesProvider.notifier)
          .removeVehicle(vehicle.id);

      // close bottom sheet safely
      if (Navigator.canPop(parentContext)) {
        Navigator.pop(parentContext);
      }

      if (parentContext.mounted) {
        ScaffoldMessenger.of(parentContext).showSnackBar(
          const SnackBar(
            content: Text('Vehicle deleted successfully'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      }

    } else {
      throw Exception('Delete failed');
    }

  } catch (e) {

    if (parentContext.mounted) {
      ScaffoldMessenger.of(parentContext).showSnackBar(
        SnackBar(
          content: Text('Error deleting vehicle: $e'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
    }

  }
},
            child: const Text('Delete', style: TextStyle(color: Color(0xFFF43F5E))),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleCard(Vehicle vehicle) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final formattedDate = dateFormat.format(vehicle.insuranceExpiry);

    String info2Label = "";
    String info2Value = "";
    Color info2Color = Colors.white;

    if (vehicle.mileage != null) {
      info2Label = "LAST MAINTENANCE";
      info2Value = "${NumberFormat('#,###').format(vehicle.mileage)} km ago";
    } else if (vehicle.batteryLevel != null) {
      info2Label = "CHARGING";
      info2Value = "${(vehicle.batteryLevel! * 100).toInt()}%";
      info2Color = const Color(0xFF10B981);
    } else {
      info2Label = "PLATE NUMBER";
      info2Value = vehicle.plateNumber;
    }

    final statusColor = _getStatusColor(vehicle.status);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B), // Premium dark contrast card background
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF475569), width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: NetworkAvatarBox(
                    imageUrl: vehicle.imageUrl,
                    name: vehicle.name,
                    size: 64,
                    shape: BoxShape.rectangle,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            vehicle.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.2,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: statusColor.withOpacity(0.5), width: 1.5),
                          ),
                          child: Text(
                            vehicle.status.name.toUpperCase(),
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w400,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF334155),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            vehicle.plateNumber,
                            style: const TextStyle(
                              color: Color(0xFFE2E8F0),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Type: ${vehicle.type.name.toUpperCase()}",
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFF334155), height: 1, thickness: 1.5),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "INSURANCE EXPIRY",
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formattedDate,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info2Label,
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      info2Value,
                      style: TextStyle(
                        color: info2Color,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInspectionCard(Vehicle vehicle) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final formattedDate = dateFormat.format(vehicle.insuranceExpiry);
    final cardColor = vehicle.status == VehicleStatus.expired
        ? const Color(0xFFF43F5E)
        : const Color(0xFFF59E0B);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        border: Border.all(
          color: cardColor.withOpacity(0.7),
          width: 2.0,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: cardColor.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: cardColor.withOpacity(0.5), width: 2),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: NetworkAvatarBox(
                            imageUrl: vehicle.imageUrl,
                            name: vehicle.name,
                            size: 64,
                            shape: BoxShape.rectangle,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(right: 110),
                              child: Text(
                                vehicle.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF334155),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    vehicle.plateNumber,
                                    style: const TextStyle(
                                      color: Color(0xFFE2E8F0),
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "Type: ${vehicle.type.name.toUpperCase()}",
                                  style: const TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Color(0xFF334155), height: 1, thickness: 1.5),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "INSURANCE EXPIRY",
                              style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              vehicle.status == VehicleStatus.expired
                                  ? "EXPIRED ($formattedDate)"
                                  : "INSPECTION DUE SOON",
                              style: TextStyle(
                                color: cardColor,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "STATUS ACTION",
                              style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              vehicle.status.name.toUpperCase(),
                              style: TextStyle(
                                color: cardColor,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 13),
                    const SizedBox(width: 4),
                    Text(
                      vehicle.status == VehicleStatus.expired
                          ? "URGENT ACTION"
                          : "INSPECTION REQ",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
