import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/stats_card.dart';
import '../../../shared/widgets/responsive_layout.dart';
import '../../../providers/supervisor_data_provider.dart';
import '../../../providers/navigation_provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final data = Provider.of<SupervisorDataProvider>(context, listen: false);
      data.fetchQueue();
      data.fetchActiveShipments();
      data.fetchAvailableDrivers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = Provider.of<SupervisorDataProvider>(context);

    return RefreshIndicator(
      onRefresh: () async => _refreshData(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatsGrid(context, data),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: _buildTripAnalytics(data)),
                if (ResponsiveLayout.isWeb(context)) const SizedBox(width: 24),
                if (ResponsiveLayout.isWeb(context)) Expanded(child: _buildDriverStatus(data)),
              ],
            ),
            if (!ResponsiveLayout.isWeb(context)) const SizedBox(height: 24),
            if (!ResponsiveLayout.isWeb(context)) _buildDriverStatus(data),
            const SizedBox(height: 24),
            _buildRecentShipments(data),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, SupervisorDataProvider data) {
    int crossAxisCount = ResponsiveLayout.isWeb(context) ? 4 : (ResponsiveLayout.isTablet(context) ? 2 : 1);
    
    final stats = [
      {
        'title': 'Total Bookings', 
        'value': (data.queue.length + data.activeShipments.length).toString(), 
        'icon': LucideIcons.package, 
        'color': AppTheme.electricBlue, 
        'trend': '+${data.queue.length} New'
      },
      {
        'title': 'Active Trips', 
        'value': data.activeShipments.length.toString(), 
        'icon': LucideIcons.truck, 
        'color': AppTheme.accentOrange, 
        'trend': 'Live'
      },
      {
        'title': 'Online Drivers', 
        'value': data.availableDrivers.length.toString(), 
        'icon': LucideIcons.users, 
        'color': AppTheme.successGreen, 
        'trend': 'Ready'
      },
      {
        'title': 'Total Revenue', 
        'value': '₹${_calculateTotalRevenue(data.activeShipments)}', 
        'icon': LucideIcons.indianRupee, 
        'color': AppTheme.primaryBlue, 
        'trend': 'Current'
      },
    ];

    return AlignedGridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      itemCount: 4,
      itemBuilder: (context, index) {
        return StatsCard(
          title: stats[index]['title'] as String,
          value: stats[index]['value'] as String,
          icon: stats[index]['icon'] as IconData,
          color: stats[index]['color'] as Color,
          trend: stats[index]['trend'] as String,
        );
      },
    );
  }

  String _calculateTotalRevenue(List shipments) {
    double total = 0;
    for (var ship in shipments) {
      total += double.tryParse(ship['totalPrice']?.toString() ?? '0') ?? 0;
    }
    if (total >= 1000) return '${(total / 1000).toStringAsFixed(1)}K';
    return total.toStringAsFixed(0);
  }

  Widget _buildTripAnalytics(SupervisorDataProvider data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Trip Analytics (Weekly)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
            const SizedBox(height: 24),
            SizedBox(
              height: 300,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: _getAnalyticsSpots(data),
                      isCurved: true,
                      color: AppTheme.electricBlue,
                      barWidth: 4,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppTheme.electricBlue.withOpacity(0.1),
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

  List<FlSpot> _getAnalyticsSpots(SupervisorDataProvider data) {
    // Basic dynamic spots based on current active count for visualization
    double count = data.activeShipments.length.toDouble();
    return [
      FlSpot(0, count * 0.5),
      FlSpot(2, count * 0.8),
      FlSpot(4, count * 0.6),
      FlSpot(6, count * 1.2),
      FlSpot(8, count * 0.9),
      FlSpot(10, count),
    ];
  }

  Widget _buildDriverStatus(SupervisorDataProvider data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Driver Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
            const SizedBox(height: 24),
            _buildStatusItem('Available', data.availableDrivers.length.toString(), AppTheme.successGreen),
            _buildStatusItem('On Duty', data.activeShipments.length.toString(), AppTheme.accentOrange),
            _buildStatusItem('Offline', '12', AppTheme.errorRed),
            _buildStatusItem('Resting', '5', AppTheme.slateGray),
          ],
        ),
      ),
    );
  }

  static Widget _buildStatusItem(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 12),
              Text(label, style: const TextStyle(color: AppTheme.slateGray)),
            ],
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
        ],
      ),
    );
  }

  Widget _buildRecentShipments(SupervisorDataProvider data) {
    final list = data.activeShipments.take(5).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Recent Shipments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
                TextButton(
                  onPressed: () {
                    Provider.of<NavigationProvider>(context, listen: false).setIndex(1);
                  }, 
                  child: const Text('View All')
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (data.isLoading) const Center(child: CircularProgressIndicator())
            else if (list.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Center(child: Text('No active shipments found', style: TextStyle(color: AppTheme.slateGray))))
            else ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: list.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final ship = list[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(backgroundColor: AppTheme.bgLow, child: Icon(LucideIcons.package, color: AppTheme.electricBlue, size: 20)),
                  title: Text(ship['userName'] ?? 'Customer', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('ID: ${ship['_id'].toString().substring(0,8).toUpperCase()}'),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: AppTheme.successGreen.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                    child: Text(ship['status'].toString().replaceAll('_', ' ').toUpperCase(), style: const TextStyle(color: AppTheme.successGreen, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
