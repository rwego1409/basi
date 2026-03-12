import 'package:flutter/material.dart';

class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onNavigate;

  const AppBottomNavBar({
    Key? key,
    required this.currentIndex,
    required this.onNavigate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Clamp currentIndex to valid range (0-4) in case it's out of bounds
    final validIndex = (currentIndex >= 0 && currentIndex <= 4) ? currentIndex : 0;
    
    return BottomNavigationBar(
      currentIndex: validIndex,
      onTap: onNavigate,
      backgroundColor: Colors.white,
      selectedItemColor: Theme.of(context).colorScheme.primary,
      unselectedItemColor: const Color(0xFF9CA3AF),
      elevation: 20,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.directions_bus),
          label: 'Buses',
        ),
        BottomNavigationBarItem(icon: Icon(Icons.route), label: 'Trips'),
        BottomNavigationBarItem(
          icon: Icon(Icons.bookmark),
          label: 'Bookings',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.account_balance_wallet),
          label: 'Float',
        ),
      ],
    );
  }
}
