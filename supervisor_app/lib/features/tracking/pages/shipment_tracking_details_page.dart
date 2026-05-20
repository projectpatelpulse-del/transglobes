import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/supervisor_data_provider.dart';
import '../../../core/network/api_config.dart';

class ShipmentTrackingDetailsPage extends StatefulWidget {
  final String bookingId;

  const ShipmentTrackingDetailsPage({super.key, required this.bookingId});

  @override
  State<ShipmentTrackingDetailsPage> createState() => _ShipmentTrackingDetailsPageState();
}

class _ShipmentTrackingDetailsPageState extends State<ShipmentTrackingDetailsPage> {
  late IO.Socket socket;
  Map<String, dynamic>? liveLocationData;
  GoogleMapController? mapController;

  @override
  void initState() {
    super.initState();
    // Fetch initial details
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SupervisorDataProvider>(context, listen: false).fetchShipmentTracking(widget.bookingId);
    });

    // Initialize Socket
    _initSocket();
  }

  void _initSocket() {
    // Connect to the backend socket
    final String baseApiUrl = ApiConfig.baseUrl;
    String socketUrl = baseApiUrl;
    if (baseApiUrl.contains('/api')) {
      socketUrl = baseApiUrl.split('/api')[0];
    }

    socket = IO.io(socketUrl, IO.OptionBuilder()
      .setTransports(['websocket'])
      .disableAutoConnect()
      .build());

    socket.connect();

    socket.onConnect((_) {
      debugPrint('Connected to Socket');
      socket.emit('join_tracking', widget.bookingId);
    });

    socket.on('fleet_location_updated', (data) {
      debugPrint('Live location updated: $data');
      setState(() {
        liveLocationData = data;
      });
      if (mapController != null && data != null) {
        final lat = data['latitude'] ?? 0.0;
        final lng = data['longitude'] ?? 0.0;
        if (lat != 0.0 && lng != 0.0) {
          mapController!.animateCamera(CameraUpdate.newLatLng(LatLng(lat, lng)));
        }
      }
    });

    socket.onDisconnect((_) => debugPrint('Disconnected from Socket'));
  }

  @override
  void dispose() {
    socket.disconnect();
    socket.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLow,
      appBar: AppBar(
        title: const Text('Live Tracking Details', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Consumer<SupervisorDataProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.currentShipmentTracking == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final trackingInfo = provider.currentShipmentTracking;
          
          if (trackingInfo == null) {
            return const Center(child: Text("Could not load tracking information."));
          }

          // Merge liveLocationData if available, else use static trackingInfo
          final latitude = liveLocationData?['latitude'] ?? trackingInfo['latitude'] ?? 0.0;
          final longitude = liveLocationData?['longitude'] ?? trackingInfo['longitude'] ?? 0.0;
          final speed = liveLocationData?['speed'] ?? trackingInfo['speed'] ?? 0.0;
          final status = liveLocationData?['status'] ?? trackingInfo['status'] ?? 'offline';

          final bookingInfo = trackingInfo['bookingId'] ?? {};
          final driverInfo = trackingInfo['driverId'] ?? {};

          return Column(
            children: [
              // Map Area
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  color: const Color(0xFFF1F5F9),
                  child: Stack(
                    children: [
                      GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: LatLng(latitude != 0.0 ? latitude : 28.6139, longitude != 0.0 ? longitude : 77.2090),
                          zoom: 15,
                        ),
                        markers: {
                          if (latitude != 0.0 && longitude != 0.0)
                            Marker(
                              markerId: const MarkerId('live_driver'),
                              position: LatLng(latitude, longitude),
                              infoWindow: InfoWindow(title: 'Booking #${widget.bookingId.substring(0, 8)}'),
                              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
                            ),
                        },
                        onMapCreated: (controller) {
                          mapController = controller;
                        },
                        myLocationEnabled: false,
                        zoomControlsEnabled: true,
                      ),
                      Positioned(
                        top: 16,
                        left: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
                          ),
                          child: Text(
                            'Speed: $speed km/h • Status: ${status.toString().toUpperCase()}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Info Area
              Expanded(
                flex: 3,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -5))],
                  ),
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      // Booking Details
                      const Text('Shipment Route', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              const Icon(LucideIcons.circleDot, color: AppTheme.electricBlue, size: 16),
                              Container(height: 40, width: 2, color: AppTheme.electricBlue.withOpacity(0.3)),
                              const Icon(LucideIcons.mapPin, color: Colors.red, size: 16),
                            ],
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(bookingInfo['pickup']?['name'] ?? 'Pickup', style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text(bookingInfo['pickup']?['address'] ?? 'Pickup Address', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                const SizedBox(height: 16),
                                Text(bookingInfo['dropoff']?['name'] ?? 'Dropoff', style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text(bookingInfo['dropoff']?['address'] ?? 'Dropoff Address', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 48),
                      // Driver & Vehicle Details
                      const Text('Driver & Vehicle', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          backgroundColor: AppTheme.bgLow,
                          child: Icon(LucideIcons.user, color: AppTheme.primaryBlue),
                        ),
                        title: Text(driverInfo['name'] ?? 'Unassigned Driver', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Phone: ${driverInfo['mobileNumber'] ?? 'N/A'}'),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          backgroundColor: AppTheme.bgLow,
                          child: Icon(LucideIcons.truck, color: AppTheme.primaryBlue),
                        ),
                        title: Text(driverInfo['vehicleNumberPlate'] ?? 'Unknown Vehicle', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Model: ${driverInfo['vehicleModel'] ?? 'N/A'}'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
