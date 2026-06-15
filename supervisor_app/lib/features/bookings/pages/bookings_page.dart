import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/supervisor_data_provider.dart';
import '../../../shared/widgets/responsive_layout.dart';
import 'booking_detail_page.dart';

class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedCategory = 'All'; // 'All', 'Cabs', 'Bus', 'Truck'

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchData();
  }

  void _fetchData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final data = Provider.of<SupervisorDataProvider>(context, listen: false);
      data.fetchQueue();
      data.fetchActiveShipments();
    });
  }

  List<dynamic> _filterBookings(List<dynamic> list) {
    if (_selectedCategory == 'All') return list;
    return list.where((b) {
      final cat = (b['bookingCategory'] ?? b['type'] ?? '').toString().toLowerCase();
      if (_selectedCategory == 'Cabs') return cat == 'cab' || cat == 'ride';
      if (_selectedCategory == 'Bus') return cat == 'shuttle';
      if (_selectedCategory == 'Truck') return cat == 'logistics';
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.white,
          child: Column(
            children: [
              TabBar(
                controller: _tabController,
                labelColor: AppTheme.electricBlue,
                unselectedLabelColor: AppTheme.slateGray,
                indicatorColor: AppTheme.electricBlue,
                tabs: const [
                  Tab(text: 'Pending Queue'),
                  Tab(text: 'Active Shipments'),
                ],
              ),
              _buildCategoryFilters(),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildQueueList(),
              _buildActiveList(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryFilters() {
    final categories = ['All', 'Cabs', 'Bus', 'Truck'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: categories.map((cat) {
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(cat),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedCategory = cat;
                  });
                }
              },
              selectedColor: AppTheme.electricBlue.withOpacity(0.15),
              checkmarkColor: AppTheme.electricBlue,
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.electricBlue : AppTheme.slateGray,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildQueueList() {
    final data = Provider.of<SupervisorDataProvider>(context);
    final rawQueue = data.queue;
    final queue = _filterBookings(rawQueue);

    if (data.isLoading) return const Center(child: CircularProgressIndicator());
    if (queue.isEmpty) return _buildEmptyState('No pending bookings in queue');

    return ListView.builder(
      padding: EdgeInsets.all(ResponsiveLayout.isMobile(context) ? 16 : 24),
      itemCount: queue.length,
      itemBuilder: (context, index) {
        final booking = queue[index];
        return _buildBookingCard(booking, isQueue: true);
      },
    );
  }

  Widget _buildActiveList() {
    final data = Provider.of<SupervisorDataProvider>(context);
    final rawShipments = data.activeShipments;
    final shipments = _filterBookings(rawShipments);

    if (data.isLoading) return const Center(child: CircularProgressIndicator());
    if (shipments.isEmpty) return _buildEmptyState('No active shipments currently');

    return ListView.builder(
      padding: EdgeInsets.all(ResponsiveLayout.isMobile(context) ? 16 : 24),
      itemCount: shipments.length,
      itemBuilder: (context, index) {
        final ship = shipments[index];
        return _buildBookingCard(ship, isQueue: false);
      },
    );
  }

  Widget _buildBookingCard(dynamic booking, {required bool isQueue}) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => BookingDetailPage(booking: booking)),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppTheme.bgLow, borderRadius: BorderRadius.circular(12)),
                    child: Icon(isQueue ? LucideIcons.package : LucideIcons.truck, color: AppTheme.electricBlue),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(booking['userName'] ?? 'UNKNOWN CUSTOMER', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('BOOKING #${booking['_id'].toString().substring(0, 8).toUpperCase()} • ${booking['vehicleType'] ?? 'N/A'}', style: const TextStyle(color: AppTheme.slateGray, fontSize: 12)),
                      ],
                    ),
                  ),
                  if (isQueue)
                    ElevatedButton(
                      onPressed: () => _claimBooking(booking['_id']),
                      style: ElevatedButton.styleFrom(minimumSize: const Size(100, 40), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                      child: const Text('CLAIM', style: TextStyle(fontSize: 12)),
                    )
                  else
                    const Icon(LucideIcons.chevronRight, color: AppTheme.slateGray),
                ],
              ),
              const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Divider()),
              _buildRouteInfo(booking['pickup']['address'], booking['dropoff']['address']),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRouteInfo(String from, String to) {
    return Row(
      children: [
        Column(
          children: [
            const Icon(LucideIcons.circle, size: 8, color: AppTheme.electricBlue),
            Container(width: 2, height: 20, color: AppTheme.bgLow),
            const Icon(LucideIcons.mapPin, size: 12, color: AppTheme.accentOrange),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(from, style: const TextStyle(fontSize: 13, color: AppTheme.primaryBlue), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 12),
              Text(to, style: const TextStyle(fontSize: 13, color: AppTheme.primaryBlue), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.inbox, size: 48, color: AppTheme.slateGray.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(message, style: const TextStyle(color: AppTheme.slateGray)),
        ],
      ),
    );
  }

  void _claimBooking(String id) async {
    final data = Provider.of<SupervisorDataProvider>(context, listen: false);
    final success = await data.claimBooking(id);
    if (success) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking claimed successfully')));
      _fetchData();
    }
  }
}
