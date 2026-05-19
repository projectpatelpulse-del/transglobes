// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:lucide_icons/lucide_icons.dart';
// import '../../../core/theme/app_theme.dart';
// import '../../../providers/supervisor_data_provider.dart';
// import '../../../shared/widgets/responsive_layout.dart';

// class FleetPage extends StatefulWidget {
//   const FleetPage({super.key});

//   @override
//   State<FleetPage> createState() => _FleetPageState();
// }

// class _FleetPageState extends State<FleetPage> {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       Provider.of<SupervisorDataProvider>(context, listen: false).fetchFleet();
//     });
//   }

//   void _showDriverDetails(BuildContext context, Map<String, dynamic> driver) {
//     showDialog(
//       context: context,
//       builder: (context) => Dialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         child: Container(
//           width: ResponsiveLayout.isMobile(context) ? MediaQuery.of(context).size.width * 0.9 : 500,
//           padding: EdgeInsets.all(ResponsiveLayout.isMobile(context) ? 16 : 24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Row(
//                     children: [
//                       CircleAvatar(
//                         radius: 24,
//                         backgroundColor: AppTheme.bgLow,
//                         child: const Icon(LucideIcons.user, color: AppTheme.primaryBlue, size: 28),
//                       ),
//                       const SizedBox(width: 16),
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(driver['name'] ?? 'Unknown Driver', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
//                           const SizedBox(height: 4),
//                           Text(driver['email'] ?? 'N/A', style: const TextStyle(color: AppTheme.slateGray, fontSize: 12)),
//                         ],
//                       ),
//                     ],
//                   ),
//                   IconButton(
//                     icon: const Icon(LucideIcons.x, color: AppTheme.slateGray),
//                     onPressed: () => Navigator.pop(context),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 24),
//               const Divider(),
//               const SizedBox(height: 16),
//               _buildDetailRow('Phone', driver['mobileNumber'] ?? 'N/A'),
//               const SizedBox(height: 16),
//               const Text('Driver details are limited in this view. Go to Drivers tab for full profile.', style: TextStyle(color: AppTheme.slateGray, fontSize: 12, fontStyle: FontStyle.italic)),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   void _showVehicleDetails(BuildContext context, Map<String, dynamic> vehicle) {
//     final categoryName = vehicle['categoryId'] != null ? vehicle['categoryId']['name'] : 'N/A';
    
//     showDialog(
//       context: context,
//       builder: (context) => Dialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         child: Container(
//           width: ResponsiveLayout.isMobile(context) ? MediaQuery.of(context).size.width * 0.9 : 500,
//           padding: EdgeInsets.all(ResponsiveLayout.isMobile(context) ? 16 : 24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Row(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(color: AppTheme.bgLow, borderRadius: BorderRadius.circular(12)),
//                         child: const Icon(LucideIcons.truck, color: AppTheme.primaryBlue, size: 28),
//                       ),
//                       const SizedBox(width: 16),
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(vehicle['numberPlate'] ?? 'Unknown Plate', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
//                           const SizedBox(height: 4),
//                           Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//                             decoration: BoxDecoration(
//                               color: _getStatusColor(vehicle['status'] ?? 'idle').withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: Text(
//                               (vehicle['status'] ?? 'idle').toUpperCase(),
//                               style: TextStyle(
//                                 color: _getStatusColor(vehicle['status'] ?? 'idle'),
//                                 fontSize: 10,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                   IconButton(
//                     icon: const Icon(LucideIcons.x, color: AppTheme.slateGray),
//                     onPressed: () => Navigator.pop(context),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 24),
//               const Divider(),
//               const SizedBox(height: 16),
//               _buildSectionTitle('Vehicle Information'),
//               _buildDetailRow('Make', vehicle['make'] ?? 'N/A'),
//               _buildDetailRow('Model', vehicle['model'] ?? 'N/A'),
//               _buildDetailRow('Year', vehicle['year']?.toString() ?? 'N/A'),
//               _buildDetailRow('VIN', vehicle['vin'] ?? 'N/A'),
//               _buildDetailRow('Category', categoryName),
//               const SizedBox(height: 16),
//               _buildSectionTitle('Location'),
//               _buildDetailRow('Current Location', _formatLocation(vehicle['currentLocation'])),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSectionTitle(String title) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: Text(
//         title,
//         style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.electricBlue),
//       ),
//     );
//   }

//   void _showAddVehicleDialog(BuildContext parentContext) {
//     final formKey = GlobalKey<FormState>();
//     final nameController = TextEditingController();
//     final plateController = TextEditingController();
//     final makeController = TextEditingController();
//     final modelController = TextEditingController();
//     final vinController = TextEditingController();
//     String selectedCategory = 'cab';
//     String selectedStatus = 'active';

//     showDialog(
//       context: parentContext,
//       builder: (dialogContext) => StatefulBuilder(
//         builder: (context, setState) {
//           return Dialog(
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//             child: Container(
//               width: ResponsiveLayout.isMobile(context) ? MediaQuery.of(context).size.width * 0.9 : 500,
//               padding: EdgeInsets.all(ResponsiveLayout.isMobile(context) ? 16 : 24),
//               child: SingleChildScrollView(
//                 child: Form(
//                   key: formKey,
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           const Text('Add New Vehicle', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
//                           IconButton(
//                             icon: const Icon(LucideIcons.x, color: AppTheme.slateGray),
//                             onPressed: () => Navigator.pop(context),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 24),
//                       TextFormField(
//                         controller: nameController,
//                         decoration: const InputDecoration(labelText: 'Vehicle Name (e.g. Toyota Camry)'),
//                         validator: (v) => v!.isEmpty ? 'Required' : null,
//                       ),
//                       const SizedBox(height: 16),
//                       TextFormField(
//                         controller: plateController,
//                         decoration: const InputDecoration(labelText: 'Plate Number'),
//                         validator: (v) => v!.isEmpty ? 'Required' : null,
//                       ),
//                       const SizedBox(height: 16),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: TextFormField(
//                               controller: makeController,
//                               decoration: const InputDecoration(labelText: 'Make'),
//                             ),
//                           ),
//                           const SizedBox(width: 16),
//                           Expanded(
//                             child: TextFormField(
//                               controller: modelController,
//                               decoration: const InputDecoration(labelText: 'Model'),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 16),
//                       TextFormField(
//                         controller: vinController,
//                         decoration: const InputDecoration(labelText: 'VIN Number'),
//                       ),
//                       const SizedBox(height: 16),
//                       DropdownButtonFormField<String>(
//                         value: selectedCategory,
//                         decoration: const InputDecoration(labelText: 'Category'),
//                         items: ['cab', 'truck', 'bus'].map((c) => DropdownMenuItem(value: c, child: Text(c.toUpperCase()))).toList(),
//                         onChanged: (v) => setState(() => selectedCategory = v!),
//                       ),
//                       const SizedBox(height: 16),
//                       DropdownButtonFormField<String>(
//                         value: selectedStatus,
//                         decoration: const InputDecoration(labelText: 'Initial Status'),
//                         items: ['active', 'inactive', 'maintenance'].map((s) => DropdownMenuItem(value: s, child: Text(s.toUpperCase()))).toList(),
//                         onChanged: (v) => setState(() => selectedStatus = v!),
//                       ),
//                       const SizedBox(height: 32),
//                       ElevatedButton(
//                         onPressed: () async {
//                           if (formKey.currentState!.validate()) {
//                             final success = await Provider.of<SupervisorDataProvider>(parentContext, listen: false).addVehicle({
//                               'name': nameController.text,
//                               'numberPlate': plateController.text,
//                               'make': makeController.text,
//                               'model': modelController.text,
//                               'vin': vinController.text,
//                               'type': selectedCategory,
//                               'status': selectedStatus,
//                             });
//                             if (success && context.mounted) {
//                               Navigator.pop(context);
//                               ScaffoldMessenger.of(parentContext).showSnackBar(const SnackBar(content: Text('Vehicle added successfully')));
//                             } else if (context.mounted) {
//                               ScaffoldMessenger.of(parentContext).showSnackBar(const SnackBar(content: Text('Failed to add vehicle. Plate number might already exist.')));
//                             }
//                           }
//                         },
//                         child: const Text('Add Vehicle'),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           );
//         }
//       ),
//     );
//   }

//   Widget _buildDetailRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: const TextStyle(color: AppTheme.slateGray, fontSize: 14)),
//           Text(value, style: const TextStyle(color: AppTheme.primaryBlue, fontSize: 14, fontWeight: FontWeight.w500)),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final data = Provider.of<SupervisorDataProvider>(context);
//     final fleet = data.fleet;
//     final isMobile = ResponsiveLayout.isMobile(context);

//     return Padding(
//       padding: EdgeInsets.all(isMobile ? 12 : 24),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text('Fleet Overview (${fleet.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
//               ElevatedButton.icon(
//                 onPressed: () => _showAddVehicleDialog(context),
//                 icon: const Icon(LucideIcons.plus, size: 16),
//                 label: const Text('Add Vehicle'),
//                 style: ElevatedButton.styleFrom(minimumSize: const Size(150, 45)),
//               ),
//             ],
//           ),
//           const SizedBox(height: 24),
//           data.isLoading
//               ? const Expanded(child: Center(child: CircularProgressIndicator()))
//               : Expanded(
//   child: ListView.builder(
//     itemCount: fleet.length,
//     itemBuilder: (context, index) {
//       final vehicle = fleet[index];
//       final driver = vehicle['driverId'];

//       return Card(
//         margin: const EdgeInsets.only(bottom: 12),
//         child: InkWell(
//           onTap: () => _showVehicleDetails(context, vehicle),
//           borderRadius: BorderRadius.circular(12),
//           child: Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: AppTheme.bgLow,
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: const Icon(
//                         LucideIcons.truck,
//                         color: AppTheme.primaryBlue,
//                       ),
//                     ),

//                     const SizedBox(width: 16),

//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             vehicle['numberPlate'] ?? 'No Plate',
//                             style: const TextStyle(
//                               fontWeight: FontWeight.bold,
//                               fontSize: 16,
//                             ),
//                           ),

//                           Text(
//                             '${vehicle['make'] ?? ''} ${vehicle['model'] ?? ''}',
//                             style: const TextStyle(
//                               color: AppTheme.slateGray,
//                               fontSize: 12,
//                             ),
//                           ),

//                           if (driver != null) ...[
//                             const SizedBox(height: 8),

//                             GestureDetector(
//                               onTap: () =>
//                                   _showDriverDetails(context, driver),
//                               child: Row(
//                                 children: [
//                                   const Icon(
//                                     LucideIcons.user,
//                                     size: 12,
//                                     color: AppTheme.electricBlue,
//                                   ),

//                                   const SizedBox(width: 4),

//                                   Text(
//                                     driver['name'] ??
//                                         'Assigned Driver',
//                                     style: const TextStyle(
//                                       color: AppTheme.electricBlue,
//                                       fontSize: 12,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ],
//                       ),
//                     ),

//                     if (!isMobile)
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.end,
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 10,
//                               vertical: 4,
//                             ),
//                             decoration: BoxDecoration(
//                               color: _getStatusColor(
//                                 vehicle['status'] ?? 'idle',
//                               ).withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: Text(
//                               (vehicle['status'] ?? 'idle')
//                                   .toUpperCase(),
//                               style: TextStyle(
//                                 color: _getStatusColor(
//                                   vehicle['status'] ?? 'idle',
//                                 ),
//                                 fontSize: 10,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),

//                           const SizedBox(height: 4),

//                           Text(
//                             _formatLocation(
//                               vehicle['currentLocation'],
//                             ),
//                             style: const TextStyle(
//                               color: AppTheme.slateGray,
//                               fontSize: 11,
//                             ),
//                           ),
//                         ],
//                       ),
//                   ],
//                 ),

//                 if (isMobile) ...[
//                   const Divider(height: 24),

//                   Row(
//                     mainAxisAlignment:
//                         MainAxisAlignment.spaceBetween,
//                     children: [
//                       Expanded(
//                         child: Text(
//                           _formatLocation(
//                             vehicle['currentLocation'],
//                           ),
//                           style: const TextStyle(
//                             color: AppTheme.slateGray,
//                             fontSize: 11,
//                           ),
//                         ),
//                       ),

//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 10,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: _getStatusColor(
//                             vehicle['status'] ?? 'idle',
//                           ).withOpacity(0.1),
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Text(
//                           (vehicle['status'] ?? 'idle')
//                               .toUpperCase(),
//                           style: TextStyle(
//                             color: _getStatusColor(
//                               vehicle['status'] ?? 'idle',
//                             ),
//                             fontSize: 10,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ),
//       );
//     },
//   ),
//               );
              
//   //             Expanded(
//   //                 child: ListView.builder(
//   //                   itemCount: fleet.length,
//   //                   itemBuilder: (context, index) {
//   //                     final vehicle = fleet[index];
//   //                     final driver = vehicle['driverId'];
                      
//   //                     return Card(
//   //                       margin: const EdgeInsets.only(bottom: 12),
//   //                       child: InkWell(
//   //                         onTap: () => _showVehicleDetails(context, vehicle),
//   //                         borderRadius: BorderRadius.circular(12),
//   //                         child: Padding(
//   //                           padding: const EdgeInsets.all(16),
//   //                           child: Row(
//   //                             children: [
//   //                             Container(
//   //                               padding: const EdgeInsets.all(12),
//   //                               decoration: BoxDecoration(color: AppTheme.bgLow, borderRadius: BorderRadius.circular(12)),
//   //                               child: const Icon(LucideIcons.truck, color: AppTheme.primaryBlue),
//   //                             ),
//   //                             const SizedBox(width: 16),
//   //                             Expanded(
//   //                               child: Column(
//   //                                 crossAxisAlignment: CrossAxisAlignment.start,
//   //                                 children: [
//   //                                   Text(vehicle['numberPlate'] ?? 'No Plate', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//   //                                   Text('${vehicle['make'] ?? ''} ${vehicle['model'] ?? ''}', style: const TextStyle(color: AppTheme.slateGray, fontSize: 12)),
//   //                                   if (driver != null) ...[
//   //                                     const SizedBox(height: 8),
//   //                                     GestureDetector(
//   //                                       onTap: () => _showDriverDetails(context, driver),
//   //                                       child: Row(
//   //                                         children: [
//   //                                           const Icon(LucideIcons.user, size: 12, color: AppTheme.electricBlue),
//   //                                           const SizedBox(width: 4),
//   //                                           Text(
//   //                                             driver['name'] ?? 'Assigned Driver',
//   //                                             style: const TextStyle(color: AppTheme.electricBlue, fontSize: 12, fontWeight: FontWeight.bold),
//   //                                           ),
//   //                                         ],
//   //                                       ),
//   //                                     ),
//   //                                   ],
//   //                                 ],
//   //                               ),
//   //                             ),
//   //                             if (!isMobile)
//   //                               Column(
//   //                                 crossAxisAlignment: CrossAxisAlignment.end,
//   //                                 children: [
//   //                                 Container(
//   //                                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//   //                                   decoration: BoxDecoration(
//   //                                     color: _getStatusColor(vehicle['status'] ?? 'idle').withOpacity(0.1),
//   //                                     borderRadius: BorderRadius.circular(12),
//   //                                   ),
//   //                                   child: Text(
//   //                                     (vehicle['status'] ?? 'idle').toUpperCase(),
//   //                                     style: TextStyle(color: _getStatusColor(vehicle['status'] ?? 'idle'), fontSize: 10, fontWeight: FontWeight.bold),
//   //                                   ),
//   //                                 ),
//   //                                 const SizedBox(height: 4),
//   //                                 Text(_formatLocation(vehicle['currentLocation']), style: const TextStyle(color: AppTheme.slateGray, fontSize: 11)),
//   //                               ],
//   //                             ),
//   //                           ],
//   //                         ),
//   //                         ),
//   //                   if (isMobile) ...[
//   //                            const Divider(height: 24),
//   //                            Row(
//   //                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
//   //                              children: [
//   //                                 Text(_formatLocation(vehicle['currentLocation']), style: const TextStyle(color: AppTheme.slateGray, fontSize: 11)),
//   //                                 Container(
//   //                                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//   //                                   decoration: BoxDecoration(
//   //                                     color: _getStatusColor(vehicle['status'] ?? 'idle').withOpacity(0.1),
//   //                                     borderRadius: BorderRadius.circular(12),
//   //                                   ),
//   //                                   child: Text(
//   //                                     (vehicle['status'] ?? 'idle').toUpperCase(),
//   //                                     style: TextStyle(color: _getStatusColor(vehicle['status'] ?? 'idle'), fontSize: 10, fontWeight: FontWeight.bold),
//   //                                   ),
//   //                                 ),
//   //                              ]
//   //                            )
//   //                         ]
//   //                       ),
//   //                       ); // Close InkWell
//   // }))]));
                    
//   }

//   String _formatLocation(dynamic location) {
//     if (location == null) return 'Unknown Location';
//     if (location is String) return location;
//     if (location is Map) {
//       final lat = location['lat'];
//       final lng = location['lng'];
//       if (lat != null && lng != null) {
//         return 'Lat: $lat, Lng: $lng';
//       }
//     }
//     return 'Unknown Location';
//   }

//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'in transit':
//       case 'active':
//         return AppTheme.successGreen;
//       case 'on duty':
//         return AppTheme.electricBlue;
//       case 'idle':
//         return AppTheme.slateGray;
//       case 'maintenance':
//         return AppTheme.accentOrange;
//       default:
//         return AppTheme.slateGray;
//     }
//   }
// }