import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/admin_dashboard_controller.dart';
import '../controllers/live_analytics_controller.dart';
import '../../../../shared/widgets/summary_tile.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(adminDashboardControllerProvider);
    final liveAsync = ref.watch(liveAnalyticsControllerProvider);

    final size = MediaQuery.of(context).size;
    final width = size.width;

    final bool isMobile = width < 600;
    final bool isTablet = width >= 600 && width < 1024;
    final bool isDesktop = width >= 1024;

    final double horizontalPadding = isMobile ? 12 : 24;

    int summaryGridCount() {
      if (width > 1600) return 6;
      if (width > 1300) return 4;
      if (width > 900) return 3;
      if (width > 600) return 2;
      return 1;
    }

    int moduleGridCount() {
      if (width > 1400) return 3;
      if (width > 700) return 2;
      return 1;
    }

    double summaryAspectRatio() {
      if (isMobile) return 2.0;
      if (isTablet) return 1.8;
      return 1.5;
    }

    double moduleAspectRatio() {
      if (isMobile) return 1.6;
      if (isTablet) return 1.6;
      if (isDesktop) {
        return 2;
      }
      return 1.8;
    }

    final bookingLifecycle = [
      _LifecycleChip(
        label: 'Pending',
        count: liveAsync.when(
          data: (data) => data.requestsInQueue.toString(),
          loading: () => '...',
          error: (_, __) => '0',
        ),
        color: const Color(0xFFF59E0B),
      ),
      _LifecycleChip(
        label: 'Active Rides',
        count: liveAsync.when(
          data: (data) => data.activeRides.toString(),
          loading: () => '...',
          error: (_, __) => '0',
        ),
        color: const Color(0xFF2563EB),
      ),
      const _LifecycleChip(
        label: 'In Transit',
        count: '122',
        color: Color(0xFF0EA5E9),
      ),
      const _LifecycleChip(
        label: 'Completed',
        count: '980',
        color: Color(0xFF16A34A),
      ),
      const _LifecycleChip(
        label: 'Cancelled',
        count: '39',
        color: Color(0xFFEF4444),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// HEADER
              Text(
                'Transglobe Admin Command Center',
                style: TextStyle(
                  fontSize: isMobile ? 22 : 30,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF1E293B),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Live overview of booking, logistics, pricing, payouts and security modules.',
                style: TextStyle(
                  fontSize: isMobile ? 12 : 14,
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 24),

              /// SUMMARY GRID
              dashboardAsync.when(
                data: (stats) {
                  return GridView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: summaryGridCount(),
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: summaryAspectRatio(),
                    ),
                    children: [
                      SummaryTile(
                        icon: Icons.people_alt_outlined,
                        label: 'Total Users',
                        value: stats.totalUsers.toString(),
                        backgroundColor: const Color(0xFF2563EB),
                      ),
                      SummaryTile(
                        icon: Icons.local_shipping_outlined,
                        label: 'Active Drivers',
                        value: stats.activeDrivers.toString(),
                        backgroundColor: const Color(0xFF0EA5E9),
                      ),
                      SummaryTile(
                        icon: Icons.bookmark_add_outlined,
                        label: 'Today Bookings',
                        value: stats.todayBookings.toString(),
                        backgroundColor: const Color(0xFF7C3AED),
                      ),
                      SummaryTile(
                        icon: Icons.account_balance_wallet_outlined,
                        label: 'Today Revenue',
                        value: '₹${stats.todayRevenue.toStringAsFixed(0)}',
                        backgroundColor: const Color(0xFF16A34A),
                      ),
                      SummaryTile(
                        icon: Icons.how_to_reg_outlined,
                        label: 'Pending Approvals',
                        value: stats.pendingDriverApprovals.toString(),
                        backgroundColor: const Color(0xFFF59E0B),
                      ),
                      SummaryTile(
                        icon: Icons.directions_car_filled_outlined,
                        label: 'Active Rides',
                        value: stats.activeRides.toString(),
                        backgroundColor: const Color(0xFFDC2626),
                      ),
                    ],
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, _) => Center(child: Text('Error: $err')),
              ),

              const SizedBox(height: 24),

              /// BOOKING LIFECYCLE
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isMobile ? 14 : 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Booking Lifecycle',
                      style: TextStyle(
                        fontSize: isMobile ? 15 : 18,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: bookingLifecycle,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              /// MODULE STATUS
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: moduleGridCount(),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: moduleAspectRatio(),
                ),
                children: const [
                  _ModuleStatusCard(
                    title: 'Auth and Security',
                    status: 'In Progress',
                    highlights: [
                      'OTP login enabled for all apps',
                      'RBAC mapped for admin, supervisor, driver and user',
                      'JWT + session timeout hardening pending',
                    ],
                  ),
                  _ModuleStatusCard(
                    title: 'Booking and Pricing Engine',
                    status: 'Core Ready',
                    highlights: [
                      'Instant + Scheduled + Logistics flows',
                      'Lifecycle states synced across modules',
                      'Dynamic pricing and cancellation controls active',
                    ],
                  ),
                  _ModuleStatusCard(
                    title: 'Payments and Compliance',
                    status: 'Needs QA',
                    highlights: [
                      'UPI/Card wallet experience connected',
                      'Invoice/refund pipeline available',
                      'GST/legal document checks remaining',
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 24),

              const _ActionPanel(),

              SizedBox(height: isMobile ? 20 : 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _LifecycleChip extends StatelessWidget {
  final String label;
  final String count;
  final Color color;

  const _LifecycleChip({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 10 : 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              '$label: $count',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isMobile ? 12 : 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModuleStatusCard extends StatelessWidget {
  final String title;
  final String status;
  final List<String> highlights;

  const _ModuleStatusCard({
    required this.title,
    required this.status,
    required this.highlights,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Container(
      padding: EdgeInsets.all(isMobile ? 10 : 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              SizedBox(
                width: 180,
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: isMobile ? 13 : 16,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                    color: Color(0xFF3730A3),
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...highlights.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.check_circle_outline,
                      size: 12,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(
                        fontSize: isMobile ? 10 : 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF475569),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionPanel extends StatelessWidget {
  const _ActionPanel();

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Today Focus (Admin)',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: isMobile ? 15 : 17,
            ),
          ),
          const SizedBox(height: 14),
          _focusItem(
            '1) Verify supervisor roadmap for high-value logistics orders.',
          ),
          _focusItem('2) Review pending driver KYC and settlement exceptions.'),
          _focusItem(
            '3) Validate surge pricing + coupon impact before peak hours.',
          ),
        ],
      ),
    );
  }

  Widget _focusItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFCBD5E1),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
