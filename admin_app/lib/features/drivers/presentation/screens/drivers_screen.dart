import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';
import '../../domain/models/driver_model.dart';
import '../controllers/driver_list_controller.dart';
import '../../data/models/request/driver_list_request.dart';
import '../../data/models/response/driver_list_response.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/network_avatar.dart';
import '../../../../shared/widgets/community_card.dart';
import '../../../support/presentation/screens/chat_screen.dart';
import 'package:intl/intl.dart';

import '../providers/driver_provider.dart';

final driverSearchQueryProvider = StateProvider<String>((ref) => '');

class DriversScreen extends ConsumerWidget {
  const DriversScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final driversAsync = ref.watch(driverListControllerProvider);
    final filter = ref.watch(driverFilterProvider);
    final searchQuery = ref.watch(driverSearchQueryProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF101622),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101622),
        elevation: 0,
        title: Text(
          'Driver Management',
          style: TextStyle(
            color: Colors.white,
            fontSize: MediaQuery.of(context).size.width < 600 ? 18 : 24,
            fontWeight: FontWeight.w900,
          ),
        ),
        leading: MediaQuery.of(context).size.width < 900 
          ? IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: () => Scaffold.of(context).openDrawer(),
            )
          : null,
        actions: [
          if (MediaQuery.of(context).size.width > 600)
            Container(
              margin: const EdgeInsets.only(right: 16),
              width: MediaQuery.of(context).size.width < 900 ? 200 : 300,
              child: _buildSearchField(ref),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/drivers/new'),
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (MediaQuery.of(context).size.width <= 600)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: _buildSearchField(ref),
              ),
            _buildFilterTabs(ref, filter),
            Expanded(
              child: driversAsync.when(
                data: (response) {
                  final filteredDrivers = response.drivers.where((driver) {
                    if (searchQuery.isEmpty) return true;
                    final query = searchQuery.toLowerCase();
                    return driver.name.toLowerCase().contains(query) ||
                        driver.email.toLowerCase().contains(query) ||
                        driver.phone.toLowerCase().contains(query) ||
                        (driver.vehicleNumberPlate != null && driver.vehicleNumberPlate!.toLowerCase().contains(query)) ||
                        (driver.vehicleModel != null && driver.vehicleModel!.toLowerCase().contains(query));
                  }).toList();

                  if (filteredDrivers.isEmpty) {
                    return const Center(
                      child: Text(
                        'No drivers found',
                        style: TextStyle(color: AppTheme.textSecondaryLight),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () {
                      final status = filter == DriverFilter.all ? null : 
                                    filter == DriverFilter.pending ? 'pending_approval' :
                                    filter == DriverFilter.suspended ? 'suspended' : 'active';
                      return ref.read(driverListControllerProvider.notifier).getDrivers(DriverListRequest(status: status));
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      itemCount: filteredDrivers.length,
                      itemBuilder: (context, index) {
                        return _DriverCard(driver: filteredDrivers[index]);
                      },
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: AppTheme.danger, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        'Error: $e',
                        style: const TextStyle(color: AppTheme.danger),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => ref.refresh(driversProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField(WidgetRef ref) {
    return TextField(
      onChanged: (val) {
        ref.read(driverSearchQueryProvider.notifier).state = val;
      },
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: 'Search drivers...',
        hintStyle: const TextStyle(color: Colors.white38),
        prefixIcon: const Icon(Icons.search, size: 20, color: Colors.white38),
        filled: true,
        fillColor: const Color(0xFF1E293B),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2D364A)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2D364A)),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 0),
      ),
    );
  }

  Widget _buildFilterTabs(WidgetRef ref, DriverFilter current) {
    final filters = [
      (DriverFilter.all, 'All'),
      (DriverFilter.approved, 'Approved'),
      (DriverFilter.pending, 'Pending'),
      (DriverFilter.suspended, 'Suspended'),
    ];

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: filters.map((item) {
          final isSelected = current == item.$1;
          return GestureDetector(
            onTap: () {
              ref.read(driverFilterProvider.notifier).setFilter(item.$1);
              final status = item.$1 == DriverFilter.all ? null : 
                             item.$1 == DriverFilter.pending ? 'pending_approval' :
                             item.$1 == DriverFilter.suspended ? 'suspended' : 'active';
              ref.read(driverListControllerProvider.notifier).getDrivers(DriverListRequest(status: status));
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryColor : const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppTheme.primaryColor : const Color(0xFF2D364A),
                ),
              ),
              child: Center(
                child: Text(
                  item.$2,
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF64748B),
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _DriverCard extends ConsumerWidget {
  final DriverData driver;
  const _DriverCard({required this.driver});

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
      case 'active':
        return AppTheme.success;
      case 'pending':
      case 'pending_approval':
        return AppTheme.warning;
      case 'suspended':
        return AppTheme.danger;
      default:
        return AppTheme.textMutedLight;
    }
  }

  void _showWarnDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColorDark,
        title: Text('Warn ${driver.name}', style: const TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Enter reason for warning:', style: TextStyle(color: AppTheme.textSecondaryLight)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'e.g. Inappropriate behavior...',
                hintStyle: TextStyle(color: AppTheme.textMutedLight),
                border: OutlineInputBorder(),
                filled: true,
                fillColor: AppTheme.backgroundColorDark,
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.warning, foregroundColor: Colors.black),
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              final reason = controller.text.trim();
              Navigator.pop(context);
              
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              final success = await ref.read(driversProvider.notifier).warnDriver(driver.driverId, reason);
              if (success) {
                scaffoldMessenger.showSnackBar(const SnackBar(content: Text('Warning sent to driver successfully.')));
              } else {
                scaffoldMessenger.showSnackBar(const SnackBar(content: Text('Failed to send warning.'), backgroundColor: AppTheme.danger));
              }
            },
            child: const Text('Send Warning'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CommunityCard(
      imageUrl: 'https://images.unsplash.com/photo-1591115765373-520b7a217215?w=200&q=80',
      name: driver.name,
      subtitle: '${driver.vehicleType} • ${driver.phone}',
      avatarBorderColor: _statusColor(driver.status),
      /* trailingAction: PopupMenuButton<String>(
        icon: const Icon(Icons.more_vert, color: AppTheme.textSecondaryLight),
        color: AppTheme.surfaceColorDark,
        onSelected: (value) async {
          if (value == 'warn') {
            _showWarnDialog(context, ref);
          } else if (value == 'suspend') {
            final scaffoldMessenger = ScaffoldMessenger.of(context);
            final success = await ref.read(driversProvider.notifier).updateDriverStatus(driver.driverId, DriverStatus.suspended);
            if (success) {
              scaffoldMessenger.showSnackBar(const SnackBar(content: Text('Driver suspended successfully')));
              ref.invalidate(driverListControllerProvider);
            } else {
              scaffoldMessenger.showSnackBar(const SnackBar(content: Text('Failed to suspend driver'), backgroundColor: AppTheme.danger));
            }
          } else if (value == 'activate') {
            final scaffoldMessenger = ScaffoldMessenger.of(context);
            final success = await ref.read(driversProvider.notifier).updateDriverStatus(driver.driverId, DriverStatus.active);
            if (success) {
              scaffoldMessenger.showSnackBar(const SnackBar(content: Text('Driver activated successfully')));
              ref.invalidate(driverListControllerProvider);
            } else {
               scaffoldMessenger.showSnackBar(const SnackBar(content: Text('Failed to activate driver'), backgroundColor: AppTheme.danger));
            }
          }
        },
        itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
          const PopupMenuItem<String>(
            value: 'warn',
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: AppTheme.warning, size: 20),
                SizedBox(width: 8),
                Text('Warn Driver', style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
          if (driver.status != DriverStatus.suspended)
            const PopupMenuItem<String>(
              value: 'suspend',
              child: Row(
                children: [
                  Icon(Icons.block, color: AppTheme.danger, size: 20),
                  SizedBox(width: 8),
                  Text('Suspend Driver', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
         
          if (driver.status == DriverStatus.suspended)
            const PopupMenuItem<String>(
              value: 'activate',
              child: Row(
                children: [
                  Icon(Icons.check_circle_outline, color: AppTheme.success, size: 20),
                  SizedBox(width: 8),
                  Text('Activate Driver', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
        ],
      ), */
      onChat: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(
              receiverId: driver.driverId,
              receiverName: driver.name,
              receiverImage: driver.photo != null && driver.photo!.isNotEmpty
                  ? driver.photo!
                  : 'https://www.kindpng.com/picc/m/252-2524695_dummy-profile-image-jpg-hd-png-download.png',
            ),
          ),
        );
      },
      onView: () {
        // Show details - could be a modal or navigation
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => _DriverDetailsModal(driver: driver),
        );
      },
      onDelete: () {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppTheme.surfaceColorDark,
            title: const Text('Delete Driver', style: TextStyle(color: Colors.white)),
            content: Text('Are you sure you want to delete ${driver.name}?', style: const TextStyle(color: Colors.white70)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () async {
                  final scaffoldMessenger = ScaffoldMessenger.of(context);
                  Navigator.pop(context);
                  final success = await ref.read(driversProvider.notifier).deleteDriver(driver.driverId);
                  if (success) {
                    scaffoldMessenger.showSnackBar(
                      SnackBar(content: Text('${driver.name} deleted successfully')),
                    );
                  } else {
                    scaffoldMessenger.showSnackBar(
                      const SnackBar(content: Text('Failed to delete driver'), backgroundColor: AppTheme.danger),
                    );
                  }
                },
                child: const Text('Delete', style: TextStyle(color: AppTheme.danger)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DriverDetailsModal extends ConsumerWidget {
  final DriverData driver;
  const _DriverDetailsModal({required this.driver});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: AppTheme.backgroundColorDark,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12, bottom: 20),
            decoration: BoxDecoration(
              color: AppTheme.borderDark,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: NetworkAvatarBox(
                    imageUrl: driver.photo != null && driver.photo!.isNotEmpty
                        ? driver.photo!
                        : 'https://images.unsplash.com/photo-1591115765373-520b7a217215?w=200&q=80',
                    name: driver.name,
                    size: 120,
                    shape: BoxShape.circle,
                    borderColor: AppTheme.primaryColor,
                    borderWidth: 3,
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    driver.name,
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 32),
                
                const Text("BASIC INFORMATION", style: TextStyle(color: AppTheme.warning, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1.5)),
                const SizedBox(height: 16),
                // _buildInfoRow('Driver ID', driver.driverId),
                _buildInfoRow('Phone', driver.phone),
                _buildInfoRow('Email', driver.email),
                _buildInfoRow('Vehicle Type', driver.vehicleType),
                _buildInfoRow('Submitted At', _formatIST(driver.submittedAt)),
                
                const SizedBox(height: 32),
                const Text("VEHICLE DETAILS", style: TextStyle(color: AppTheme.warning, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1.5)),
                const SizedBox(height: 16),
                _buildInfoRow('Model', driver.vehicleModel ?? 'N/A'),
                _buildInfoRow('Number Plate', driver.vehicleNumberPlate ?? 'N/A'),
                _buildInfoRow('Manufacture Year', driver.vehicleYear ?? 'N/A'),
                
                const SizedBox(height: 32),
                const Text("VERIFICATION DOCUMENTS", style: TextStyle(color: AppTheme.warning, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1.5)),
                const SizedBox(height: 16),
                _buildInfoRow('Aadhar Number', driver.aadharCardNumber ?? 'N/A'),
                _buildInfoRow('PAN Number', driver.panCardNumber ?? 'N/A'),
                _buildInfoRow('License Number', driver.licenseNumber ?? 'N/A'),
                
                const SizedBox(height: 24),
                _buildDocumentSection("Aadhar Card", driver.aadharCardPhoto),
                _buildDocumentSection("Driving License", driver.drivingLicensePhoto),
                _buildDocumentSection("PAN Card", driver.panCardPhoto),
                _buildDocumentSection("PAN Card (High-res)", driver.panCardImage),
                _buildDocumentSection("RC Book", driver.rcBook),
                _buildDocumentSection("Insurance", driver.insurance),
                _buildDocumentSection("Signature", driver.signatureUrl),
                
                const SizedBox(height: 48),
                Row(
                  children: [
                    if (driver.status != 'suspended')
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showSuspendDialog(context, ref),
                          icon: const Icon(Icons.block, color: AppTheme.danger),
                          label: const Text('Suspend', style: TextStyle(color: AppTheme.danger)),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: const BorderSide(color: AppTheme.danger),
                          ),
                        ),
                      ),
                    if (driver.status != 'suspended' && driver.status != 'active' && driver.status != 'approved')
                      const SizedBox(width: 16),
                    if (driver.status != 'active' && driver.status != 'approved')
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final success = await ref.read(driversProvider.notifier).updateDriverStatus(driver.driverId, DriverStatus.active);
                            if (success) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Driver approved successfully', style: TextStyle(color: Colors.white)), backgroundColor: AppTheme.success));
                                Navigator.pop(context);
                              }
                              ref.invalidate(driverListControllerProvider);
                            } else {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to approve driver'), backgroundColor: AppTheme.danger));
                              }
                            }
                          },
                          icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                          label: const Text('Approve', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.success,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSuspendDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceColorDark,
        title: Text('Suspend ${driver.name}', style: const TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Enter reason for suspension:', style: TextStyle(color: AppTheme.textSecondaryLight)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'e.g. Fraudulent activity...',
                hintStyle: TextStyle(color: AppTheme.textMutedLight),
                border: OutlineInputBorder(),
                filled: true,
                fillColor: AppTheme.backgroundColorDark,
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger, foregroundColor: Colors.white),
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              final reason = controller.text.trim();
              Navigator.pop(ctx);
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(context);
              
              final success = await ref.read(driversProvider.notifier).updateDriverStatus(driver.driverId, DriverStatus.suspended, reason);
              if (success) {
                scaffoldMessenger.showSnackBar(const SnackBar(content: Text('Driver suspended successfully')));
                navigator.pop(); // close the bottom sheet
                ref.invalidate(driverListControllerProvider);
              } else {
                scaffoldMessenger.showSnackBar(const SnackBar(content: Text('Failed to suspend driver'), backgroundColor: AppTheme.danger));
              }
            },
            child: const Text('Suspend'),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentSection(String label, String? url) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(label, style: const TextStyle(color: AppTheme.textSecondaryLight, fontSize: 14, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          height: 200,
          decoration: BoxDecoration(
            color: AppTheme.surfaceColorDark,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderDark),
          ),
          child: url != null && url.isNotEmpty
              ? NetworkAvatarBox(
                  imageUrl: url,
                  name: label,
                  size: 200,
                  shape: BoxShape.rectangle,
                  fallback: const Center(child: Icon(Icons.broken_image, color: AppTheme.textMutedLight)),
                )
              : const Center(child: Text("Not Uploaded", style: TextStyle(color: AppTheme.textMutedLight))),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textMutedLight, fontSize: 14)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
  String _formatIST(String dateStr) {
    if (dateStr.isEmpty) return 'N/A';
    try {
      DateTime utcDate = DateTime.parse(dateStr).toUtc();
      DateTime istDate = utcDate.add(const Duration(hours: 5, minutes: 30));
      return DateFormat('dd MMM yyyy, hh:mm a').format(istDate);
    } catch (e) {
      return dateStr;
    }
  }
}