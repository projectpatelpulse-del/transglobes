import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../shared/widgets/main_shell.dart';
import '../features/dashboard/pages/dashboard_page.dart';
import '../features/bookings/pages/bookings_page.dart';
import '../features/drivers/pages/drivers_page.dart';
import '../features/fleet/pages/fleet_page.dart';
import '../features/tracking/pages/tracking_page.dart';
import '../features/reports/pages/reports_page.dart';
import '../providers/navigation_provider.dart';
import 'package:lucide_icons/lucide_icons.dart';

class HomeContainer extends StatelessWidget {
  const HomeContainer({super.key});

  final List<String> _titles = const [
    'Operations Dashboard',
    'Booking Management',
    'Driver Directory',
    'Fleet Overview',
    'Live Fleet Tracking',
    'Operational Reports',
    'Notifications',
    'Account Settings',
  ];

  Widget _getSelectedPage(int index) {
    switch (index) {
      case 0:
        return const DashboardPage();
      case 1:
        return const BookingsPage();
      case 2:
        return const DriversPage();
      case 3:
        return const FleetPage();
      case 4:
        return const TrackingPage();
      case 5:
        return const ReportsPage();
      case 6:
        return const _PlaceholderPage(title: 'Notifications');
      case 7:
        return const _PlaceholderPage(title: 'Account Settings');
      default:
        return const DashboardPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final nav = Provider.of<NavigationProvider>(context);
    
    return MainShell(
      title: _titles[nav.selectedIndex],
      selectedIndex: nav.selectedIndex,
      onIndexChanged: (index) => nav.setIndex(index),
      child: _getSelectedPage(nav.selectedIndex),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  final String title;
  const _PlaceholderPage({required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.construction, size: 64, color: Colors.grey.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(
            '$title module is under development',
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Using static data for demonstration',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
