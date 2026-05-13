import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';

class TrackingPage extends StatelessWidget {
  const TrackingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 2,
          child: Container(
            margin: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Stack(
              children: [
                // Map Placeholder
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(24),
                    image: const DecorationImage(
                      image: NetworkImage('https://maps.googleapis.com/maps/api/staticmap?center=28.6139,77.2090&zoom=12&size=1200x800&key=YOUR_API_KEY'),
                      fit: BoxFit.cover,
                      opacity: 0.5,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(LucideIcons.map, size: 48, color: AppTheme.slateGray),
                        const SizedBox(height: 16),
                        const Text('Live Fleet Map', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.primaryBlue)),
                        Text('Google Maps Integration Ready', style: TextStyle(color: AppTheme.slateGray.withOpacity(0.7))),
                      ],
                    ),
                  ),
                ),
                // Overlay Info
                Positioned(
                  top: 20,
                  left: 20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)]),
                    child: Row(
                      children: [
                        const Icon(LucideIcons.radio, color: Colors.red, size: 16),
                        const SizedBox(width: 8),
                        const Text('42 Vehicles Live', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Active Shipments in Transit', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: 3,
                    itemBuilder: (context, index) {
                      return ListTile(
                        leading: const CircleAvatar(backgroundColor: AppTheme.bgLow, child: Icon(LucideIcons.truck, size: 20, color: AppTheme.electricBlue)),
                        title: Text('Trip #TR-82$index', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: const Text('Last seen: 2 mins ago at Okhla, Delhi'),
                        trailing: const Icon(LucideIcons.chevronRight),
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
  }
}
