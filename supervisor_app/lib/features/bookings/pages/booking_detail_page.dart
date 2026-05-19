import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/supervisor_data_provider.dart';
import '../../../shared/widgets/responsive_layout.dart';

class BookingDetailPage extends StatefulWidget {
  final Map<String, dynamic> booking;
  const BookingDetailPage({super.key, required this.booking});

  @override
  State<BookingDetailPage> createState() => _BookingDetailPageState();
}

class _BookingDetailPageState extends State<BookingDetailPage> {
  late String _selectedMode;
  int _helperCount = 0;
  List<Map<String, dynamic>> _segments = [];
  
  final _basePriceController = TextEditingController();
  final _helperPriceController = TextEditingController();
  final _tollController = TextEditingController();
  final _nightController = TextEditingController();
  final _handlingController = TextEditingController();
  final _discountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedMode = widget.booking['vehicleType'] ?? 'Truck';
    _helperCount = widget.booking['helpers'] ?? 0;
    
    // Pricing Initial values
    _basePriceController.text = (widget.booking['basePrice'] ?? 0).toString();
    _helperPriceController.text = (widget.booking['helperCost'] ?? 0).toString();
    _tollController.text = (widget.booking['tollCharges'] ?? 0).toString();
    _nightController.text = (widget.booking['nightCharges'] ?? 0).toString();
    _handlingController.text = (widget.booking['handlingCharges'] ?? 0).toString();
    _discountController.text = (widget.booking['discount'] ?? 0).toString();

    // Mock segments if any (or from booking data)
    if (widget.booking['roadmap'] != null && widget.booking['roadmap']['segments'] != null) {
        _segments = List<Map<String, dynamic>>.from(widget.booking['roadmap']['segments']);
    }
  }

  double get _totalPrice {
    double base = double.tryParse(_basePriceController.text) ?? 0;
    double helper = double.tryParse(_helperPriceController.text) ?? 0;
    double toll = double.tryParse(_tollController.text) ?? 0;
    double night = double.tryParse(_nightController.text) ?? 0;
    double handling = double.tryParse(_handlingController.text) ?? 0;
    double discount = double.tryParse(_discountController.text) ?? 0;
    
    double segmentTotal = 0;
    for(var s in _segments) {
      segmentTotal += double.tryParse(s['price']?.toString() ?? '0') ?? 0;
    }

    return base + helper + toll + night + handling + segmentTotal - discount;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(LucideIcons.arrowLeft), onPressed: () => Navigator.pop(context)),
        title: Text('Manage: ${widget.booking['userName'] ?? 'Customer'}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        actions: [
          TextButton.icon(
            onPressed: () => _handleApprove(),
            icon: const Icon(LucideIcons.checkCircle, size: 18, color: AppTheme.successGreen),
            label: const Text('APPROVE', style: TextStyle(color: AppTheme.successGreen, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(ResponsiveLayout.isMobile(context) ? 12 : 24),
        child: Column(
          children: [
            _buildOverviewCard(),
            const SizedBox(height: 24),
            _buildGoodsEditCard(),
            const SizedBox(height: 24),
            _buildRoadmapCard(),
            const SizedBox(height: 24),
            _buildPricingCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(LucideIcons.info, size: 20, color: AppTheme.electricBlue),
                SizedBox(width: 12),
                Text('Booking Overview', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 20),
            _buildDetailRow('Booking ID:', widget.booking['_id'].toString().substring(0, 8).toUpperCase()),
            _buildDetailRow('Customer:', '${widget.booking['userName'] ?? 'N/A'} • ${widget.booking['userPhone'] ?? ''}'),
            _buildDetailRow('Pickup:', widget.booking['pickup']['address']),
            _buildDetailRow('Drop:', widget.booking['dropoff']['address']),
            _buildDetailRow('Mode:', widget.booking['vehicleType'] ?? 'N/A'),
            _buildDetailRow('Total Price:', '₹${widget.booking['totalPrice'] ?? 0}'),
            _buildDetailRow('Status:', (widget.booking['status'] ?? 'N/A').toString().toUpperCase()),
            _buildDetailRow('Items:', '${(widget.booking['items'] as List?)?.length ?? 0} item(s)'),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(color: AppTheme.slateGray, fontSize: 13))),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13))),
        ],
      ),
    );
  }

  Widget _buildGoodsEditCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(LucideIcons.package, size: 20, color: AppTheme.electricBlue),
                SizedBox(width: 12),
                Text('Edit Goods Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              value: _selectedMode,
              decoration: const InputDecoration(labelText: 'Transport Mode', prefixIcon: Icon(LucideIcons.truck, size: 20)),
              items: ['Truck', 'Mini Truck', 'Pickup', 'Train', 'Bike'].map((String mode) {
                return DropdownMenuItem(value: mode, child: Text(mode));
              }).toList(),
              onChanged: (val) => setState(() => _selectedMode = val!),
            ),
            const SizedBox(height: 24),
            const Text('Number of Helpers', style: TextStyle(color: AppTheme.slateGray, fontSize: 13)),
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton(icon: const Icon(LucideIcons.minusCircle), onPressed: () => setState(() => _helperCount = _helperCount > 0 ? _helperCount - 1 : 0)),
                Text('$_helperCount', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(LucideIcons.plusCircle, color: AppTheme.electricBlue), onPressed: () => setState(() => _helperCount++)),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _handleSaveGoods(), 
              child: const Text('Save Goods Details')
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoadmapCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(LucideIcons.router, size: 20, color: AppTheme.electricBlue),
                    SizedBox(width: 12),
                    Text('Roadmap Builder', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                TextButton.icon(
                  onPressed: () => _addSegment(), 
                  icon: const Icon(LucideIcons.plus, size: 16), 
                  label: const Text('Add Segment')
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_segments.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text('No segments defined. Add segments to create a multi-stop journey.', style: TextStyle(color: AppTheme.slateGray, fontSize: 13)),
                ),
              )
            else
              ..._segments.asMap().entries.map((entry) => _buildSegmentForm(entry.key, entry.value)).toList(),
            
            if (_segments.isNotEmpty) ...[
               const SizedBox(height: 24),
               ElevatedButton(
                 onPressed: () => _handleSaveRoadmap(),
                 style: ElevatedButton.styleFrom(
                   backgroundColor: const Color(0xFF8B5CF6), // Purple from screenshot
                   minimumSize: const Size.fromHeight(50),
                 ),
                 child: const Row(
                   mainAxisAlignment: MainAxisAlignment.center,
                   children: [
                     Icon(LucideIcons.save, size: 18),
                     SizedBox(width: 8),
                     Text('Save Roadmap'),
                   ],
                 ),
               ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentForm(int index, Map<String, dynamic> segment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: AppTheme.electricBlue.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                child: Text('Segment ${String.fromCharCode(65 + index)} → ${String.fromCharCode(66 + index)}', style: const TextStyle(color: AppTheme.electricBlue, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              Row(
                children: [
                  IconButton(icon: const Icon(LucideIcons.userPlus, size: 16, color: AppTheme.electricBlue), onPressed: () {}),
                  IconButton(icon: const Icon(LucideIcons.trash2, size: 16, color: Colors.red), onPressed: () => setState(() => _segments.removeAt(index))),
                ],
              )
            ],
          ),
          const SizedBox(height: 12),
          _buildSegmentField('From Location (A)', (val) => segment['from'] = val, initial: segment['from']),
          const SizedBox(height: 12),
          _buildSegmentField('To Location (B)', (val) => segment['to'] = val, initial: segment['to']),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: segment['mode'] ?? 'Road',
            decoration: const InputDecoration(labelText: 'Mode', contentPadding: EdgeInsets.symmetric(horizontal: 12)),
            items: ['Road', 'Rail', 'Air'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
            onChanged: (val) => setState(() => segment['mode'] = val),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildSegmentField('Est. Date', (val) => segment['date'] = val, initial: segment['date'])),
              const SizedBox(width: 12),
              Expanded(child: _buildSegmentField('Est. Time', (val) => segment['time'] = val, initial: segment['time'])),
            ],
          ),
          const SizedBox(height: 12),
          _buildSegmentField('Segment Price (₹)', (val) {
             segment['price'] = val;
             setState(() {});
          }, initial: segment['price'].toString()),
        ],
      ),
    );
  }

  Widget _buildSegmentField(String label, Function(String) onChanged, {String? initial}) {
    return TextFormField(
      initialValue: initial,
      decoration: InputDecoration(
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      onChanged: onChanged,
    );
  }

  Widget _buildPricingCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(LucideIcons.indianRupee, size: 20, color: AppTheme.electricBlue),
                SizedBox(width: 12),
                Text('Pricing Override', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 24),
            _buildPriceField(_basePriceController, 'Vehicle/Transport Price', LucideIcons.truck),
            _buildPriceField(_helperPriceController, 'Helper Cost', LucideIcons.user),
            _buildPriceField(_tollController, 'Toll Charges', LucideIcons.circle),
            _buildPriceField(_nightController, 'Night Charges', LucideIcons.moon),
            _buildPriceField(_handlingController, 'Handling Charges', LucideIcons.wrench),
            _buildPriceField(_discountController, 'Discount', LucideIcons.tag),
            const Divider(height: 48),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.slateGray)),
                Text('₹$_totalPrice', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
              ],
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => _handlePricingUpdate(),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successGreen),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.check, size: 18),
                  SizedBox(width: 8),
                  Text('Apply Pricing'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceField(TextEditingController controller, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  void _addSegment() {
    setState(() {
      _segments.add({
        'from': '',
        'to': '',
        'mode': 'Road',
        'date': '2026-04-15',
        'time': '10:00',
        'price': '0',
      });
    });
  }

  void _handleSaveGoods() async {
    final data = Provider.of<SupervisorDataProvider>(context, listen: false);
    final success = await data.updateBooking(widget.booking['_id'], {
      'vehicleType': _selectedMode,
      'helpers': _helperCount,
    });
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Goods details saved!')));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to save goods details')));
    }
  }

  void _handleSaveRoadmap() async {
    final data = Provider.of<SupervisorDataProvider>(context, listen: false);
    final success = await data.updateBooking(widget.booking['_id'], {
      'roadmap': {'segments': _segments},
    });
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Roadmap saved successfully!')));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to save roadmap')));
    }
  }

  void _handlePricingUpdate() async {
    final data = Provider.of<SupervisorDataProvider>(context, listen: false);
    final success = await data.updateBooking(widget.booking['_id'], {
      'basePrice': double.tryParse(_basePriceController.text) ?? 0,
      'helperCost': double.tryParse(_helperPriceController.text) ?? 0,
      'tollCharges': double.tryParse(_tollController.text) ?? 0,
      'nightCharges': double.tryParse(_nightController.text) ?? 0,
      'handlingCharges': double.tryParse(_handlingController.text) ?? 0,
      'discount': double.tryParse(_discountController.text) ?? 0,
      'totalPrice': _totalPrice,
    });
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pricing updated successfully')));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to update pricing')));
    }
  }

  void _handleApprove() async {
    final data = Provider.of<SupervisorDataProvider>(context, listen: false);
final success = await data.claimBooking(widget.booking['_id']);    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking Approved and Processed!')));
        Navigator.pop(context);
      }
    }
  }
}
