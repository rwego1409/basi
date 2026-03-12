import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../common/widgets/error_state_widget.dart';

class TripBusesScreen extends StatefulWidget {
  final String tripId;
  final Map<String, dynamic>? tripData;

  const TripBusesScreen({
    super.key,
    required this.tripId,
    this.tripData,
  });

  @override
  State<TripBusesScreen> createState() => _TripBusesScreenState();
}

class _TripBusesScreenState extends State<TripBusesScreen> {
  late Map<String, dynamic> trip;
  late List<Map<String, dynamic>> buses;
  String _errorState = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    trip = widget.tripData ?? _getDefaultTrip();
    _initializeBuses();
  }

  Map<String, dynamic> _getDefaultTrip() {
    return {
      'id': widget.tripId,
      'from': 'New York',
      'to': 'Boston',
      'departure': '08:00 AM',
      'arrival': '12:30 PM',
      'distance': '215 km',
      'duration': '4h 30m',
      'busCount': 5,
      'lowestPrice': 45,
    };
  }

  void _initializeBuses() {
    // Buses available for this trip route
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
        'departure': '08:00 AM',
        'arrival': '12:30 PM',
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
        'departure': '08:15 AM',
        'arrival': '12:45 PM',
      },
      {
        'id': 3,
        'name': 'Premium Travel',
        'company': 'Elite Motors',
        'type': 'AC Semi Sleeper',
        'seats': 40,
        'available': 5,
        'price': 650,
        'rating': 4.9,
        'reviews': 489,
        'departure': '08:30 AM',
        'arrival': '01:00 PM',
      },
      {
        'id': 4,
        'name': 'Standard Coach',
        'company': 'City Link',
        'type': 'Non-AC Seater',
        'seats': 60,
        'available': 18,
        'price': 350,
        'rating': 3.8,
        'reviews': 92,
        'departure': '09:00 AM',
        'arrival': '01:30 PM',
      },
      {
        'id': 5,
        'name': 'Comfort Express',
        'company': 'TravelPro',
        'type': 'AC Semi Sleeper',
        'seats': 48,
        'available': 20,
        'price': 550,
        'rating': 4.6,
        'reviews': 267,
        'departure': '09:30 AM',
        'arrival': '02:00 PM',
      },
    ];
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_errorState == 'network') {
      return Scaffold(
        appBar: AppBar(
          title: Text('${trip['from']} → ${trip['to']}'),
          centerTitle: true,
        ),
        body: NoNetworkErrorWidget(onRetry: _retry),
      );
    }

    if (_errorState == 'server') {
      return Scaffold(
        appBar: AppBar(
          title: Text('${trip['from']} → ${trip['to']}'),
          centerTitle: true,
        ),
        body: ServerErrorWidget(onRetry: _retry),
      );
    }

    if (buses.isEmpty && !_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text('${trip['from']} → ${trip['to']}'),
          centerTitle: true,
        ),
        body: EmptyStateWidget(
          title: 'No Buses Available',
          message: 'Try searching for a different route',
          icon: Icons.directions_bus,
          onAction: _retry,
          actionLabel: 'Try Again',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${trip['from']} → ${trip['to']}'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Trip Info Header
          Container(
            color: theme.colorScheme.primary.withValues(alpha: 0.08),
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip['duration'],
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${trip['departure']} - ${trip['arrival']}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      trip['distance'],
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${buses.length} buses available',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Buses List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: buses.length,
              itemBuilder: (context, index) {
                final bus = buses[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () {
                      context.push('/booking/${bus['id']}', extra: bus);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            context.push('/booking/${bus['id']}', extra: bus);
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            bus['name'],
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF1F2937),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            bus['company'],
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          'PKR ${bus['price']}',
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color:
                                                theme.colorScheme.primary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.amber
                                                .withValues(alpha: 0.2),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.star,
                                                size: 12,
                                                color: Colors.amber,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${bus['rating']} (${bus['reviews']})',
                                                style: theme.textTheme
                                                    .labelSmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Departure',
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            bus['departure'],
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Arrival',
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            bus['arrival'],
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            'Type',
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            bus['type'],
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: bus['available'] > 5
                                        ? Colors.green.withValues(alpha: 0.1)
                                        : Colors.orange.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${bus['available']} seats available',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: bus['available'] > 5
                                          ? Colors.green
                                          : Colors.orange,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
