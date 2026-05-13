import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/corporate_auth_provider.dart';
import '../models/corporate_data_provider.dart';

class AvailableDriversPage extends StatefulWidget {
  const AvailableDriversPage({super.key});

  @override
  State<AvailableDriversPage> createState() => _AvailableDriversPageState();
}

class _AvailableDriversPageState extends State<AvailableDriversPage> {
  final _latController = TextEditingController(text: '28.6139');
  final _lngController = TextEditingController(text: '77.2090');
  final _radiusController = TextEditingController(text: '10');
  
  List<dynamic> _drivers = [];
  Set<Marker> _markers = {};
  bool _isLoading = false;

  void _fetchDrivers() async {
    setState(() => _isLoading = true);
    final auth = Provider.of<CorporateAuthProvider>(context, listen: false);
    final corporateData = Provider.of<CorporateDataProvider>(context, listen: false);
    
    final lat = double.tryParse(_latController.text) ?? 0;
    final lng = double.tryParse(_lngController.text) ?? 0;
    final radius = double.tryParse(_radiusController.text) ?? 0;

    final drivers = await corporateData.fetchAvailableDrivers(auth.token!, lat, lng, radius);
    
    setState(() {
      _drivers = drivers;
      _markers = drivers.map((d) => Marker(
        markerId: MarkerId(d['driver_id'] ?? ''),
        position: LatLng(d['lat'] ?? 0, d['lng'] ?? 0),
        infoWindow: InfoWindow(title: d['name'], snippet: d['vehicle']),
      )).toSet();
      _isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchDrivers());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLow,
      appBar: AppBar(
        title: Text('AVAILABLE DRIVERS', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1)),
        centerTitle: true,
      ),
      body: Row(
        children: [
          Expanded(
            flex: 2,
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: LatLng(double.parse(_latController.text), double.parse(_lngController.text)),
                zoom: 12,
              ),
              markers: _markers,
            ),
          ),
          Container(
            width: 350,
            color: Colors.white,
            child: Column(
              children: [
                _buildFilters(),
                const Divider(),
                Expanded(
                  child: _isLoading 
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        itemCount: _drivers.length,
                        itemBuilder: (context, index) => _buildDriverTile(_drivers[index]),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SEARCH RADIUS', style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.slateGray)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: TextField(controller: _latController, decoration: const InputDecoration(labelText: 'Lat', isDense: true))),
              const SizedBox(width: 8),
              Expanded(child: TextField(controller: _lngController, decoration: const InputDecoration(labelText: 'Lng', isDense: true))),
              const SizedBox(width: 8),
              Expanded(child: TextField(controller: _radiusController, decoration: const InputDecoration(labelText: 'Radius (km)', isDense: true))),
              const SizedBox(width: 8),
              IconButton(onPressed: _fetchDrivers, icon: const Icon(LucideIcons.search, color: AppTheme.electricBlue)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDriverTile(dynamic driver) {
    return ListTile(
      leading: const CircleAvatar(backgroundColor: AppTheme.bgLow, child: Icon(LucideIcons.user, color: AppTheme.primaryBlue, size: 20)),
      title: Text(driver['name'] ?? 'Unknown Driver', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(driver['vehicle'] ?? 'Sedan', style: const TextStyle(fontSize: 12)),
          Row(
            children: [
              const Icon(LucideIcons.star, size: 12, color: Colors.amber),
              const SizedBox(width: 4),
              Text(driver['rating']?.toString() ?? '5.0', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
      trailing: const Icon(LucideIcons.chevronRight, size: 16),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }
}
