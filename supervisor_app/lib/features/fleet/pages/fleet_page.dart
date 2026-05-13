import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';

class FleetPage extends StatelessWidget {
  const FleetPage({super.key});

  @override
  Widget build(BuildContext context) {
    final fleet = [
      {'id': 'VH-9284', 'model': 'Tata Ultra', 'type': 'Truck', 'status': 'In Transit', 'location': 'Mumbai'},
      {'id': 'VH-9285', 'model': 'Eicher Pro', 'type': 'Truck', 'status': 'Idle', 'location': 'Delhi Yard'},
      {'id': 'VH-9286', 'model': 'Mahindra Bolero', 'type': 'Pickup', 'status': 'On Duty', 'location': 'Pune'},
      {'id': 'VH-9287', 'model': 'Tata Ace', 'type': 'Mini Truck', 'status': 'Maintenance', 'location': 'Workshop'},
      {'id': 'VH-9288', 'model': 'Ashok Leyland', 'type': 'Container', 'status': 'Idle', 'location': 'Bangalore'},
    ];

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Fleet Overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(LucideIcons.plus, size: 16),
                label: const Text('Add Vehicle'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(150, 45)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: fleet.length,
              itemBuilder: (context, index) {
                final vehicle = fleet[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: AppTheme.bgLow, borderRadius: BorderRadius.circular(12)),
                          child: const Icon(LucideIcons.truck, color: AppTheme.primaryBlue),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(vehicle['id']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text('${vehicle['model']} • ${vehicle['type']}', style: const TextStyle(color: AppTheme.slateGray, fontSize: 12)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusColor(vehicle['status']!).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                vehicle['status']!.toUpperCase(),
                                style: TextStyle(color: _getStatusColor(vehicle['status']!), fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(vehicle['location']!, style: const TextStyle(color: AppTheme.slateGray, fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'In Transit': return AppTheme.successGreen;
      case 'On Duty': return AppTheme.electricBlue;
      case 'Idle': return AppTheme.slateGray;
      case 'Maintenance': return AppTheme.accentOrange;
      default: return AppTheme.slateGray;
    }
  }
}
