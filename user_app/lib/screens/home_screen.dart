import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../models/booking_model.dart';
import '../providers/api_state_providers.dart';
import '../services/auth_service.dart';
import '../providers/user_provider.dart';
import 'location_search_screen.dart';
import 'ride_booking_screen.dart';
import 'ride_tracking_screen.dart';
import 'wallet_screen.dart';
import 'profile_screen.dart';
import 'payments_screen.dart';
import 'offers_screen.dart';
import 'settings_screen.dart';
import 'support_screen.dart';
import 'about_screen.dart';
import 'logistics_booking_screen.dart';
import 'bus_booking_screen.dart';
import 'my_logistics_bookings_screen.dart';
import 'login_screen.dart';
import 'notifications_screen.dart';
import '../services/rest_api_repository.dart';


void navigateToRideTracking(BuildContext context, dynamic booking) {
  if (booking is BookingModel) booking = booking.rawJson;
  final locations = booking['locations'] as List?;
  final pLoc = locations != null && locations.isNotEmpty ? locations[0] : null;
  final dLoc = locations != null && locations.length > 1 ? locations[1] : null;

  final pickupMap = {
    'name': booking['pickupAddress']?['label'] ?? booking['pickup']?['name'] ?? pLoc?['title'] ?? pLoc?['address'] ?? 'Pickup',
    'lat': booking['pickupAddress']?['lat'] ?? booking['pickup']?['lat'] ?? pLoc?['latitude'] ?? pLoc?['lat'] ?? 0.0,
    'lng': booking['pickupAddress']?['lng'] ?? booking['pickup']?['lng'] ?? pLoc?['longitude'] ?? pLoc?['lng'] ?? 0.0,
  };

  final dropoffMap = {
    'name': booking['receivedAddress']?['label'] ?? booking['dropoff']?['name'] ?? dLoc?['title'] ?? dLoc?['address'] ?? 'Drop-off',
    'lat': booking['receivedAddress']?['lat'] ?? booking['dropoff']?['lat'] ?? dLoc?['latitude'] ?? dLoc?['lat'] ?? 0.0,
    'lng': booking['receivedAddress']?['lng'] ?? booking['dropoff']?['lng'] ?? dLoc?['longitude'] ?? dLoc?['lng'] ?? 0.0,
  };

  final vehicleMap = {
    'name': booking['vehicleType'] ?? booking['rideMode'] ?? 'Vehicle',
    'price': (booking['totalPrice'] ?? booking['fare'] ?? booking['estimatedFare'] ?? 0.0).toString(),
  };

  final rideId = booking['bookingId'] ?? booking['_id'] ?? '';
  final otp = booking['otp']?.toString();
  final driverData = booking['driver'];
  final distance = (booking['distance'] ?? '').toString();

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => RideTrackingScreen(
        pickup: pickupMap,
        dropoff: dropoffMap,
        vehicle: vehicleMap,
        rideId: rideId,
        otp: otp,
        driverData: driverData,
        distance: distance,
      ),
    ),
  );
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final List<Widget> tabs = [
      HomeTab(onMenuPressed: () {
        _scaffoldKey.currentState?.openDrawer();
      }),
      const ActivityTab(),
      const WalletScreen(),
      AccountTab(
        onTabChange: (index) {
          setState(() => _currentIndex = index);
        },
      ),
    ];

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(context),
      body: tabs[_currentIndex],
      backgroundColor: context.theme.scaffoldBackgroundColor,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        backgroundColor: context.theme.scaffoldBackgroundColor,
        elevation: 0,
        height: 70,
        surfaceTintColor: Colors.transparent,
        indicatorColor: context.theme.primaryColor.withOpacity(0.1),
        destinations: [
          NavigationDestination(
            icon: Icon(
              Icons.home_outlined,
              color: context.colors.textSecondary,
            ),
            selectedIcon: Icon(Icons.home, color: context.theme.primaryColor),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.history_outlined,
              color: context.colors.textSecondary,
            ),
            selectedIcon: Icon(
              Icons.history,
              color: context.theme.primaryColor,
            ),
            label: 'Activity',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.account_balance_wallet_outlined,
              color: context.colors.textSecondary,
            ),
            selectedIcon: Icon(
              Icons.account_balance_wallet,
              color: context.theme.primaryColor,
            ),
            label: 'Wallet',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.settings_outlined,
              color: context.colors.textSecondary,
            ),
            selectedIcon: Icon(
              Icons.settings,
              color: context.theme.primaryColor,
            ),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    const Color transPurple = Color(0xFF8B7DBE);
    final userAsync = ref.watch(fullUserProfileProvider);
    final isLoggedIn = userAsync.value != null;

    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          // Drawer Header
          DrawerHeader(
            padding: EdgeInsets.zero,
            margin: EdgeInsets.zero,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1A1A1A), Color(0xFF2D2442)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: transPurple.withOpacity(0.2),
                    child: const Icon(Icons.person, color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        userAsync.when(
                          data: (user) => Text(
                            user?.name ?? (isLoggedIn ? "User" : "Guest User"),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          loading: () => const Text("Loading...",
                              style: TextStyle(color: Colors.white70)),
                          error: (_, __) => Text(isLoggedIn ? "User" : "Guest User",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                        ),
                        Text(
                          isLoggedIn ? "4.8 ★ Gold Member" : "Welcome to Transglobe",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Vehicle Modes (Services)
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "OUR SERVICES",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
          _drawerServiceItem(
            context,
            icon: Icons.directions_car_rounded,
            title: "Transglobe (Cabs)",
            subtitle: "Comfortable city rides",
            color: Colors.blue,
            onTap: () {
              Navigator.pop(context);
              // Already on home screen which shows Cabs by default
            },
          ),
          if (isLoggedIn) ...[
            _drawerServiceItem(
              context,
              icon: Icons.local_shipping_rounded,
              title: "Logistics (Trucks)",
              subtitle: "Deliver heavy goods",
              color: Colors.orange,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LogisticsBookingScreen(),
                  ),
                );
              },
            ),
            _drawerServiceItem(
              context,
              icon: Icons.directions_bus_rounded,
              title: "Shuttle (Buses)",
              subtitle: "Smart daily commute",
              color: Colors.purple,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BusBookingScreen(),
                  ),
                );
              },
            ),
          ],

          const Divider(height: 32),

          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _drawerMenuItem(Icons.history, "My Trips", () {
                  Navigator.pop(context);
                  setState(() => _currentIndex = 1);
                }),
                _drawerMenuItem(Icons.account_balance_wallet_outlined,
                    "Wallet", () {
                  Navigator.pop(context);
                  setState(() => _currentIndex = 2);
                }),
                _drawerMenuItem(Icons.local_offer_outlined, "Offers", () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const OffersScreen()),
                  );
                }),
                _drawerMenuItem(Icons.settings_outlined, "Settings", () {
                  Navigator.pop(context);
                  setState(() => _currentIndex = 3);
                }),
                _drawerMenuItem(Icons.help_outline, "Support", () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const SupportScreen()),
                  );
                }),
                const Divider(),
                if (isLoggedIn)
                  _drawerMenuItem(Icons.logout, "Logout", () async {
                    final authService = ref.read(authServiceProvider);
                    final authCtrl = ref.read(authControllerProvider.notifier);
                    // We could get real device ID here, using generic for now
                    await authCtrl.logout('user-device-id', authService: authService);
                    
                    if (context.mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => const LoginScreen()),
                        (route) => false,
                      );
                    }
                  }, isDestructive: true)
                else
                  _drawerMenuItem(Icons.login, "Login", () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  }),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _drawerServiceItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11, color: Colors.black54),
      ),
      trailing: const Icon(Icons.chevron_right, size: 18),
      onTap: onTap,
    );
  }

  Widget _drawerMenuItem(IconData icon, String title, VoidCallback onTap,
      {bool isDestructive = false}) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.red : Colors.black87),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? Colors.red : Colors.black87,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }
}

class HomeTab extends ConsumerStatefulWidget {
  final VoidCallback? onMenuPressed;
  const HomeTab({super.key, this.onMenuPressed});

  @override
  ConsumerState<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends ConsumerState<HomeTab> {
  List<dynamic> _recentBookings = [];
  bool _isLoadingBookings = false;

  @override
  void initState() {
    super.initState();
    _fetchRecentBookings();
  }

  Future<void> _fetchRecentBookings() async {
    try {
      final repo = ref.read(restApiRepositoryProvider);
      if (mounted) setState(() => _isLoadingBookings = true);
      
      final response = await repo.getBookingHistory(limit: 3);

      if (response.success && mounted) {
        setState(() {
          _recentBookings = response.data ?? [];
        });
      }
    } catch (e) {
      debugPrint('Error fetching recent bookings: $e');
    } finally {
      if (mounted) setState(() => _isLoadingBookings = false);
    }
  }


  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _handleWhereTo() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const LocationSearchScreen(title: 'Where to?'),
      ),
    );

    if (result != null && result is Map && mounted) {
      final pickup =
          result['pickup'] ??
          {
            'name': 'Current Location',
            'address': 'Using GPS',
            'lat': 19.0760,
            'lng': 72.8777,
          };
      final dropoff = result['dropoff'] ?? result;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RideBookingScreen(
            pickup: pickup,
            dropoff: Map<String, dynamic>.from(dropoff),
            serviceType: 'cab',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color transPurple = Color(0xFF8B7DBE);
    final userAsync = ref.watch(fullUserProfileProvider);
    final isLoggedIn = userAsync.value != null;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header Row
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    // Menu button
                    GestureDetector(
                      onTap: widget.onMenuPressed,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey[200]!),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.menu,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Search Bar (Tappable)
                    Expanded(
                      child: GestureDetector(
                        onTap: _handleWhereTo,
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F8FA),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.grey[200]!),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.search,
                                color: Colors.grey[500],
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  "Search location",
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Notification Button
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const NotificationsScreen()),
                      ),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: const Icon(Icons.notifications_none_rounded, color: Colors.black87),
                      ),
                    ),
                    // const SizedBox(width: 12),
                    // // Pay Button
                    // Container(
                    //   padding: const EdgeInsets.symmetric(
                    //     horizontal: 16,
                    //     vertical: 10,
                    //   ),
                    //   decoration: BoxDecoration(
                    //     color: Colors.black,
                    //     borderRadius: BorderRadius.circular(22),
                    //   ),
                    //   child: Row(
                    //     children: [
                    //       const Icon(
                    //         Icons.qr_code_scanner,
                    //         color: Colors.white,
                    //         size: 18,
                    //       ),
                    //       const SizedBox(width: 8),
                    //       const Text(
                    //         "Pay",
                    //         style: TextStyle(
                    //           color: Colors.white,
                    //           fontWeight: FontWeight.bold,
                    //           fontSize: 14,
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ),
                 
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 2. Headline
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  "Comfort In Every Mile",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    letterSpacing: -0.5,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // 3. Hero Banner
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF1A1A1A), Color(0xFF2D2442)],
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Car Image (Right aligned)
                      Positioned(
                        right: -10,
                        bottom: 0,
                        top: 0,
                        child: AnimatedOpacity(
                          opacity: 1.0,
                          duration: const Duration(milliseconds: 500),
                          child: Image.asset(
                            "assets/images/homescreen/hero_car.png",
                            width: 260,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      // Content
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              "Get Ready?",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              "Then Let's go now.",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: _handleWhereTo,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: transPurple,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 0,
                              ),
                              child: const Text(
                                "Book Now",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // 4. Top Services
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  "Top Services",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: isLoggedIn
                      ? MainAxisAlignment.spaceBetween
                      : MainAxisAlignment.start,
                  children: [
                    _buildSquareServiceCard(
                      "assets/images/homescreen/service_ride.png",
                      "Transglobe",
                      _handleWhereTo,
                    ),
                    if (isLoggedIn) ...[
                      _buildSquareServiceCard(
                        "assets/images/homescreen/service_outstation.png",
                        "Logistics",
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const LogisticsBookingScreen(),
                            ),
                          );
                        },
                      ),
                      _buildSquareServiceCard(
                        "assets/images/homescreen/service_rental.png",
                        "Shuttle",
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const BusBookingScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // 5. Featured Features (Carousel)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  "Featured Features",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                height: 160,
                child: PageView(
                  controller: PageController(viewportFraction: 0.85),
                  padEnds: false,
                  children: [
                    _buildCarouselCard(
                      "Safe Mobility",
                      "Verified drivers with emergency support",
                      Icons.shield_outlined,
                      const Color(0xFFE8F5E9),
                      const Color(0xFF2E7D32),
                    ),
                    _buildCarouselCard(
                      "Express Logistics",
                      "Real-time tracking for all deliveries",
                      Icons.local_shipping_outlined,
                      const Color(0xFFE3F2FD),
                      const Color(0xFF1976D2),
                    ),
                    _buildCarouselCard(
                      "Smart Shuttle",
                      "Zero-emission commuting for everyone",
                      Icons.eco_outlined,
                      const Color(0xFFFFF3E0),
                      const Color(0xFFE65100),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // 6. Recent Logistics History
              if (_recentBookings.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Recent Logistics",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          // In a real app, this might switch the tab or nav to a screen
                          Navigator.push(context, MaterialPageRoute(builder: (ctx) => const MyLogisticsBookingsScreen()));
                        },
                        child: const Text("See All"),
                      ),
                    ],
                  ),
                ),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _recentBookings.length,
                  itemBuilder: (ctx, index) {
                    return _buildRecentBookingCard(_recentBookings[index]);
                  },
                ),
              ],

              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCarouselCard(
    String title,
    String subtitle,
    IconData icon,
    Color bgColor,
    Color iconColor,
  ) {
    return Container(
      margin: const EdgeInsets.only(right: 16, left: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: iconColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: iconColor.withOpacity(0.7),
                    // height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.6),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
        ],
      ),
    );
  }

  IconData _getVehicleIcon(String vehicle) {
    final v = vehicle.toLowerCase();
    if (v.contains('flight')) return Icons.flight_takeoff_rounded;
    if (v.contains('train')) return Icons.train_rounded;
    if (v.contains('sea')) return Icons.directions_boat_rounded;
    return Icons.local_shipping_rounded;
  }

  Widget _buildRecentBookingCard(dynamic booking) {
    if (booking is BookingModel) booking = booking.rawJson;
    const Color transPurple = Color(0xFF8B7DBE);
    final status = (booking['status'] ?? 'pending').toString();
    final vehicle = booking['vehicleType'] ?? booking['rideMode'] ?? 'Logistics';
    final items = booking['items'] as List? ?? [];
    
    final locations = booking['locations'] as List?;
    final pickup = booking['pickupAddress']?['label'] ?? 
                   booking['pickup']?['name'] ?? 
                   (locations != null && locations.isNotEmpty ? locations[0]['title'] ?? locations[0]['address'] : null) ?? 
                   'Pickup';
    final drop = booking['receivedAddress']?['label'] ?? 
                 booking['dropoff']?['name'] ?? 
                 (locations != null && locations.length > 1 ? locations[1]['title'] ?? locations[1]['address'] : null) ?? 
                 'Delivery';
    final date = DateTime.parse(booking['createdAt']).toLocal();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(24),
      ),
      child: InkWell(
        onTap: () => _showBookingDetails(booking),
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4)],
                ),
                child: Icon(_getVehicleIcon(vehicle), color: Colors.black87, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(vehicle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getHistoryStatusColor(status).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(status.toUpperCase(), 
                            style: TextStyle(color: _getHistoryStatusColor(status), fontSize: 9, fontWeight: FontWeight.bold)),
                        ),
                        if (booking['otp'] != null && (status == 'confirmed' || status == 'processing'))
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: transPurple.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text('OTP: ${booking['otp']}', 
                              style: const TextStyle(color: transPurple, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('$pickup → $drop', 
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey[600], fontSize: 11)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('₹${(double.tryParse((booking['totalPrice'] ?? booking['fare'] ?? 0.0).toString()) ?? 0.0).toStringAsFixed(2)}', 
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Text('${date.day}/${date.month}', style: TextStyle(color: Colors.grey[500], fontSize: 10)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getHistoryStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered': return Colors.green;
      case 'cancelled': return Colors.red;
      case 'in_transit': return Colors.orange;
      case 'confirmed': return Colors.blue;
      default: return Colors.blue;
    }
  }

  void _showBookingDetails(dynamic booking) {
    if (booking is BookingModel) booking = booking.rawJson;
    const Color transPurple = Color(0xFF8B7DBE);
    final status = (booking['status'] ?? 'pending').toString();
    final vehicle = booking['vehicleType'] ?? booking['rideMode'] ?? 'Logistics';
    final items = booking['items'] as List? ?? [];
    
    final locations = booking['locations'] as List?;
    final pAddr = booking['pickupAddress'];
    final rAddr = booking['receivedAddress'];
    final pLoc  = booking['pickup'];
    final dLoc  = booking['dropoff'];

    final pickupLabel = pAddr?['fullAddress'] ?? 
                        pLoc?['address'] ?? 
                        (locations != null && locations.isNotEmpty ? locations[0]['address'] ?? locations[0]['title'] : null) ?? 
                        '';
    final dropoffLabel = rAddr?['fullAddress'] ?? 
                         dLoc?['address'] ?? 
                         (locations != null && locations.length > 1 ? locations[1]['address'] ?? locations[1]['title'] : null) ?? 
                         '';
    final date = DateTime.parse(booking['createdAt']).toLocal();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(vehicle, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                            Text('Booked on ${date.day}/${date.month}/${date.year}', 
                              style: const TextStyle(color: Colors.grey, fontSize: 13)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: _getHistoryStatusColor(status).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(status.toUpperCase(), 
                            style: TextStyle(color: _getHistoryStatusColor(status), fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    if (booking['otp'] != null && (status == 'confirmed' || status == 'processing')) ...[
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: transPurple.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: transPurple.withOpacity(0.2)),
                        ),
                        child: Column(
                          children: [
                            const Text('GIVE THIS OTP TO DRIVER TO START', 
                              style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                            const SizedBox(height: 12),
                            Text(booking['otp'].toString(), 
                              style: const TextStyle(color: transPurple, fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: 10)),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),

                    const Text("Addresses", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 12),
                    _locationDetailItem("Pickup", pickupLabel),
                    const SizedBox(height: 12),
                    _locationDetailItem("Delivery", dropoffLabel),
                    
                    const SizedBox(height: 24),
                    Text("Items (${items.length})", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 12),
                    ...items.map((it) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: const Color(0xFFF7F8FA), borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          const Icon(Icons.inventory_2_outlined, size: 18, color: Colors.grey),
                          const SizedBox(width: 12),
                          Expanded(child: Text(it['itemName'] ?? 'Item', style: const TextStyle(fontWeight: FontWeight.w500))),
                          if (it['length'] != null)
                            Text('${it['length']}x${it['height']}x${it['width']} ${it['unit'] ?? 'cm'}', 
                              style: const TextStyle(fontSize: 10, color: Colors.grey)),
                        ],
                      ),
                    )),

                    const SizedBox(height: 24),
                    const Text("Amount Details", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 12),
                    _amountRow("Vehicle Fare", booking['vehiclePrice'] ?? booking['fare'] ?? 0),
                    if ((booking['helperCost'] ?? 0) > 0)
                      _amountRow("Helper Charges", booking['helperCost']),
                    if ((booking['discountAmount'] ?? 0) > 0)
                      _amountRow("Discount", -(booking['discountAmount'] ?? 0), isDiscount: true),
                    const Divider(height: 24),
                    _amountRow("Total Paid", booking['totalPrice'] ?? booking['fare'] ?? 0, isTotal: true),
                    
                    if (status.toLowerCase() != 'delivered' &&
                        status.toLowerCase() != 'completed' &&
                        status.toLowerCase() != 'cancelled') ...[
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          navigateToRideTracking(context, booking);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          "Track Booking",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _locationDetailItem(String title, String addr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
        Text(addr, style: const TextStyle(fontSize: 13, height: 1.4)),
      ],
    );
  }

  Widget _amountRow(String label, dynamic amount, {bool isDiscount = false, bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: isTotal ? 16 : 13, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
          Text('₹${(double.tryParse(amount.toString()) ?? 0.0).toStringAsFixed(2)}', style: TextStyle(
            fontSize: isTotal ? 18 : 13, 
            fontWeight: FontWeight.bold,
            color: isDiscount ? Colors.green : (isTotal ? Colors.black : Colors.black87)
          )),
        ],
      ),
    );
  }

  Widget _buildSquareServiceCard(
    String imagePath,
    String label,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: (MediaQuery.of(context).size.width - 64) / 3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Box
            Container(
              height: 110,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F5FF), // Soft blue-gray background
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(imagePath, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ActivityTab extends ConsumerStatefulWidget {
  const ActivityTab({super.key});

  @override
  ConsumerState<ActivityTab> createState() => _ActivityTabState();
}

class _ActivityTabState extends ConsumerState<ActivityTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<BookingModel> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchBookings();
  }

  Future<void> _fetchBookings() async {
    try {
      final repo = ref.read(restApiRepositoryProvider);
      final res = await repo.getBookingHistory(limit: 50);
      if (res.success && mounted) {
        setState(() {
          _bookings = res.data ?? [];
          _isLoading = false;
        });
      } else if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (e, stack) {
      debugPrint("ERROR FETCHING BOOKINGS: $e");
      debugPrint("STACKTRACE: $stack");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _resolveBookingLabel(Map<String, dynamic> ride) {
    final display = ride['displayType']?.toString();
    if (display != null && display.isNotEmpty) return display.toUpperCase();

    final category = (ride['bookingCategory'] ?? ride['type'] ?? '').toString().toLowerCase();
    if (category == 'cab' || ride['rideMode'] != null && ride['locations'] is List) {
      return 'CAB';
    }
    if (category == 'shuttle') return 'SHUTTLE';
    if (category == 'logistics' || ride['items'] is List) return 'LOGISTICS';

    final vehicle = (ride['vehicleType'] ?? ride['rideMode'] ?? '').toString().toLowerCase();
    if (vehicle.contains('bus') || vehicle.contains('shuttle')) return 'SHUTTLE';
    if (vehicle.contains('truck') ||
        vehicle.contains('train') ||
        vehicle.contains('flight') ||
        vehicle.contains('cargo') ||
        vehicle.contains('logistics')) {
      return 'LOGISTICS';
    }
    if (rideModelHasCabShape(ride)) return 'CAB';
    return 'RIDE';
  }

  bool rideModelHasCabShape(Map<String, dynamic> ride) {
    return ride['locations'] is List && (ride['locations'] as List).length >= 2;
  }

  Map<String, dynamic> _formatRide(BookingModel rideModel) {
    final ride = rideModel.rawJson;
    final status = (ride['status'] ?? 'pending').toString().toLowerCase();
    final label = _resolveBookingLabel(ride);
    final locations = ride['locations'] as List?;
    final pickup = ride['pickupAddress']?['label'] ??
        ride['pickup']?['address'] ??
        ride['pickup']?['name'] ??
        (locations != null && locations.isNotEmpty
            ? locations[0]['address'] ?? locations[0]['title']
            : null) ??
        'Pickup';
    final drop = ride['receivedAddress']?['label'] ??
        ride['dropoff']?['address'] ??
        ride['dropoff']?['name'] ??
        (locations != null && locations.length > 1
            ? locations[1]['address'] ?? locations[1]['title']
            : null) ??
        'Delivery';
    final dateObj = ride['createdAt'] != null ? DateTime.tryParse(ride['createdAt'])?.toLocal() : null;
    final dateStr = dateObj != null ? '${dateObj.day}/${dateObj.month}/${dateObj.year}' : (ride['date'] ?? 'N/A');
    final price = ride['totalPrice'] ?? ride['fare'] ?? ride['estimatedFare'] ?? 0.0;

    IconData icon = Icons.directions_car;
    Color color = Colors.blue;
    if (label == 'SHUTTLE') {
      icon = Icons.directions_bus;
      color = Colors.purple;
    } else if (label == 'LOGISTICS') {
      icon = Icons.local_shipping;
      color = Colors.orange;
    }

    return {
      'date': dateStr,
      'from': pickup,
      'to': drop,
      'price': '₹${(double.tryParse(price.toString()) ?? 0.0).toStringAsFixed(2)}',
      'type': label,
      'icon': icon,
      'color': color,
      'status': status,
      'originalModel': rideModel,
    };
  }

  List<Map<String, dynamic>> get pastRides {
    return _bookings
        .where((b) {
          final s = (b.rawJson['status'] ?? '').toString().toLowerCase();
          return s == 'delivered' || s == 'cancelled' || s == 'completed';
        })
        .map(_formatRide)
        .toList();
  }

  List<Map<String, dynamic>> get upcomingRides {
    return _bookings
        .where((b) {
          final s = (b.rawJson['status'] ?? '').toString().toLowerCase();
          return s != 'delivered' && s != 'cancelled' && s != 'completed';
        })
        .map(_formatRide)
        .toList();
  }

  void _showRideDetails(Map<String, dynamic> ride, bool isUpcoming) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => Container(
        decoration: BoxDecoration(
          color: sheetContext.theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 6,
                    decoration: BoxDecoration(
                      color: sheetContext.theme.dividerColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ride['type'],
                            style: TextStyle(
                              color: sheetContext.theme.primaryColor,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                          Text(
                            ride['date'],
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: sheetContext.colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (ride['color'] as Color).withOpacity(0.1),
                        shape: BoxShape.circle,
                    ),
                    child: Icon(
                      ride['icon'] as IconData,
                      color: ride['color'] as Color,
                      size: 28,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildDetailRow(Icons.location_on_outlined, "From", ride['from']),
              const SizedBox(height: 12),
              _buildDetailRow(Icons.flag_outlined, "To", ride['to']),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Total Fare",
                    style: TextStyle(
                      fontSize: 16,
                      color: sheetContext.colors.textSecondary,
                    ),
                  ),
                  Text(
                    ride['price'],
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: sheetContext.colors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (isUpcoming) ...[
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    navigateToRideTracking(sheetContext, ride['originalModel']);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    "Track Ride",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              ElevatedButton(
                onPressed: () async {
                  if (isUpcoming) {
                    final bookingId = ride['originalModel']?.bookingId?.isNotEmpty == true 
                        ? ride['originalModel']?.bookingId 
                        : ride['originalModel']?.rawJson?['_id']?.toString() ?? '';
                        
                    if (bookingId != null && bookingId.isNotEmpty) {
                      try {
                        // Show loading indicator on top of bottom sheet using sheetContext
                        showDialog(
                          context: sheetContext,
                          barrierDismissible: false,
                          builder: (dialogContext) => const Center(child: CircularProgressIndicator()),
                        );
                        
                        final repo = ref.read(restApiRepositoryProvider);
                        final response = await repo.cancelBooking(
                          bookingId: bookingId,
                          reason: 'User cancelled via app',
                        );
                        
                        if (sheetContext.mounted) {
                          Navigator.pop(sheetContext); // Close loading indicator
                          Navigator.pop(sheetContext); // Close bottom sheet
                          
                          if (response.success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Ride Cancelled Successfully")),
                            );
                            _fetchBookings(); // Refresh bookings list
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Failed to cancel: ${response.message}")),
                            );
                          }
                        }
                      } catch (e) {
                        if (sheetContext.mounted) {
                          Navigator.pop(sheetContext); // Close loading indicator
                          Navigator.pop(sheetContext); // Close bottom sheet
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Error cancelling: $e")),
                          );
                        }
                      }
                    } else {
                      Navigator.pop(sheetContext);
                    }
                  } else {
                    Navigator.pop(sheetContext);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isUpcoming
                      ? Colors.red
                      : sheetContext.theme.primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  isUpcoming ? "Cancel Ride" : "Rebook Ride",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.theme.dividerColor.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: context.colors.textSecondary, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: context.colors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: context.colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Activity"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Past"),
            Tab(text: "Upcoming"),
          ],
        ),
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator()) 
          : TabBarView(
              controller: _tabController,
              children: [
                _buildRideList(pastRides, false),
                _buildRideList(upcomingRides, true),
              ],
            ),
    );
  }

  Widget _buildRideList(List<Map<String, dynamic>> rides, bool isUpcoming) {
    if (rides.isEmpty) {
      return const Center(child: Text("No activity found"));
    }
    return ListView.builder(
      itemCount: rides.length,
      itemBuilder: (context, index) {
        final ride = rides[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: ride['color'],
            child: Icon(ride['icon'], color: Colors.white),
          ),
          title: Text(ride['date']),
          subtitle: Text("${ride['from']} to ${ride['to']}"),
          trailing: Text(ride['price']),
          onTap: () => _showRideDetails(ride, isUpcoming),
        );
      },
    );
  }
}

class AccountTab extends ConsumerWidget {
  final Function(int)? onTabChange;
  const AccountTab({super.key, this.onTabChange});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fullProfileAsync = ref.watch(fullUserProfileProvider);

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              // Profile Header
              fullProfileAsync.when(
                data: (user) {
                  final userName = user?.name ?? "Transglobal User";
                  final userPhone = user?.phoneNumber ?? "No Phone";

                  return Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName,
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: context.colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.theme.primaryColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.star,
                                        size: 14,
                                        color: context.theme.primaryColor,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        "4.8 Rating",
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: context.theme.primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  userPhone,
                                  style: TextStyle(
                                    color: context.colors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ProfileScreen(),
                          ),
                        ),
                        child: Hero(
                          tag: 'profile_pic',
                          child: Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              color: context.theme.primaryColor.withOpacity(0.1),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: context.theme.primaryColor,
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              Icons.person,
                              size: 40,
                              color: context.theme.primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: CircularProgressIndicator(),
                ),
                error: (err, stack) => const Text("Error loading profile"),
              ),
              const SizedBox(height: 24),

              // Profile Completion Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      context.theme.primaryColor,
                      context.theme.primaryColor.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: context.theme.primaryColor.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Profile Completion",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          "85%",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Stack(
                      children: [
                        Container(
                          height: 6,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        Container(
                          height: 6,
                          width:
                              MediaQuery.of(context).size.width *
                              0.6, // 85% roughly
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Add your email to reach 100% and get ₹50 credit!",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Rewards Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: AppTheme.forestGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.forestGreen.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Transglobal Rewards",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            "Platinum",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "You have earned 1,250 points this month!",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.forestGreen,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                        ),
                        child: const Text(
                          "View Rewards",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Interactive Grid for Quick Actions
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                padding: EdgeInsets.zero,
                children: [
                  _buildGridItem(
                    context,
                    Icons.help_center_outlined,
                    "Help",
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SupportScreen(),
                      ),
                    ),
                  ),
                  _buildGridItem(
                    context,
                    Icons.account_balance_wallet_outlined,
                    "Wallet",
                    () => onTabChange?.call(2),
                  ),
                  _buildGridItem(
                    context,
                    Icons.history_outlined,
                    "Activity",
                    () => onTabChange?.call(1),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Account Options
              _buildMenuSection(context, "Account Settings", [
                _buildMenuRow(
                  context,
                  Icons.person_outline,
                  "Personal Information",
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfileScreen(),
                    ),
                  ),
                ),
                _buildMenuRow(
                  context,
                  Icons.payment_outlined,
                  "Payment Methods",
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PaymentsScreen(),
                    ),
                  ),
                ),
                _buildMenuRow(
                  context,
                  Icons.local_offer_outlined,
                  "Promos & Offers",
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const OffersScreen(),
                    ),
                  ),
                ),
              ]),

              const SizedBox(height: 24),

              // Safety Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blue.withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      color: Colors.blue[800],
                      size: 32,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Safety Center",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.blue[900],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Manage your safety settings and emergency contacts.",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue[800]?.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: Colors.blue[800]),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Refer & Earn Banner
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.orange.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.card_giftcard,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Refer & Earn",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.deepOrange,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Invite friends & earn up to ₹500",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.deepOrange.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text(
                        "Share",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              _buildMenuSection(context, "More Info", [
                _buildMenuRow(
                  context,
                  Icons.settings_outlined,
                  "App Settings",
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsScreen(),
                    ),
                  ),
                ),
                _buildMenuRow(
                  context,
                  Icons.info_outline,
                  "About Transglobal",
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AboutScreen(),
                    ),
                  ),
                ),
                _buildMenuRow(
                  context,
                  Icons.logout,
                  "Logout",
                  () async {
                    // 1. Capture references BEFORE any async gaps
                    final authService = ref.read(authServiceProvider);
                    final authCtrl = ref.read(authControllerProvider.notifier);

                    // 2. Show confirmation dialog
                    // We don't need to manually navigate to LoginScreen because 
                    // AuthWrapper in main.dart watches the auth state.
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text("Logout"),
                        content: const Text("Are you sure you want to exit?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text("Cancel"),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text("Logout", style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      // 3. Perform logout
                      // The AuthWrapper will automatically switch to LoginScreen
                      // once this call updates the state.
                      await authCtrl.logout('user-device-id', authService: authService);
                    }
                  },
                  isDestructive: true,
                ),
              ]),

              const SizedBox(height: 40),
              Center(
                child: Text(
                  "v1.0.4 • Transglobal Mobility",
                  style: TextStyle(
                    color: context.colors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridItem(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: context.theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: context.theme.dividerColor.withOpacity(0.05),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28, color: context.colors.textPrimary),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: context.colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuSection(
    BuildContext context,
    String title,
    List<Widget> items,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: context.colors.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: context.theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.theme.dividerColor.withOpacity(0.05),
            ),
          ),
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _buildMenuRow(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(
        icon,
        color: isDestructive ? Colors.red : context.colors.textPrimary,
        size: 22,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: isDestructive ? Colors.red : context.colors.textPrimary,
        ),
      ),
      trailing: isDestructive
          ? null
          : Icon(
              Icons.chevron_right,
              size: 18,
              color: context.colors.textSecondary,
            ),
    );
  }
}
