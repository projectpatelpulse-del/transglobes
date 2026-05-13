import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/supervisor_auth_provider.dart';
import 'responsive_layout.dart';

class MainShell extends StatefulWidget {
  final Widget child;
  final String title;
  final int selectedIndex;
  final Function(int) onIndexChanged;

  const MainShell({
    super.key,
    required this.child,
    required this.title,
    required this.selectedIndex,
    required this.onIndexChanged,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<SupervisorAuthProvider>(context);
    
    return Scaffold(
      body: ResponsiveLayout(
        mobile: _MobileLayout(widget: widget, auth: auth),
        web: _WebLayout(widget: widget, auth: auth),
      ),
    );
  }
}

class _WebLayout extends StatelessWidget {
  final MainShell widget;
  final SupervisorAuthProvider auth;

  const _WebLayout({required this.widget, required this.auth});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Sidebar
        Container(
          width: 280,
          color: AppTheme.primaryBlue,
          child: Column(
            children: [
              const SizedBox(height: 48),
              _buildLogo(),
              const SizedBox(height: 48),
              _buildSidebarItem(LucideIcons.layoutGrid, 'Dashboard', 0),
              _buildSidebarItem(LucideIcons.package, 'Bookings', 1),
              _buildSidebarItem(LucideIcons.users, 'Drivers', 2),
              _buildSidebarItem(LucideIcons.truck, 'Fleet', 3),
              _buildSidebarItem(LucideIcons.map, 'Live Track', 4),
              _buildSidebarItem(LucideIcons.barChart3, 'Reports', 5),
              _buildSidebarItem(LucideIcons.bell, 'Notifications', 6),
              const Spacer(),
              _buildSidebarItem(LucideIcons.settings, 'Settings', 7),
              ListTile(
                leading: const Icon(LucideIcons.logOut, color: Colors.white54, size: 20),
                title: const Text('Logout', style: TextStyle(color: Colors.white70)),
                onTap: () => auth.logout(),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
        // Main Content
        Expanded(
          child: Column(
            children: [
              _buildTopHeader(context),
              Expanded(child: widget.child),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLogo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.electricBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(LucideIcons.shieldCheck, color: AppTheme.electricBlue, size: 24),
          ),
          const SizedBox(width: 12),
          Text('TRANSGLOBE', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(IconData icon, String label, int index) {
    bool isSelected = widget.selectedIndex == index;
    return ListTile(
      leading: Icon(icon, color: isSelected ? Colors.white : Colors.white54, size: 20),
      title: Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.white70, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      selected: isSelected,
      selectedTileColor: AppTheme.electricBlue.withOpacity(0.1),
      onTap: () => widget.onIndexChanged(index),
    );
  }

  Widget _buildTopHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(widget.title, style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
          Row(
            children: [
              const Icon(LucideIcons.search, color: AppTheme.slateGray, size: 20),
              const SizedBox(width: 24),
              const Icon(LucideIcons.bell, color: AppTheme.slateGray, size: 20),
              const SizedBox(width: 24),
              CircleAvatar(
                backgroundColor: AppTheme.bgLow,
                child: Text(auth.account?.name.substring(0, 1) ?? 'S', style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MobileLayout extends StatelessWidget {
  final MainShell widget;
  final SupervisorAuthProvider auth;

  const _MobileLayout({required this.widget, required this.auth});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(LucideIcons.bell), onPressed: () {}),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.bgLow,
              child: Text(auth.account?.name.substring(0, 1) ?? 'S', style: const TextStyle(fontSize: 12, color: AppTheme.primaryBlue, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: widget.selectedIndex > 4 ? 0 : widget.selectedIndex,
        onTap: (index) => widget.onIndexChanged(index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.electricBlue,
        unselectedItemColor: AppTheme.slateGray,
        items: const [
          BottomNavigationBarItem(icon: Icon(LucideIcons.layoutGrid), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(LucideIcons.package), label: 'Bookings'),
          BottomNavigationBarItem(icon: Icon(LucideIcons.truck), label: 'Fleet'),
          BottomNavigationBarItem(icon: Icon(LucideIcons.map), label: 'Track'),
          BottomNavigationBarItem(icon: Icon(LucideIcons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
