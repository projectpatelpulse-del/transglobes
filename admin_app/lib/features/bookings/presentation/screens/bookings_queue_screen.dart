import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../drivers/data/models/request/driver_list_request.dart';
import '../../data/models/request/booking_list_request.dart';
import '../../data/models/response/booking_list_response.dart';
import '../controllers/booking_list_controller.dart';
import '../../../drivers/presentation/controllers/driver_list_controller.dart';
import '../../../drivers/data/models/response/driver_list_response.dart';
import '../../../../core/network/dio_provider.dart';
import 'package:dio/dio.dart';

class BookingsQueueScreen extends ConsumerStatefulWidget {
  const BookingsQueueScreen({super.key});

  @override
  ConsumerState<BookingsQueueScreen> createState() => _BookingsQueueScreenState();
}

class _BookingsQueueScreenState extends ConsumerState<BookingsQueueScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_handleTabSelection);
    
    // Fetch initial bookings (Cabs)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(bookingListControllerProvider.notifier).getBookings(BookingListRequest(type: 'ride'));
    });
  }

  void _handleTabSelection() {
    if (_tabController.indexIsChanging) return;
    _refreshCurrentTab();
  }

  void _refreshCurrentTab() {
    final type = _getCurrentType();
    ref.read(bookingListControllerProvider.notifier).getBookings(BookingListRequest(type: type));
  }

  String _getCurrentType() {
    if (_tabController.index == 0) return 'ride'; // Cabs
    if (_tabController.index == 1) return 'shuttle'; // Bus
    return 'logistics'; // Truck
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabSelection);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(bookingListControllerProvider);

    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      appBar: AppBar(
        title: Text(
          'Ride Queue',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: MediaQuery.of(context).size.width < 600 ? 20 : 34,
            color: AppTheme.textPrimaryDark,
          ),
        ),
        backgroundColor: AppTheme.topBarBackground,
        elevation: 0,
        leading: MediaQuery.of(context).size.width < 900 
          ? IconButton(
              icon: const Icon(Icons.menu, color: AppTheme.textPrimaryDark),
              onPressed: () => Scaffold.of(context).openDrawer(),
            )
          : null,
        actions: [
          IconButton(
            onPressed: _refreshCurrentTab,
            icon: const Icon(Icons.refresh, color: AppTheme.textPrimaryDark),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondaryDark,
          indicatorColor: AppTheme.primaryColor,
          tabs: const [
            Tab(text: 'Cabs'),
            Tab(text: 'Bus'),
            Tab(text: 'Truck'),
          ],
        ),
      ),
      body: bookingsAsync.when(
        data: (response) => response.bookings.isEmpty
            ? const _EmptyState()
            : RefreshIndicator(
                onRefresh: () async => _refreshCurrentTab(),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  itemCount: response.bookings.length,
                  itemBuilder: (context, index) => _RideQueueCard(ride: response.bookings[index]),
                ),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: AppTheme.danger, size: 48),
              const SizedBox(height: 16),
              Text(
                'Failed to load ride queue',
                style: const TextStyle(color: AppTheme.textSecondaryDark),
              ),
              const SizedBox(height: 8),
              Text(
                err.toString(),
                style: const TextStyle(color: AppTheme.textSecondaryDark, fontSize: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _refreshCurrentTab,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, color: Colors.grey[500], size: 56),
          const SizedBox(height: 16),
          const Text(
            'No pending ride requests',
            style: TextStyle(color: AppTheme.textPrimaryDark, fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Text(
            'New bookings will appear here before drivers receive them.',
            style: TextStyle(color: AppTheme.textSecondaryDark, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _RideQueueCard extends StatelessWidget {
  final BookingData ride;

  const _RideQueueCard({required this.ride});

  @override
  Widget build(BuildContext context) {
    final createdAt = DateTime.tryParse(ride.createdAt) ?? DateTime.now();
    final rideId = ride.bookingId;
    final fare = ride.fare;
    final rideMode = ride.type;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.lineSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'REQUEST #${rideId.isEmpty ? 'NEW' : rideId.substring(rideId.length > 6 ? rideId.length - 6 : 0).toUpperCase()}',
                  style: const TextStyle(
                    color: AppTheme.textPrimaryDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              _statusBadge(ride.status),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            ride.userId,
            style: const TextStyle(color: AppTheme.textPrimaryDark, fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          _routeRow(
            Icons.trip_origin,
            ride.pickup,
            Icons.location_on_outlined,
            ride.drop,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _chip(Icons.directions_car_outlined, rideMode),
              _chip(Icons.payments_outlined, '₹${fare.toStringAsFixed(0)}'),
              _chip(Icons.schedule_outlined, DateFormat('MMM dd, hh:mm a').format(createdAt)),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showAssignDialog(context),
              icon: const Icon(Icons.how_to_reg_outlined, size: 18),
              label: const Text(
                'ASSIGN DRIVER',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color color;
    String text = status.toUpperCase();

    switch (status.toLowerCase()) {
      case 'pending':
        color = const Color(0xFFFBBF24); // Orange
        break;
      case 'confirmed':
      case 'accepted':
        color = Colors.green;
        break;
      case 'processing':
      case 'in_transit':
        color = Colors.blue;
        break;
      case 'delivered':
      case 'completed':
        color = Colors.teal;
        break;
      case 'cancelled':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }

    return _badge(text, color);
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F8),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.lineSoft),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppTheme.textSecondaryDark),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: AppTheme.textSecondaryDark, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _routeRow(IconData startIcon, String start, IconData endIcon, String end) {
    return Row(
      children: [
        Column(
          children: [
            Icon(startIcon, color: Colors.greenAccent.shade400, size: 16),
            const SizedBox(height: 8),
            Container(width: 1, height: 24, color: AppTheme.borderDark),
            const SizedBox(height: 8),
            Icon(endIcon, color: Colors.redAccent.shade100, size: 16),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                start,
                style: const TextStyle(
                  color: AppTheme.textPrimaryDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                end,
                style: const TextStyle(
                  color: AppTheme.textPrimaryDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showAssignDialog(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.backgroundColorDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.8,
          minChildSize: 0.55,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Consumer(
              builder: (context, ref, _) {
                final driversAsync = ref.watch(driverListControllerProvider);
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Assign Driver',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Select an available driver for this ride request.',
                        style: TextStyle(color: Colors.grey[400], fontSize: 12),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: driversAsync.when(
                          data: (response) {
                            if (response.drivers.isEmpty) {
                              return const Center(
                                child: Text('No drivers found', style: TextStyle(color: Colors.white70)),
                              );
                            }

                            final sortedDrivers = response.drivers;

                            return ListView.separated(
                              controller: scrollController,
                              itemCount: sortedDrivers.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final driver = sortedDrivers[index];
                                return _DriverTile(
                                  driver: driver,
                                  onAssign: () async {
                                    Navigator.pop(sheetContext);
                                    await _assignDriver(context, ref, driver);
                                  },
                                );
                              },
                            );
                          },
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (err, _) => Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Failed to load drivers: $err',
                                  style: const TextStyle(color: Colors.white70),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: () => ref.read(driverListControllerProvider.notifier).getDrivers(DriverListRequest()),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _assignDriver(BuildContext context, WidgetRef ref, DriverData driver) async {
    try {
      final dio = ref.read(dioProvider);
      final rideId = ride.bookingId;
      final response = await dio.put(
        'admin/bookings/$rideId',
        data: {
          'driverId': driver.driverId,
        },
      );

      if (response.statusCode == 200) {
        ref.read(bookingListControllerProvider.notifier).getBookings(BookingListRequest(type: 'ride'));
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Assigned to ${driver.name}'),
              backgroundColor: Colors.green.shade600,
            ),
          );
        }
      } else {
        throw Exception('Unexpected status ${response.statusCode}');
      }
    } on DioException catch (e) {
      final responseData = e.response?.data;
      String message = e.message ?? 'Failed to assign driver';
      if (responseData is Map && responseData['message'] != null) {
        message = responseData['message'].toString();
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to assign driver: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  String _stringValue(dynamic value, [String fallback = '']) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }

  double _doubleValue(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}

class _DriverTile extends StatelessWidget {
  final DriverData driver;
  final VoidCallback onAssign;

  const _DriverTile({
    required this.driver,
    required this.onAssign,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = driver.status == 'approved' ? Colors.greenAccent : Colors.orangeAccent;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceColorDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderDark),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: statusColor.withOpacity(0.12),
          child: Text(
            driver.name.isNotEmpty ? driver.name[0].toUpperCase() : 'D',
            style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          driver.name,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          [
            driver.vehicleType,
            driver.phone,
            driver.status,
          ].where((item) => item.trim().isNotEmpty).join(' • '),
          style: TextStyle(color: Colors.grey[400], fontSize: 12),
        ),
        trailing: ElevatedButton(
          onPressed: onAssign,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
          ),
          child: const Text('Assign'),
        ),
      ),
    );
  }
}
