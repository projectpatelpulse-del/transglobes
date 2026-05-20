import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../../../core/theme/app_theme.dart';
import '../../../providers/supervisor_data_provider.dart';
import '../../../shared/widgets/responsive_layout.dart';
import '../../../core/network/api_config.dart';

class TrackingPage extends StatefulWidget {
  const TrackingPage({super.key});

  @override
  State<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends State<TrackingPage> {
  IO.Socket? socket;
  String? selectedBookingId;
  Map<String, dynamic>? liveLocationData;
  GoogleMapController? mapController;
  
  static const LatLng centerDefault = LatLng(28.6139, 77.2090); // Default Delhi

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<SupervisorDataProvider>(context, listen: false);
      provider.fetchLiveFleet();
      provider.fetchActiveShipments();
    });
    
    _initSocket();
  }

  void _initSocket() {
    final String baseApiUrl = ApiConfig.baseUrl;
    String socketUrl = baseApiUrl;
    if (baseApiUrl.contains('/api')) {
      socketUrl = baseApiUrl.split('/api')[0];
    }

    socket = IO.io(socketUrl, IO.OptionBuilder()
      .setTransports(['websocket'])
      .disableAutoConnect()
      .build());

    socket!.connect();

    socket!.onConnect((_) {
      debugPrint('Connected to Socket in TrackingPage');
      if (selectedBookingId != null) {
        socket!.emit('join_tracking', selectedBookingId);
      }
    });

    socket!.on('fleet_location_updated', (data) {
      debugPrint('Live location updated: $data');
      setState(() {
        liveLocationData = data;
      });
      // Update map camera
      if (mapController != null && liveLocationData != null) {
        final lat = liveLocationData!['latitude'] ?? 0.0;
        final lng = liveLocationData!['longitude'] ?? 0.0;
        if (lat != 0.0 && lng != 0.0) {
          mapController!.animateCamera(CameraUpdate.newLatLng(LatLng(lat, lng)));
        }
      }
    });

    socket!.onDisconnect((_) => debugPrint('Disconnected from Socket'));
  }

  void _onShipmentSelected(String bookingId) {
    setState(() {
      selectedBookingId = bookingId;
      liveLocationData = null; // reset until new data comes
    });
    
    if (socket != null && socket!.connected) {
      socket!.emit('join_tracking', bookingId);
    }
    
    // Fetch initial details
    Provider.of<SupervisorDataProvider>(context, listen: false).fetchShipmentTracking(bookingId).then((_) {
      final provider = Provider.of<SupervisorDataProvider>(context, listen: false);
      final trackingInfo = provider.currentShipmentTracking;
      if (trackingInfo != null && liveLocationData == null) {
         final lat = (trackingInfo['latitude'] ?? 0.0).toDouble();
         final lng = (trackingInfo['longitude'] ?? 0.0).toDouble();
         if (lat != 0.0 && lng != 0.0) {
            setState(() {
               liveLocationData = {'latitude': lat, 'longitude': lng};
            });
            if (mapController != null) {
               mapController!.animateCamera(CameraUpdate.newLatLngZoom(LatLng(lat, lng), 15));
            }
         }
      }
    });
  }

  @override
  void dispose() {
    socket?.disconnect();
    socket?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SupervisorDataProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.liveFleet.isEmpty && provider.activeShipments.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        
        final liveFleetCount = provider.liveFleet.length;
        final shipments = provider.activeShipments;
        final isMobile = ResponsiveLayout.isMobile(context);

        // Build Markers
        Set<Marker> markers = {};
        if (liveLocationData != null) {
          final lat = (liveLocationData!['latitude'] ?? 0.0).toDouble();
          final lng = (liveLocationData!['longitude'] ?? 0.0).toDouble();
          if (lat != 0.0 && lng != 0.0) {
            markers.add(
              Marker(
                markerId: const MarkerId('live_driver'),
                position: LatLng(lat, lng),
                infoWindow: InfoWindow(title: 'Trip #$selectedBookingId'),
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
              ),
            );
          }
        }

        return Column(
          children: [
            Expanded(
              flex: isMobile ? 1 : 2,
              child: Container(
                margin: EdgeInsets.all(isMobile ? 12 : 24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Stack(
                  children: [
                    // Real Map
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: GoogleMap(
                        initialCameraPosition: const CameraPosition(
                          target: centerDefault,
                          zoom: 5,
                        ),
                        markers: markers,
                        onMapCreated: (controller) {
                          mapController = controller;
                        },
                        myLocationEnabled: false,
                        zoomControlsEnabled: true,
                      ),
                    ),
                    // Overlay Info
                    Positioned(
                      top: 20,
                      left: 20,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white, 
                          borderRadius: BorderRadius.circular(12), 
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)]
                        ),
                        child: Row(
                          children: [
                            const Icon(LucideIcons.radio, color: Colors.red, size: 16),
                            const SizedBox(width: 8),
                            Text('$liveFleetCount Vehicles Live', style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Active Shipments in Transit', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Expanded(
                      child: shipments.isEmpty
                          ? const Center(child: Text("No active shipments currently."))
                          : ListView.builder(
                              itemCount: shipments.length,
                              itemBuilder: (context, index) {
                                final shipment = shipments[index];
                                final id = shipment['_id'] ?? 'Unknown';
                                final lastUpdated = shipment['updatedAt'] != null ? shipment['updatedAt'].toString().substring(11, 16) : 'N/A';
                                final start = shipment['pickup']?['name'] ?? 'Unknown Start';
                                final end = shipment['dropoff']?['name'] ?? 'Unknown End';
                                final isSelected = id == selectedBookingId;

                                return ListTile(
                                  tileColor: isSelected ? AppTheme.primaryBlue.withOpacity(0.05) : null,
                                  leading: const CircleAvatar(backgroundColor: AppTheme.bgLow, child: Icon(LucideIcons.truck, size: 20, color: AppTheme.electricBlue)),
                                  title: Text('Trip #${id.substring(id.length - 6).toUpperCase()}', style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? AppTheme.primaryBlue : Colors.black)),
                                  subtitle: Text('$start to $end\nLast updated: $lastUpdated'),
                                  isThreeLine: true,
                                  trailing: Icon(isSelected ? LucideIcons.checkCircle2 : LucideIcons.chevronRight, color: isSelected ? AppTheme.primaryBlue : Colors.grey),
                                  onTap: () {
                                    _onShipmentSelected(id);
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
