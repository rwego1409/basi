import '../domain/models/bus_model.dart';

abstract class BusRepository {
  /// Fetch all buses
  Future<List<Bus>> fetchAllBuses();

  /// Filter buses by trip ID
  Future<List<Bus>> filterByTrip(String tripId);

  /// Filter buses by departure time
  Future<List<Bus>> filterByTime(String departureTime);

  /// Get bus by ID
  Future<Bus?> getBusById(int id);

  /// Create new bus
  Future<Bus> createBus(Bus bus);

  /// Update bus availability
  Future<void> updateBusAvailability(int busId, int newAvailable);

  /// Delete bus
  Future<void> deleteBus(int busId);
}

class BusRepositoryImpl implements BusRepository {
  static final List<Bus> _mockBuses = [
    Bus(
      id: 1,
      name: 'Express Luxury',
      company: 'FastTravel Co.',
      type: 'AC Sleeper',
      seats: 42,
      available: 8,
      price: 850,
      rating: 4.8,
      reviews: 324,
      trip: 'Dar es Salaam → Morogoro',
      tripId: '1',
      departure: '08:00 AM',
      arrival: '10:30 AM',
    ),
    Bus(
      id: 2,
      name: 'City Cruiser',
      company: 'Urban Rides',
      type: 'Non-AC Seater',
      seats: 56,
      available: 12,
      price: 450,
      rating: 4.2,
      reviews: 156,
      trip: 'Dar es Salaam → Dodoma',
      tripId: '2',
      departure: '06:00 AM',
      arrival: '12:00 PM',
    ),
    Bus(
      id: 3,
      name: 'Premium Travel',
      company: 'Elite Motors',
      type: 'AC Sleeper',
      seats: 48,
      available: 5,
      price: 1200,
      rating: 4.9,
      reviews: 512,
      trip: 'Dar es Salaam → Mbeya',
      tripId: '3',
      departure: '08:00 PM',
      arrival: '06:00 AM+1',
    ),
    Bus(
      id: 4,
      name: 'Budget Route',
      company: 'Economy Express',
      type: 'Non-AC Sleeper',
      seats: 52,
      available: 18,
      price: 600,
      rating: 3.8,
      reviews: 89,
      trip: 'Dar es Salaam → Arusha',
      tripId: '4',
      departure: '07:00 AM',
      arrival: '02:00 PM',
    ),
    Bus(
      id: 5,
      name: 'Express Luxury',
      company: 'FastTravel Co.',
      type: 'AC Sleeper',
      seats: 42,
      available: 15,
      price: 850,
      rating: 4.8,
      reviews: 324,
      trip: 'Dar es Salaam → Morogoro',
      tripId: '1',
      departure: '02:00 PM',
      arrival: '04:30 PM',
    ),
    Bus(
      id: 6,
      name: 'City Link',
      company: 'Urban Rides',
      type: 'Non-AC Seater',
      seats: 56,
      available: 20,
      price: 450,
      rating: 4.2,
      reviews: 156,
      trip: 'Dar es Salaam → Dodoma',
      tripId: '2',
      departure: '02:00 PM',
      arrival: '08:00 PM',
    ),
  ];

  @override
  Future<List<Bus>> fetchAllBuses() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockBuses;
  }

  @override
  Future<List<Bus>> filterByTrip(String tripId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockBuses.where((bus) => bus.tripId == tripId).toList();
  }

  @override
  Future<List<Bus>> filterByTime(String departureTime) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockBuses.where((bus) => bus.departure == departureTime).toList();
  }

  @override
  Future<Bus?> getBusById(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _mockBuses.firstWhere((bus) => bus.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Bus> createBus(Bus bus) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockBuses.add(bus);
    return bus;
  }

  @override
  Future<void> updateBusAvailability(int busId, int newAvailable) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _mockBuses.indexWhere((b) => b.id == busId);
    if (index != -1) {
      _mockBuses[index] = _mockBuses[index].copyWith(available: newAvailable);
    }
  }

  @override
  Future<void> deleteBus(int busId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _mockBuses.removeWhere((bus) => bus.id == busId);
  }
}
