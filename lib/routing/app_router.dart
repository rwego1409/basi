import 'package:go_router/go_router.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/agent/presentation/agent_booking_screen.dart';
import '../features/bookings/presentation/booking_detail_screen.dart';
import '../features/trips/presentation/trip_buses_screen.dart';
import '../features/services/presentation/service_selection_screen.dart';
import '../features/luggage/presentation/luggage_booking_screen.dart';
import '../features/luggage/presentation/luggage_tracking_screen.dart';
import '../features/buses/presentation/add_bus_screen.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (_, __) => const HomeScreen(),
      ),
      GoRoute(
        path: '/agent-booking',
        builder: (_, __) => const AgentBookingScreen(),
      ),
      GoRoute(
        path: '/booking/:busId',
        builder: (context, state) {
          final busId = state.pathParameters['busId'];
          final extra = state.extra as Map<String, dynamic>?;
          return BookingDetailScreen(
            busId: busId ?? '',
            busData: extra,
          );
        },
      ),
      GoRoute(
        path: '/trip/:tripId/buses',
        builder: (context, state) {
          final tripId = state.pathParameters['tripId'];
          final extra = state.extra as Map<String, dynamic>?;
          return TripBusesScreen(
            tripId: tripId ?? '',
            tripData: extra,
          );
        },
      ),
      GoRoute(
        path: '/services',
        builder: (_, __) => const ServiceSelectionScreen(),
      ),
      GoRoute(
        path: '/luggage-booking',
        builder: (_, __) => const LuggageBookingScreen(),
      ),
      GoRoute(
        path: '/add-bus',
        builder: (_, __) => const AddBusScreen(),
      ),
      GoRoute(
        path: '/luggage-tracking',
        builder: (_, __) => const LuggageTrackingScreen(),
      ),
    ],
  );
}
