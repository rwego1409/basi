import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/logic/auth_controller.dart';
import 'dashboard_screen.dart';
import '../../../features/buses/presentation/buses_screen.dart';
import '../../../features/trips/presentation/trips_screen.dart';
import '../../../features/bookings/presentation/bookings_screen.dart';
import '../../../features/float/presentation/float_screen.dart';
import '../../../features/profile/presentation/profile_screen.dart';
import '../../../features/agent/presentation/agent_booking_screen.dart';
import '../../../common/widgets/app_bottom_nav_bar.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final user = ref.watch(authControllerProvider).value;
        final theme = Theme.of(context);

        return Scaffold(
          key: _scaffoldKey,
          appBar: AppBar(
            title: const Text('Bus Ticket System'),
            centerTitle: true,
            elevation: 0,
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(16),
              ),
            ),
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      _scaffoldKey.currentState?.openDrawer();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: const Icon(Icons.menu),
                  ),
                ),
              ),
            ),
            actions: [
              // Profile photo - direct navigation to ProfileScreen
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProfileScreen(
                              userName: user?.name ?? 'User',
                              userEmail: 'user@example.com',
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.3),
                        ),
                        child: Center(
                          child: Text(
                            (user?.name ?? 'U')[0].toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          drawer: _buildSideDrawer(context, theme, user),
          body: _buildBody(context, theme, user),
          bottomNavigationBar: AppBottomNavBar(
            currentIndex: _selectedIndex,
            onNavigate: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, ThemeData theme, user) {
    switch (_selectedIndex) {
      case 0:
        return DashboardScreen(
          onNavigate: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
        );
      case 1:
        return BusesScreen(
          onNavigate: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
        );
      case 2:
        return TripsScreen(
          onNavigate: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
        );
      case 3:
        return BookingsScreen(
          onNavigate: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
        );
      case 4:
        return FloatScreen(
          initialIndex: 4,
          onNavigate: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
        );
      default:
        return DashboardScreen(
          onNavigate: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
        );
    }
  }

  Widget _buildSideDrawer(BuildContext context, ThemeData theme, user) {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.75,
      backgroundColor: Colors.white,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drawer Header
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.primary.withOpacity(0.7),
                    ],
                  ),
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.3),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Center(
                        child: Text(
                          (user?.name ?? 'U')[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user?.name ?? 'User',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'user@example.com',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Navigation Items
              _buildDrawerItem(
                context,
                icon: Icons.dashboard,
                title: 'Dashboard',
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _selectedIndex = 0);
                },
                isActive: _selectedIndex == 0,
                theme: theme,
              ),
              _buildDrawerItem(
                context,
                icon: Icons.directions_bus,
                title: 'Buses',
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _selectedIndex = 1);
                },
                isActive: _selectedIndex == 1,
                theme: theme,
              ),
              _buildDrawerItem(
                context,
                icon: Icons.route,
                title: 'Trips',
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _selectedIndex = 2);
                },
                isActive: _selectedIndex == 2,
                theme: theme,
              ),
              _buildDrawerItem(
                context,
                icon: Icons.bookmark,
                title: 'Bookings',
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _selectedIndex = 3);
                },
                isActive: _selectedIndex == 3,
                theme: theme,
              ),
              _buildDrawerItem(
                context,
                icon: Icons.account_balance_wallet,
                title: 'Float',
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _selectedIndex = 4);
                },
                isActive: _selectedIndex == 4,
                theme: theme,
              ),

              const Divider(height: 24, indent: 16, endIndent: 16),

              // Agent Section
              _buildDrawerItem(
                context,
                icon: Icons.local_offer,
                title: 'Agent Booking',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AgentBookingScreen(),
                    ),
                  );
                },
                theme: theme,
              ),
              _buildDrawerItem(
                context,
                icon: Icons.local_shipping,
                title: 'Track Luggage',
                onTap: () {
                  Navigator.pop(context);
                  context.push('/luggage-tracking');
                },
                theme: theme,
              ),

              const Divider(height: 24, indent: 16, endIndent: 16),

              // Other Options
              _buildDrawerItem(
                context,
                icon: Icons.person,
                title: 'Profile',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProfileScreen(
                        userName: user?.name ?? 'User',
                        userEmail: 'user@example.com',
                      ),
                    ),
                  );
                },
                theme: theme,
              ),
              _buildDrawerItem(
                context,
                icon: Icons.settings,
                title: 'Settings',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProfileScreen(
                        userName: user?.name ?? 'User',
                        userEmail: 'user@example.com',
                      ),
                    ),
                  );
                },
                theme: theme,
              ),
              _buildDrawerItem(
                context,
                icon: Icons.help_outline,
                title: 'Help & Support',
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Help & Support coming soon')),
                  );
                },
                theme: theme,
              ),

              const Divider(height: 24, indent: 16, endIndent: 16),

              // Logout Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Material(
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Logout'),
                          content: const Text('Are you sure you want to logout?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                context.go('/login');
                              },
                              child: const Text('Logout', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.red.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.logout, color: Colors.red, size: 20),
                          SizedBox(width: 12),
                          Text(
                            'Logout',
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required ThemeData theme,
    bool isActive = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: isActive ? theme.colorScheme.primary.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isActive ? theme.colorScheme.primary : const Color(0xFF6B7280),
                  size: 22,
                ),
                const SizedBox(width: 16),
                Text(
                  title,
                  style: TextStyle(
                    color: isActive ? theme.colorScheme.primary : const Color(0xFF374151),
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                if (isActive) ...[
                  const Spacer(),
                  Container(
                    width: 4,
                    height: 24,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
