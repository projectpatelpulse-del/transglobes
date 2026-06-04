import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../../../core/theme/app_theme.dart';

// --- Riverpod Providers ---

final serviceCategoriesProvider = FutureProvider<List<dynamic>>((ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('admin/categories');
  final data = response.data;
  if (data is Map && data['categories'] is List) {
    return data['categories'];
  }
  return [];
});

final routesProvider = FutureProvider<List<dynamic>>((ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('admin/routes');
  final data = response.data;
  if (data is Map && data['routes'] is List) {
    return data['routes'];
  }
  return [];
});

final shiftsProvider = FutureProvider<List<dynamic>>((ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('admin/shifts');
  final data = response.data;
  if (data is Map && data['shifts'] is List) {
    return data['shifts'];
  }
  return [];
});

class ServicesRoutesShiftsScreen extends ConsumerStatefulWidget {
  const ServicesRoutesShiftsScreen({super.key});

  @override
  ConsumerState<ServicesRoutesShiftsScreen> createState() =>
      _ServicesRoutesShiftsScreenState();
}

class _ServicesRoutesShiftsScreenState
    extends ConsumerState<ServicesRoutesShiftsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.pageBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.topBarBackground,
        elevation: 0,
        title: const Text(
          'Services, Routes & Shifts',
          style: TextStyle(
            color: AppTheme.textPrimaryDark,
            fontWeight: FontWeight.w900,
            fontSize: 30,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondaryDark,
          indicatorColor: AppTheme.primaryColor,
          tabs: const [
            Tab(icon: Icon(Icons.category_outlined), text: 'Service Categories'),
            Tab(icon: Icon(Icons.map_outlined), text: 'Routes'),
            Tab(icon: Icon(Icons.schedule_outlined), text: 'Shifts'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCategoriesTab(),
          _buildRoutesTab(),
          _buildShiftsTab(),
        ],
      ),
    );
  }

  // --- TAB 1: SERVICE CATEGORIES ---
  Widget _buildCategoriesTab() {
    final categoriesAsync = ref.watch(serviceCategoriesProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primaryColor,
        onPressed: () => _showAddCategoryDialog(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: categoriesAsync.when(
        data: (categories) {
          if (categories.isEmpty) {
            return _buildEmptyState(
              icon: Icons.category_outlined,
              title: 'No Categories Found',
              subtitle: 'Create a service category like Cab, Logistics, or Shuttle.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: categories.length,
            itemBuilder: (context, idx) {
              final cat = categories[idx] as Map<String, dynamic>;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.lineSoft),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                      radius: 26,
                      child: const Icon(
                        Icons.local_taxi_outlined,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cat['name']?.toString() ?? 'Unnamed Category',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimaryDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Type: ${cat['type']?.toString().toUpperCase() ?? "N/A"}',
                            style: const TextStyle(
                              color: AppTheme.textSecondaryDark,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Base: ₹${cat['baseFare'] ?? 0}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimaryDark,
                          ),
                        ),
                        Text(
                          '₹${cat['ratePerKm'] ?? 0}/km',
                          style: const TextStyle(
                            color: AppTheme.textSecondaryDark,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  void _showAddCategoryDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final typeCtrl = TextEditingController(text: 'cab');
    final baseFareCtrl = TextEditingController(text: '50');
    final ratePerKmCtrl = TextEditingController(text: '15');
    final ratePerMinCtrl = TextEditingController(text: '2');

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Add Service Category'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Name (e.g. Sedan, Mini)'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: typeCtrl.text,
                items: const [
                  DropdownMenuItem(value: 'cab', child: Text('Cab')),
                  DropdownMenuItem(value: 'logistics', child: Text('Logistics')),
                  DropdownMenuItem(value: 'shuttle', child: Text('Shuttle')),
                ],
                onChanged: (v) => typeCtrl.text = v ?? 'cab',
                decoration: const InputDecoration(labelText: 'Service Type'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: baseFareCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Base Fare (₹)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ratePerKmCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Rate Per Km (₹)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ratePerMinCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Rate Per Minute (₹)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final dio = ref.read(dioProvider);
                await dio.post('admin/categories', data: {
                  'name': nameCtrl.text.trim(),
                  'type': typeCtrl.text.trim(),
                  'baseFare': double.tryParse(baseFareCtrl.text) ?? 50,
                  'ratePerKm': double.tryParse(ratePerKmCtrl.text) ?? 15,
                  'ratePerMinute': double.tryParse(ratePerMinCtrl.text) ?? 2,
                });
                ref.invalidate(serviceCategoriesProvider);
                if (mounted) Navigator.pop(dialogCtx);
              } catch (e) {
                _showErrorSnackBar(e);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // --- TAB 2: ROUTES ---
  Widget _buildRoutesTab() {
    final routesAsync = ref.watch(routesProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primaryColor,
        onPressed: () => _showAddRouteDialog(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: routesAsync.when(
        data: (routes) {
          if (routes.isEmpty) {
            return _buildEmptyState(
              icon: Icons.map_outlined,
              title: 'No Routes Found',
              subtitle: 'Define routes connecting stations, cities, or hubs.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: routes.length,
            itemBuilder: (context, idx) {
              final route = routes[idx] as Map<String, dynamic>;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.lineSoft),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppTheme.accentColor.withOpacity(0.1),
                      radius: 26,
                      child: const Icon(
                        Icons.route_outlined,
                        color: AppTheme.accentColor,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            route['name']?.toString() ?? 'Unnamed Route',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimaryDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'From: ${route['startLocation'] ?? "N/A"}  →  To: ${route['endLocation'] ?? "N/A"}',
                            style: const TextStyle(
                              color: AppTheme.textSecondaryDark,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (route['distance'] != null)
                      Text(
                        '${route['distance']} km',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  void _showAddRouteDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final startCtrl = TextEditingController();
    final endCtrl = TextEditingController();
    final distanceCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Add Route'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Route Name (e.g. Route A-B)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: startCtrl,
                decoration: const InputDecoration(labelText: 'Start Location / Station'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: endCtrl,
                decoration: const InputDecoration(labelText: 'End Location / Station'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: distanceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Distance (km)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final dio = ref.read(dioProvider);
                await dio.post('admin/routes', data: {
                  'name': nameCtrl.text.trim(),
                  'startLocation': startCtrl.text.trim(),
                  'endLocation': endCtrl.text.trim(),
                  'distance': double.tryParse(distanceCtrl.text) ?? 0,
                });
                ref.invalidate(routesProvider);
                if (mounted) Navigator.pop(dialogCtx);
              } catch (e) {
                _showErrorSnackBar(e);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // --- TAB 3: SHIFTS ---
  Widget _buildShiftsTab() {
    final shiftsAsync = ref.watch(shiftsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primaryColor,
        onPressed: () => _showAddShiftDialog(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: shiftsAsync.when(
        data: (shifts) {
          if (shifts.isEmpty) {
            return _buildEmptyState(
              icon: Icons.schedule_outlined,
              title: 'No Shifts Found',
              subtitle: 'Schedule work shifts and driver schedules.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: shifts.length,
            itemBuilder: (context, idx) {
              final shift = shifts[idx] as Map<String, dynamic>;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.lineSoft),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppTheme.success.withOpacity(0.1),
                      radius: 26,
                      child: const Icon(
                        Icons.timer_outlined,
                        color: AppTheme.success,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            shift['name']?.toString() ?? 'Unnamed Shift',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimaryDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Time: ${shift['startTime'] ?? "N/A"} - ${shift['endTime'] ?? "N/A"}',
                            style: const TextStyle(
                              color: AppTheme.textSecondaryDark,
                              fontSize: 13,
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
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  void _showAddShiftDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final startCtrl = TextEditingController(text: '09:00 AM');
    final endCtrl = TextEditingController(text: '05:00 PM');

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Add Shift'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Shift Name (e.g. Morning Shift)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: startCtrl,
                decoration: const InputDecoration(labelText: 'Start Time'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: endCtrl,
                decoration: const InputDecoration(labelText: 'End Time'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final dio = ref.read(dioProvider);
                await dio.post('admin/shifts', data: {
                  'name': nameCtrl.text.trim(),
                  'startTime': startCtrl.text.trim(),
                  'endTime': endCtrl.text.trim(),
                });
                ref.invalidate(shiftsProvider);
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
              } catch (e) {
                _showErrorSnackBar(e);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // --- Helper UI Widgets ---
  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Container(
        width: 560,
        padding: const EdgeInsets.all(24),
        margin: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.lineSoft),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppTheme.primaryColor),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimaryDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textSecondaryDark),
            ),
          ],
        ),
      ),
    );
  }

  void _showErrorSnackBar(Object e) {
    String msg = e.toString();
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        msg = data['message'].toString();
      }
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red,
      ),
    );
  }
}
