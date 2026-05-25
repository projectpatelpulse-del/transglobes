// import 'package:flutter/material.dart';
// import 'package:lucide_icons/lucide_icons.dart';
// import 'package:provider/provider.dart';
// import 'dart:math';
// import 'package:dio/dio.dart';
// import '../../../core/theme/app_theme.dart';
// import '../../../providers/supervisor_data_provider.dart';
// import '../../../shared/widgets/responsive_layout.dart';
// import '../../../core/network/api_config.dart';

// class BookingDetailPage extends StatefulWidget {
//   final Map<String, dynamic> booking;
//   const BookingDetailPage({super.key, required this.booking});

//   @override
//   State<BookingDetailPage> createState() => _BookingDetailPageState();
// }

// class _BookingDetailPageState extends State<BookingDetailPage> {
//   late String _selectedMode;
//   int _helperCount = 0;
//   List<Map<String, dynamic>> _segments = [];
//   final List<String> _modes = ['Truck', 'Mini Truck', 'Pickup', 'Train', 'Bike'];
  
//   final _basePriceController = TextEditingController();
//   final _helperPriceController = TextEditingController();
//   final _tollController = TextEditingController();
//   final _nightController = TextEditingController();
//   final _handlingController = TextEditingController();
//   final _discountController = TextEditingController();



//   double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
//     var p = 0.017453292519943295;
//     var c = cos;
//     var a = 0.5 - c((lat2 - lat1) * p)/2 + 
//           c(lat1 * p) * c(lat2 * p) * 
//           (1 - c((lon2 - lon1) * p))/2;
//     return 12742 * asin(sqrt(a)); // 2 * R; R = 6371 km
//   }

//   Future<void> _geocodeSegmentPoint(int index, bool isFrom) async {
//     final segment = _segments[index];
//     final address = isFrom 
//         ? (segment['fromCtrl'] as TextEditingController).text 
//         : (segment['toCtrl'] as TextEditingController).text;

//     if (address.trim().isEmpty) return;

//     try {
//       final dio = Dio();
//       const apiKey = 'AIzaSyCbVH78oWzBH1IpoiKsKoP80A14jXt8CBc';
//       double? lat;
//       double? lng;

//       // 1. Try Autocomplete API to find place predictions (same as user_app)
//       try {
//         final autocompleteRes = await dio.get(
//           '${ApiConfig.baseUrl}/maps/autocomplete',
//           queryParameters: {
//             'input': address,
//             'key': apiKey,
//             'components': 'country:in',
//           },
//         );

//         if (autocompleteRes.data != null && autocompleteRes.data['predictions'] != null) {
//           final predictions = autocompleteRes.data['predictions'] as List;
//           if (predictions.isNotEmpty) {
//             final placeId = predictions.first['place_id'] as String?;
//             if (placeId != null) {
//               // 2. Fetch place details to retrieve geometry coordinates
//               final detailsRes = await dio.get(
//                 '${ApiConfig.baseUrl}/maps/details',
//                 queryParameters: {
//                   'place_id': placeId,
//                   'key': apiKey,
//                   'fields': 'geometry',
//                 },
//               );

//               if (detailsRes.data != null && detailsRes.data['result'] != null) {
//                 final loc = detailsRes.data['result']['geometry']?['location'];
//                 if (loc != null) {
//                   lat = (loc['lat'] as num).toDouble();
//                   lng = (loc['lng'] as num).toDouble();
//                 }
//               }
//             }
//           }
//         }
//       } catch (e) {
//         debugPrint("Autocomplete/Details failed, falling back to Geocode: $e");
//       }

//       // 3. Fallback to Geocode API if Autocomplete/Details didn't resolve coordinates
//       if (lat == null || lng == null) {
//         final geocodeRes = await dio.get(
//           '${ApiConfig.baseUrl}/maps/geocode',
//           queryParameters: {
//             'address': address,
//             'key': apiKey,
//           },
//         );

//         final hasStatusOk = geocodeRes.data['status'] == 'OK';
//         final hasSuccess = geocodeRes.data['success'] == true;

//         if (hasStatusOk || hasSuccess) {
//           final loc = geocodeRes.data['results']?[0]?['geometry']?['location'];
//           if (loc != null) {
//             lat = (loc['lat'] as num).toDouble();
//             lng = (loc['lng'] as num).toDouble();
//           }
//         } else {
//           throw Exception(geocodeRes.data['error_message'] ?? geocodeRes.data['message'] ?? "Geocode failed");
//         }
//       }

//       if (lat != null && lng != null) {
//         setState(() {
//           if (isFrom) {
//             segment['fromLat'] = lat;
//             segment['fromLng'] = lng;
//           } else {
//             segment['toLat'] = lat;
//             segment['toLng'] = lng;
//           }
//         });

//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Resolved: ${isFrom ? "From" : "To"} location coordinates found.'),
//             backgroundColor: Colors.green,
//           ),
//         );

//         _updateSegmentRouteAndDistance(index);
//         setState(() {});
//       } else {
//         throw Exception("Could not resolve address coordinates.");
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Failed to resolve address: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   Future<void> _updateSegmentRouteAndDistance(int index) async {
//     if (index >= _segments.length) return;
//     final segment = _segments[index];
//     final fromLat = segment['fromLat'] as double? ?? 0.0;
//     final fromLng = segment['fromLng'] as double? ?? 0.0;
//     final toLat = segment['toLat'] as double? ?? 0.0;
//     final toLng = segment['toLng'] as double? ?? 0.0;

//     if (fromLat == 0.0 || fromLng == 0.0 || toLat == 0.0 || toLng == 0.0) return;

//     final mode = segment['mode'] as String? ?? 'Road';

//     if (mode == 'Road') {
//       try {
//         final dio = Dio();
//         final response = await dio.get(
//           'https://router.project-osrm.org/route/v1/driving/$fromLng,$fromLat;$toLng,$toLat?overview=full&geometries=geojson',
//         );

//         if (response.statusCode == 200) {
//           final data = response.data;
//           final route = data['routes']?[0];
//           if (route != null) {
//             final distance = (route['distance'] as num).toDouble() / 1000.0;

//             setState(() {
//               segment['distanceKm'] = distance;
//               final suggestedPrice = (distance * 40).round();
//               segment['price'] = suggestedPrice.toString();
//             });
//             return;
//           }
//         }
//       } catch (e) {
//         print('OSRM route lookup failed, using straight-line fallback: $e');
//       }
//     }

//     final distance = _calculateDistance(fromLat, fromLng, toLat, toLng);
//     setState(() {
//       segment['distanceKm'] = distance;
//       final rate = (mode == 'Air' || mode == 'Flight') ? 120 : (mode == 'Rail' || mode == 'Train') ? 50 : 40;
//       final suggestedPrice = (distance * rate).round();
//       segment['price'] = suggestedPrice.toString();
//     });
//   }



//   @override
//   void initState() {
//     super.initState();
//     final dbMode = widget.booking['vehicleType'] ?? 'Truck';
//     final capitalized = dbMode.isNotEmpty 
//         ? dbMode[0].toUpperCase() + dbMode.substring(1).toLowerCase() 
//         : 'Truck';

//     if (!_modes.any((m) => m.toLowerCase() == dbMode.toLowerCase())) {
//       _modes.add(capitalized);
//     }

//     _selectedMode = _modes.firstWhere((m) => m.toLowerCase() == dbMode.toLowerCase(), orElse: () => capitalized);
//     _helperCount = widget.booking['helpers'] ?? 0;
    
//     // Pricing Initial values
//     _basePriceController.text = (widget.booking['basePrice'] ?? 0).toString();
//     _helperPriceController.text = (widget.booking['helperCost'] ?? 0).toString();
//     _tollController.text = (widget.booking['tollCharges'] ?? 0).toString();
//     _nightController.text = (widget.booking['nightCharges'] ?? 0).toString();
//     _handlingController.text = (widget.booking['handlingCharges'] ?? 0).toString();
//     _discountController.text = (widget.booking['discount'] ?? 0).toString();

//     // Mock segments if any (or from booking data)
//     if (widget.booking['roadmap'] != null && widget.booking['roadmap']['segments'] != null) {
//         final rawSegs = List<Map<String, dynamic>>.from(widget.booking['roadmap']['segments']);
//         for (var rs in rawSegs) {
//           final fromAddr = rs['start']?['address'] ?? rs['from'] ?? '';
//           final toAddr = rs['end']?['address'] ?? rs['to'] ?? '';
//           final fromLat = (rs['start']?['lat'] as num?)?.toDouble() ?? (rs['fromLat'] as num?)?.toDouble() ?? 0.0;
//           final fromLng = (rs['start']?['lng'] as num?)?.toDouble() ?? (rs['fromLng'] as num?)?.toDouble() ?? 0.0;
//           final toLat = (rs['end']?['lat'] as num?)?.toDouble() ?? (rs['toLat'] as num?)?.toDouble() ?? 0.0;
//           final toLng = (rs['end']?['lng'] as num?)?.toDouble() ?? (rs['toLng'] as num?)?.toDouble() ?? 0.0;

//           _segments.add({
//             'fromCtrl': TextEditingController(text: fromAddr),
//             'toCtrl': TextEditingController(text: toAddr),
//             'mode': rs['mode'] ?? 'Road',
//             'date': rs['date'] ?? rs['estimatedDate'] ?? '',
//             'time': rs['time'] ?? rs['estimatedTime'] ?? '',
//             'price': (rs['price'] ?? 0).toString(),
//             'fromLat': fromLat,
//             'fromLng': fromLng,
//             'toLat': toLat,
//             'toLng': toLng,
//             'distanceKm': (rs['distanceKm'] as num?)?.toDouble() ?? 0.0,
//           });
//         }
//     }

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       for (int i = 0; i < _segments.length; i++) {
//         _updateSegmentRouteAndDistance(i);
//       }
//     });
//   }

//   double get _totalPrice {
//     double base = double.tryParse(_basePriceController.text) ?? 0;
//     double helper = double.tryParse(_helperPriceController.text) ?? 0;
//     double toll = double.tryParse(_tollController.text) ?? 0;
//     double night = double.tryParse(_nightController.text) ?? 0;
//     double handling = double.tryParse(_handlingController.text) ?? 0;
//     double discount = double.tryParse(_discountController.text) ?? 0;
    
//     double segmentTotal = 0;
//     for(var s in _segments) {
//       segmentTotal += double.tryParse(s['price']?.toString() ?? '0') ?? 0;
//     }

//     return base + helper + toll + night + handling + segmentTotal - discount;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(icon: const Icon(LucideIcons.arrowLeft), onPressed: () => Navigator.pop(context)),
//         title: Text('Manage: ${widget.booking['userName'] ?? 'Customer'}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//         actions: [
//           TextButton.icon(
//             onPressed: () => _handleApprove(),
//             icon: const Icon(LucideIcons.checkCircle, size: 18, color: AppTheme.successGreen),
//             label: const Text('APPROVE', style: TextStyle(color: AppTheme.successGreen, fontWeight: FontWeight.bold)),
//           ),
//           const SizedBox(width: 8),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(ResponsiveLayout.isMobile(context) ? 12 : 24),
//         child: Column(
//           children: [
//             _buildOverviewCard(),
//             const SizedBox(height: 24),
//             _buildGoodsEditCard(),
//             const SizedBox(height: 24),
//             _buildRoadmapCard(),
//             const SizedBox(height: 24),
//             _buildPricingCard(),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildOverviewCard() {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Row(
//               children: [
//                 Icon(LucideIcons.info, size: 20, color: AppTheme.electricBlue),
//                 SizedBox(width: 12),
//                 Text('Booking Overview', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//               ],
//             ),
//             const SizedBox(height: 20),
//             _buildDetailRow('Booking ID:', widget.booking['_id'].toString().substring(0, 8).toUpperCase()),
//             _buildDetailRow('Customer:', '${widget.booking['userName'] ?? 'N/A'} • ${widget.booking['userPhone'] ?? ''}'),
//             _buildDetailRow('Pickup:', widget.booking['pickup']['address']),
//             _buildDetailRow('Drop:', widget.booking['dropoff']['address']),
//             _buildDetailRow('Mode:', widget.booking['vehicleType'] ?? 'N/A'),
//             _buildDetailRow('Total Price:', '₹${widget.booking['totalPrice'] ?? 0}'),
//             _buildDetailRow('Status:', (widget.booking['status'] ?? 'N/A').toString().toUpperCase()),
//             _buildDetailRow('Items:', '${(widget.booking['items'] as List?)?.length ?? 0} item(s)'),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildDetailRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(width: 100, child: Text(label, style: const TextStyle(color: AppTheme.slateGray, fontSize: 13))),
//           Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13))),
//         ],
//       ),
//     );
//   }

//   Widget _buildGoodsEditCard() {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Row(
//               children: [
//                 Icon(LucideIcons.package, size: 20, color: AppTheme.electricBlue),
//                 SizedBox(width: 12),
//                 Text('Edit Goods Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//               ],
//             ),
//             const SizedBox(height: 24),
//             DropdownButtonFormField<String>(
//               value: _selectedMode,
//               decoration: const InputDecoration(labelText: 'Transport Mode', prefixIcon: Icon(LucideIcons.truck, size: 20)),
//               items: _modes.map((String mode) {
//                 return DropdownMenuItem(value: mode, child: Text(mode));
//               }).toList(),
//               onChanged: (val) => setState(() => _selectedMode = val!),
//             ),
//             const SizedBox(height: 24),
//             const Text('Number of Helpers', style: TextStyle(color: AppTheme.slateGray, fontSize: 13)),
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 IconButton(icon: const Icon(LucideIcons.minusCircle), onPressed: () => setState(() => _helperCount = _helperCount > 0 ? _helperCount - 1 : 0)),
//                 Text('$_helperCount', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//                 IconButton(icon: const Icon(LucideIcons.plusCircle, color: AppTheme.electricBlue), onPressed: () => setState(() => _helperCount++)),
//               ],
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton(
//               onPressed: () => _handleSaveGoods(), 
//               child: const Text('Save Goods Details')
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildRoadmapCard() {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Row(
//                   children: [
//                     Icon(LucideIcons.router, size: 20, color: AppTheme.electricBlue),
//                     SizedBox(width: 12),
//                     Text('Roadmap Builder', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                   ],
//                 ),
//                 TextButton.icon(
//                   onPressed: () => _addSegment(), 
//                   icon: const Icon(LucideIcons.plus, size: 16), 
//                   label: const Text('Add Segment')
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             if (_segments.isEmpty)
//               const Center(
//                 child: Padding(
//                   padding: EdgeInsets.symmetric(vertical: 24),
//                   child: Text('No segments defined. Add segments to create a multi-stop journey.', style: TextStyle(color: AppTheme.slateGray, fontSize: 13)),
//                 ),
//               )
//             else
//               ..._segments.asMap().entries.map((entry) => _buildSegmentForm(entry.key, entry.value)).toList(),
            
//             if (_segments.isNotEmpty) ...[
//                const SizedBox(height: 24),
//                ElevatedButton(
//                  onPressed: () => _handleSaveRoadmap(),
//                  style: ElevatedButton.styleFrom(
//                    backgroundColor: const Color(0xFF8B5CF6), // Purple from screenshot
//                    minimumSize: const Size.fromHeight(50),
//                  ),
//                  child: const Row(
//                    mainAxisAlignment: MainAxisAlignment.center,
//                    children: [
//                      Icon(LucideIcons.save, size: 18),
//                      SizedBox(width: 8),
//                      Text('Save Roadmap'),
//                    ],
//                  ),
//                ),
//             ]
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSegmentForm(int index, Map<String, dynamic> segment) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppTheme.bgLow,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFFE2E8F0)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Row(
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                     decoration: BoxDecoration(color: AppTheme.electricBlue.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
//                     child: Text('Segment ${String.fromCharCode(65 + index)} → ${String.fromCharCode(66 + index)}', style: const TextStyle(color: AppTheme.electricBlue, fontSize: 10, fontWeight: FontWeight.bold)),
//                   ),
//                   if (segment['distanceKm'] != null && (segment['distanceKm'] as double) > 0.0) ...[
//                     const SizedBox(width: 8),
//                     Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                       decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
//                       child: Text('${(segment['distanceKm'] as double).toStringAsFixed(1)} km', style: const TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
//                     ),
//                   ],
//                 ],
//               ),
//               Row(
//                 children: [
//                   IconButton(icon: const Icon(LucideIcons.userPlus, size: 16, color: AppTheme.electricBlue), onPressed: () {}),
//                   IconButton(icon: const Icon(LucideIcons.trash2, size: 16, color: Colors.red), onPressed: () => setState(() => _segments.removeAt(index))),
//                 ],
//               )
//             ],
//           ),
//           const SizedBox(height: 12),
//           TextFormField(
//             controller: segment['fromCtrl'] as TextEditingController,
//             decoration: InputDecoration(
//               labelText: 'From Location (${String.fromCharCode(65 + index)})',
//               contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//               suffixIcon: IconButton(
//                 icon: const Icon(LucideIcons.search, size: 18, color: AppTheme.electricBlue),
//                 onPressed: () => _geocodeSegmentPoint(index, true),
//               ),
//             ),
//           ),
//           const SizedBox(height: 12),
//           TextFormField(
//             controller: segment['toCtrl'] as TextEditingController,
//             decoration: InputDecoration(
//               labelText: 'To Location (${String.fromCharCode(66 + index)})',
//               contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//               suffixIcon: IconButton(
//                 icon: const Icon(LucideIcons.search, size: 18, color: AppTheme.electricBlue),
//                 onPressed: () => _geocodeSegmentPoint(index, false),
//               ),
//             ),
//           ),
//           const SizedBox(height: 12),
//           DropdownButtonFormField<String>(
//             value: segment['mode'] ?? 'Road',
//             decoration: const InputDecoration(labelText: 'Mode', contentPadding: EdgeInsets.symmetric(horizontal: 12)),
//             items: ['Road', 'Rail', 'Air'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
//             onChanged: (val) {
//               setState(() => segment['mode'] = val);
//               _updateSegmentRouteAndDistance(index);
//             },
//           ),
//           const SizedBox(height: 12),
//           Row(
//             children: [
//               Expanded(child: _buildSegmentField('Est. Date', (val) => segment['date'] = val, initial: segment['date'])),
//               const SizedBox(width: 12),
//               Expanded(child: _buildSegmentField('Est. Time', (val) => segment['time'] = val, initial: segment['time'])),
//             ],
//           ),
//           const SizedBox(height: 12),
//           _buildSegmentField('Segment Price (₹)', (val) {
//              segment['price'] = val;
//              setState(() {});
//           }, initial: segment['price'].toString()),
//         ],
//       ),
//     );
//   }

//   Widget _buildSegmentField(String label, Function(String) onChanged, {String? initial}) {
//     return TextFormField(
//       initialValue: initial,
//       decoration: InputDecoration(
//         labelText: label,
//         contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       ),
//       onChanged: onChanged,
//     );
//   }

//   Widget _buildPricingCard() {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(24),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Row(
//               children: [
//                 Icon(LucideIcons.indianRupee, size: 20, color: AppTheme.electricBlue),
//                 SizedBox(width: 12),
//                 Text('Pricing Override', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//               ],
//             ),
//             const SizedBox(height: 24),
//             _buildPriceField(_basePriceController, 'Vehicle/Transport Price', LucideIcons.truck),
//             _buildPriceField(_helperPriceController, 'Helper Cost', LucideIcons.user),
//             _buildPriceField(_tollController, 'Toll Charges', LucideIcons.circle),
//             _buildPriceField(_nightController, 'Night Charges', LucideIcons.moon),
//             _buildPriceField(_handlingController, 'Handling Charges', LucideIcons.wrench),
//             _buildPriceField(_discountController, 'Discount', LucideIcons.tag),
//             const Divider(height: 48),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text('Total:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.slateGray)),
//                 Text('₹$_totalPrice', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
//               ],
//             ),
//             const SizedBox(height: 32),
//             ElevatedButton(
//               onPressed: () => _handlePricingUpdate(),
//               style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successGreen),
//               child: const Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(LucideIcons.check, size: 18),
//                   SizedBox(width: 8),
//                   Text('Apply Pricing'),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildPriceField(TextEditingController controller, String label, IconData icon) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 16),
//       child: TextField(
//         controller: controller,
//         keyboardType: TextInputType.number,
//         decoration: InputDecoration(
//           labelText: label,
//           prefixIcon: Icon(icon, size: 20),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         ),
//         onChanged: (_) => setState(() {}),
//       ),
//     );
//   }

//   void _addSegment() {
//     setState(() {
//       _segments.add({
//         'fromCtrl': TextEditingController(),
//         'toCtrl': TextEditingController(),
//         'mode': 'Road',
//         'date': '2026-05-20',
//         'time': '12:00',
//         'price': '0',
//         'fromLat': 0.0,
//         'fromLng': 0.0,
//         'toLat': 0.0,
//         'toLng': 0.0,
//         'distanceKm': 0.0,
//       });
//     });
//   }

//   void _handleSaveGoods() async {
//     final data = Provider.of<SupervisorDataProvider>(context, listen: false);
//     final success = await data.updateBooking(widget.booking['_id'], {
//       'vehicleType': _selectedMode,
//       'helpers': _helperCount,
//     });
//     if (success && mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Goods details saved!')));
//     } else if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to save goods details')));
//     }
//   }

//   void _handleSaveRoadmap() async {
//     final data = Provider.of<SupervisorDataProvider>(context, listen: false);
//     final segmentsData = _segments.map((s) => {
//       'start': {
//         'address': (s['fromCtrl'] as TextEditingController).text,
//         'lat': s['fromLat'] ?? 0.0,
//         'lng': s['fromLng'] ?? 0.0,
//       },
//       'end': {
//         'address': (s['toCtrl'] as TextEditingController).text,
//         'lat': s['toLat'] ?? 0.0,
//         'lng': s['toLng'] ?? 0.0,
//       },
//       'from': (s['fromCtrl'] as TextEditingController).text,
//       'to': (s['toCtrl'] as TextEditingController).text,
//       'mode': s['mode'],
//       'distanceKm': s['distanceKm'] ?? 0.0,
//       'date': s['date'],
//       'time': s['time'],
//       'price': double.tryParse(s['price']?.toString() ?? '0') ?? 0,
//     }).toList();

//     final success = await data.updateBooking(widget.booking['_id'], {
//       'roadmap': {'segments': segmentsData},
//     });
//     if (success && mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Roadmap saved successfully!')));
//     } else if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to save roadmap')));
//     }
//   }

//   void _handlePricingUpdate() async {
//     final data = Provider.of<SupervisorDataProvider>(context, listen: false);
//     final success = await data.updateBooking(widget.booking['_id'], {
//       'basePrice': double.tryParse(_basePriceController.text) ?? 0,
//       'helperCost': double.tryParse(_helperPriceController.text) ?? 0,
//       'tollCharges': double.tryParse(_tollController.text) ?? 0,
//       'nightCharges': double.tryParse(_nightController.text) ?? 0,
//       'handlingCharges': double.tryParse(_handlingController.text) ?? 0,
//       'discount': double.tryParse(_discountController.text) ?? 0,
//       'totalPrice': _totalPrice,
//     });
//     if (success && mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pricing updated successfully')));
//     } else if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to update pricing')));
//     }
//   }

//   void _handleApprove() async {
//     final data = Provider.of<SupervisorDataProvider>(context, listen: false);
// final success = await data.claimBooking(widget.booking['_id']);    if (success) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking Approved and Processed!')));
//         Navigator.pop(context);
//       }
//     }
//   }
// }
