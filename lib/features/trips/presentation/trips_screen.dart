import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../common/widgets/error_state_widget.dart';
import '../../../common/widgets/trip_card_skeleton.dart';
import '../../../common/services/cache_service.dart';

class TripsScreen extends StatefulWidget {
  final Function(int)? onNavigate;

  const TripsScreen({super.key, this.onNavigate});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  late List<Map<String, dynamic>> trips;
  String _errorState = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeTrips();
    _initLoadingState();
  }

  Future<void> _initLoadingState() async {
    final loaded = await CacheService.getBool('trips_loaded') ?? false;
    if (loaded) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    if (mounted) setState(() => _isLoading = true);
    Future.delayed(const Duration(seconds: 2), () async {
      if (!mounted) return;
      setState(() => _isLoading = false);
      await CacheService.setBool('trips_loaded', true);
    });
  }

  void _initializeTrips() {
    trips = [
    {
      'id': 1,
      'from': 'Dar es Salaam',
      'to': 'Morogoro',
      'departure': '08:00 AM',
      'arrival': '10:30 AM',
      'distance': '190 km',
      'duration': '2h 30m',
      'busCount': 8,
      'lowestPrice': 500,
    },
    {
      'id': 2,
      'from': 'Dar es Salaam',
      'to': 'Dodoma',
      'departure': '06:00 AM',
      'arrival': '12:00 PM',
      'distance': '450 km',
      'duration': '6h 00m',
      'busCount': 5,
      'lowestPrice': 800,
    },
    {
      'id': 3,
      'from': 'Dar es Salaam',
      'to': 'Mbeya',
      'departure': '08:00 PM',
      'arrival': '06:00 AM+1',
      'distance': '900 km',
      'duration': '10h 00m',
      'busCount': 3,
      'lowestPrice': 1200,
    },
    {
      'id': 4,
      'from': 'Dar es Salaam',
      'to': 'Arusha',
      'departure': '07:00 AM',
      'arrival': '02:00 PM',
      'distance': '630 km',
      'duration': '7h 00m',
      'busCount': 4,
      'lowestPrice': 950,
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
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
                    'Available Trips',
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
                      return const TripCardSkeleton();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    if (_errorState == 'network') {
      return NoNetworkErrorWidget(onRetry: _retry);
    }
    if (_errorState == 'server') {
      return ServerErrorWidget(onRetry: _retry);
    }
    if (_errorState == 'timeout') {
      return TimeoutErrorWidget(onRetry: _retry);
    }
    if (_errorState == 'empty') {
      return EmptyStateWidget(
        title: 'No Trips Available',
        message: 'There are no trips matching your search criteria.',
        icon: Icons.route,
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
                  'Available Trips',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Browse routes and book your journey',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 24),
                if (_isLoading)
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 5,
                    itemBuilder: (context, index) {
                      return const TripCardSkeleton();
                    },
                  )
                else if (trips.isEmpty)
                    EmptyStateWidget(
                      title: 'No Trips Found',
                      message: 'No trips available for your search.',
                      icon: Icons.route,
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: trips.length,
                      itemBuilder: (context, index) {
                        final trip = trips[index];
                        return _buildTripCard(context, theme, trip);
                      },
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTripCard(
    BuildContext context,
    ThemeData theme,
    Map<String, dynamic> trip,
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
          onTap: () {
            context.push('/trip/${trip['id']}/buses', extra: trip);
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trip['from'],
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            trip['departure'],
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: const Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        Icon(
                          Icons.arrow_forward,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          trip['duration'],
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            trip['to'],
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1F2937),
                            ),
                            textAlign: TextAlign.right,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            trip['arrival'],
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: const Color(0xFF6B7280),
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Divider(color: const Color(0xFFE5E7EB), height: 1),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Distance',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          trip['distance'],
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
                          'Available Buses',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${trip['busCount']} buses',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF374151),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'From',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '\$${trip['lowestPrice']}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        theme.colorScheme.primary,
                        theme.colorScheme.primary.withOpacity(0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      'View Buses',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
