import 'package:flutter/material.dart';
import '../../../common/widgets/error_state_widget.dart';
import '../../../common/widgets/bus_card_skeleton.dart';
import '../../../common/services/cache_service.dart';
import '../../bookings/presentation/booking_detail_screen.dart';
import '../../luggage/presentation/luggage_booking_screen.dart';
import 'add_bus_screen.dart';

class BusesScreen extends StatefulWidget {
  final Function(int)? onNavigate;

  const BusesScreen({super.key, this.onNavigate});

  @override
  State<BusesScreen> createState() => _BusesScreenState();
}

class _BusesScreenState extends State<BusesScreen> {
  late List<Map<String, dynamic>> buses;
  late List<Map<String, dynamic>> filteredBuses;
  String _errorState = ''; 
  bool _isLoading = false;
  
  // Search filters
  String? _selectedTrip;
  DateTime? _selectedDate;
  String? _selectedTime;
  
  // Available trips
  final List<Map<String, String>> _trips = [
    {'id': '1', 'route': 'Dar es Salaam → Morogoro', 'distance': '190 km'},
    {'id': '2', 'route': 'Dar es Salaam → Dodoma', 'distance': '450 km'},
    {'id': '3', 'route': 'Dar es Salaam → Mbeya', 'distance': '900 km'},
    {'id': '4', 'route': 'Dar es Salaam → Arusha', 'distance': '630 km'},
  ];
  
  final List<String> _times = [
    '06:00 AM', '08:00 AM', '10:00 AM', '12:00 PM', '02:00 PM', '04:00 PM', '06:00 PM', '08:00 PM'
  ];

  @override
  void initState() {
    super.initState();
    _initializeBuses();
    _applyFilters();
    _initLoadingState();
  }

  Future<void> _initLoadingState() async {
    final loaded = await CacheService.getBool('buses_loaded') ?? false;
    if (loaded) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    if (mounted) setState(() => _isLoading = true);
    Future.delayed(const Duration(seconds: 2), () async {
      if (!mounted) return;
      setState(() => _isLoading = false);
      await CacheService.setBool('buses_loaded', true);
    });
  }

  void _initializeBuses() {
    buses = [
      {
        'id': 1,
        'name': 'Express Luxury',
        'company': 'FastTravel Co.',
        'type': 'AC Sleeper',
        'seats': 42,
        'available': 8,
        'price': 850,
        'rating': 4.8,
        'reviews': 324,
        'trip': 'Dar es Salaam → Morogoro',
        'tripId': '1',
        'departure': '08:00 AM',
        'arrival': '10:30 AM',
      },
      {
        'id': 2,
        'name': 'City Cruiser',
        'company': 'Urban Rides',
        'type': 'Non-AC Seater',
        'seats': 56,
        'available': 12,
        'price': 450,
        'rating': 4.2,
        'reviews': 156,
        'trip': 'Dar es Salaam → Dodoma',
        'tripId': '2',
        'departure': '06:00 AM',
        'arrival': '12:00 PM',
      },
      {
        'id': 3,
        'name': 'Premium Travel',
        'company': 'Elite Motors',
        'type': 'AC Sleeper',
        'seats': 48,
        'available': 5,
        'price': 1200,
        'rating': 4.9,
        'reviews': 512,
        'trip': 'Dar es Salaam → Mbeya',
        'tripId': '3',
        'departure': '08:00 PM',
        'arrival': '06:00 AM+1',
      },
      {
        'id': 4,
        'name': 'Budget Route',
        'company': 'Economy Express',
        'type': 'Non-AC Sleeper',
        'seats': 52,
        'available': 18,
        'price': 600,
        'rating': 3.8,
        'reviews': 89,
        'trip': 'Dar es Salaam → Arusha',
        'tripId': '4',
        'departure': '07:00 AM',
        'arrival': '02:00 PM',
      },
      {
        'id': 5,
        'name': 'Express Luxury',
        'company': 'FastTravel Co.',
        'type': 'AC Sleeper',
        'seats': 42,
        'available': 15,
        'price': 850,
        'rating': 4.8,
        'reviews': 324,
        'trip': 'Dar es Salaam → Morogoro',
        'tripId': '1',
        'departure': '02:00 PM',
        'arrival': '04:30 PM',
      },
      {
        'id': 6,
        'name': 'City Link',
        'company': 'Urban Rides',
        'type': 'Non-AC Seater',
        'seats': 56,
        'available': 20,
        'price': 450,
        'rating': 4.2,
        'reviews': 156,
        'trip': 'Dar es Salaam → Dodoma',
        'tripId': '2',
        'departure': '02:00 PM',
        'arrival': '08:00 PM',
      },
    ];
  }
  
  void _applyFilters() {
    filteredBuses = buses.where((bus) {
      bool matchesTrip = _selectedTrip == null || bus['tripId'] == _selectedTrip;
      bool matchesTime = _selectedTime == null || bus['departure'] == _selectedTime;
      // Note: Date filtering would require adding date field to bus data
      // Currently just filtering by trip and time
      return matchesTrip && matchesTime;
    }).toList();
  }
  
  void _clearFilters() {
    setState(() {
      _selectedTrip = null;
      _selectedDate = null;
      _selectedTime = null;
      _applyFilters();
    });
  }
  
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _applyFilters();
      });
    }
  }

  void _retry() {
    setState(() {
      _errorState = '';
      _isLoading = true;
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  void _showBusDetailsModal(
    BuildContext context,
    ThemeData theme,
    Map<String, dynamic> bus,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  bus['name'],
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  bus['company'],
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 16),
                _buildDetailRow('Bus Type', bus['type']),
                _buildDetailRow('Total Seats', '${bus['seats']} seats'),
                _buildDetailRow('Available', '${bus['available']} seats'),
                _buildDetailRow('Price', '\$${bus['price']}'),
                _buildDetailRow('Rating', '${bus['rating']} (${bus['reviews']} reviews)'),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showServiceSelectionModal(
    BuildContext context,
    ThemeData theme,
    Map<String, dynamic> bus,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Choose Service',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Select what you\'d like to book',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Bus Ticket Option
                  _buildServiceOption(
                    context,
                    theme,
                    icon: Icons.airplane_ticket_rounded,
                    title: 'Bus Ticket',
                    subtitle: 'Tiketi ya Abiria',
                    description: 'Book a seat for your journey',
                    color: theme.colorScheme.primary,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookingDetailScreen(
                            busId: bus['id'].toString(),
                            busData: bus,
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // Luggage Option
                  _buildServiceOption(
                    context,
                    theme,
                    icon: Icons.local_shipping_rounded,
                    title: 'Luggage Receipt',
                    subtitle: 'Risiti ya Mizigo',
                    description: 'Send packages and cargo',
                    color: const Color(0xFFF59E0B),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LuggageBookingScreen(selectedBus: bus),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceOption(
    BuildContext context,
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String description,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF6B7280),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.arrow_forward_rounded, color: color, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Show skeleton loaders while loading
    if (_isLoading) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.primary.withOpacity(0.05),
                theme.colorScheme.secondary.withOpacity(0.03),
              ],
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Available Buses',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Show 5 skeleton loaders
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 5,
                    itemBuilder: (context, index) {
                      return const BusCardSkeleton();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (_errorState == 'network') return NoNetworkErrorWidget(onRetry: _retry);
    if (_errorState == 'server') return ServerErrorWidget(onRetry: _retry);
    if (_errorState == 'timeout') return TimeoutErrorWidget(onRetry: _retry);

    if (_errorState == 'empty') {
      return EmptyStateWidget(
        title: 'No Buses Available',
        message: 'Try different dates or routes.',
        icon: Icons.directions_bus_filled,
        onAction: _retry,
        actionLabel: 'Try Again',
      );
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primary.withOpacity(0.05),
              theme.colorScheme.secondary.withOpacity(0.03),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Available Buses',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Browse and book your preferred bus',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 24),

                // Show skeleton list while loading
                if (_isLoading)
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 5,
                    itemBuilder: (context, index) {
                      return const BusCardSkeleton();
                    },
                  )
                else ...[
                  // Search Filters
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Filter Buses',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Trip Filter
                      DropdownButton<String?>(
                        isExpanded: true,
                        value: _selectedTrip,
                        hint: const Text('Select Trip/Route'),
                        items: [
                          DropdownMenuItem(
                            value: null,
                            child: Text('All Trips', style: theme.textTheme.bodyMedium),
                          ),
                          ..._trips.map((trip) {
                            return DropdownMenuItem(
                              value: trip['id'],
                              child: Text(trip['route']!, style: theme.textTheme.bodySmall),
                            );
                          }).toList(),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedTrip = value;
                            _applyFilters();
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      
                      // Time Filter
                      DropdownButton<String?>(
                        isExpanded: true,
                        value: _selectedTime,
                        hint: const Text('Select Departure Time'),
                        items: [
                          DropdownMenuItem(
                            value: null,
                            child: Text('All Times', style: theme.textTheme.bodyMedium),
                          ),
                          ..._times.map((time) {
                            return DropdownMenuItem(
                              value: time,
                              child: Text(time, style: theme.textTheme.bodySmall),
                            );
                          }).toList(),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedTime = value;
                            _applyFilters();
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      
                      // Date Filter
                      GestureDetector(
                        onTap: () => _selectDate(context),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _selectedDate == null
                                      ? 'Select Date'
                                      : _selectedDate!.toLocal().toString().split(' ')[0],
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Clear Filters Button
                      if (_selectedTrip != null || _selectedTime != null || _selectedDate != null)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _clearFilters,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey[200],
                              foregroundColor: Colors.black87,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                            child: const Text('Clear Filters'),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Buses List with filter results
                if (filteredBuses.isEmpty)
                  EmptyStateWidget(
                    title: 'No Buses Found',
                    message: 'No buses match your search filters.',
                    icon: Icons.directions_bus_filled,
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Found ${filteredBuses.length} bus${filteredBuses.length != 1 ? 'es' : ''}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredBuses.length,
                        itemBuilder: (context, index) {
                          return _buildBusCard(context, theme, filteredBuses[index]);
                        },
                      ),
                    ],
                  ),
                ]
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddBusScreen(),
            ),
          );
        },
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBusCard(
    BuildContext context,
    ThemeData theme,
    Map<String, dynamic> bus,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showServiceSelectionModal(context, theme, bus),
          onLongPress: () => _showBusDetailsModal(context, theme, bus),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.directions_bus,
                        color: theme.colorScheme.primary,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bus['name'],
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            bus['company'],
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: const Color(0xFF6B7280),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.star, size: 16, color: Colors.amber),
                              const SizedBox(width: 4),
                              Text(
                                '${bus['rating']} (${bus['reviews']} reviews)',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: const Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          '\$${bus['price']}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: bus['available'] > 0
                                ? const Color(0xFF10B981).withOpacity(0.1)
                                : const Color(0xFFEF4444).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${bus['available']} seats',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: bus['available'] > 0
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFEF4444),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Divider(color: const Color(0xFFE5E7EB), height: 1),
                const SizedBox(height: 12),
                
                // Trip and Time Information
                Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.route, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              bus['trip'] ?? 'Trip Info',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.schedule, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            '${bus['departure']} - ${bus['arrival']}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bus Type',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          bus['type'],
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF374151),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Seats',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${bus['seats']} seats',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF374151),
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () =>
                          _showBusDetailsModal(context, theme, bus),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              theme.colorScheme.primary,
                              theme.colorScheme.primary.withOpacity(0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'View Details',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
