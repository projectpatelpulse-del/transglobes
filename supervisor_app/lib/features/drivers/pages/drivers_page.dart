import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/supervisor_data_provider.dart';

class DriversPage extends StatefulWidget {
  const DriversPage({super.key});

  @override
  State<DriversPage> createState() => _DriversPageState();
}

class _DriversPageState extends State<DriversPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SupervisorDataProvider>(context, listen: false).fetchAvailableDrivers();
    });
  }

  void _showDriverDetails(BuildContext context, Map<String, dynamic> driver) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width: 500,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: AppTheme.bgLow,
                        child: const Icon(LucideIcons.user, color: AppTheme.primaryBlue, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(driver['name'] ?? 'Unknown Driver', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: (driver['isOnline'] == true) ? AppTheme.successGreen.withOpacity(0.1) : AppTheme.slateGray.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              (driver['isOnline'] == true) ? 'ONLINE' : 'OFFLINE',
                              style: TextStyle(
                                color: (driver['isOnline'] == true) ? AppTheme.successGreen : AppTheme.slateGray,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x, color: AppTheme.slateGray),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              _buildSectionTitle('Personal Information'),
              _buildDetailRow('Email', driver['email'] ?? 'N/A'),
              _buildDetailRow('Phone', driver['mobileNumber'] ?? driver['phone'] ?? 'N/A'),
              _buildDetailRow('Status', (driver['status'] ?? 'N/A').toString().toUpperCase()),
              const SizedBox(height: 16),
              _buildSectionTitle('Vehicle Information'),
              _buildDetailRow('Model', driver['vehicleModel'] ?? 'N/A'),
              _buildDetailRow('Plate Number', driver['vehicleNumberPlate'] ?? 'N/A'),
              _buildDetailRow('Year', driver['vehicleYear'] ?? 'N/A'),
              const SizedBox(height: 16),
              _buildSectionTitle('Documents & Verification'),
              _buildDetailRow('Aadhar Number', driver['aadharCardNumber'] ?? 'N/A', verified: driver['aadharVerified']),
              _buildDetailRow('DL Number', driver['drivingLicenseNumber'] ?? 'N/A', verified: driver['drivingLicenseVerified']),
              _buildDetailRow('PAN Number', driver['panCardNumber'] ?? 'N/A', verified: driver['panVerified']),
              const SizedBox(height: 16),
              _buildSectionTitle('Account'),
              _buildDetailRow('Wallet Balance', '₹${driver['walletBalance'] ?? 0}'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.electricBlue),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool? verified}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.slateGray, fontSize: 14)),
          Row(
            children: [
              Text(value, style: const TextStyle(color: AppTheme.primaryBlue, fontSize: 14, fontWeight: FontWeight.w500)),
              if (verified != null) ...[
                const SizedBox(width: 4),
                Icon(
                  verified ? LucideIcons.checkCircle : LucideIcons.xCircle,
                  color: verified ? AppTheme.successGreen : AppTheme.errorRed,
                  size: 16,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = Provider.of<SupervisorDataProvider>(context);
    final drivers = data.availableDrivers;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Available Drivers (${drivers.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(LucideIcons.filter, size: 16),
                label: const Text('Filter'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: drivers.length,
              itemBuilder: (context, index) {
                final driver = drivers[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.bgLow,
                      child: const Icon(LucideIcons.user, color: AppTheme.primaryBlue),
                    ),
                    title: Text(driver['name'] ?? 'Unknown Driver', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(driver['mobileNumber'] ?? driver['phone'] ?? 'No Phone'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: (driver['isOnline'] == true) ? AppTheme.successGreen.withOpacity(0.1) : AppTheme.slateGray.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            (driver['isOnline'] == true) ? 'ONLINE' : 'OFFLINE',
                            style: TextStyle(
                              color: (driver['isOnline'] == true) ? AppTheme.successGreen : AppTheme.slateGray,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(LucideIcons.chevronRight, color: AppTheme.slateGray, size: 20),
                      ],
                    ),
                    onTap: () => _showDriverDetails(context, driver),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
