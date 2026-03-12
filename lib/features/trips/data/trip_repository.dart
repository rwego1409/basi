import '../domain/models/trip_model.dart';

abstract class TripRepository {
  /// Fetch all available trips
  Future<List<Trip>> fetchAllTrips();

  /// Search trips by route
  Future<List<Trip>> searchTrips(String query);

  /// Get trip by ID
  Future<Trip?> getTripById(int id);

  /// Create new trip
  Future<Trip> createTrip(Trip trip);

  /// Update trip details
  Future<void> updateTrip(Trip trip);

  /// Delete trip
  Future<void> deleteTrip(int tripId);
}

class TripRepositoryImpl implements TripRepository {
  static final List<Trip> _mockTrips = [
    Trip(
      id: 1,
      from: 'Dar es Salaam',
      to: 'Morogoro',
      departure: '08:00 AM',
      arrival: '10:30 AM',
      distance: '190 km',
      duration: '2h 30m',
      busCount: 8,
      lowestPrice: 500,
    ),
    Trip(
      id: 2,
      from: 'Dar es Salaam',
      to: 'Dodoma',
      departure: '06:00 AM',
      arrival: '12:00 PM',
      distance: '450 km',
      duration: '6h 00m',
      busCount: 5,
      lowestPrice: 800,
    ),
    Trip(
      id: 3,
      from: 'Dar es Salaam',
      to: 'Mbeya',
      departure: '08:00 PM',
      arrival: '06:00 AM+1',
      distance: '900 km',
      duration: '10h 00m',
      busCount: 3,
      lowestPrice: 1200,
    ),
    Trip(
      id: 4,
      from: 'Dar es Salaam',
      to: 'Arusha',
      departure: '07:00 AM',
      arrival: '02:00 PM',
      distance: '630 km',
      duration: '7h 00m',
      busCount: 4,
      lowestPrice: 950,
    ),
  ];

  @override
  Future<List<Trip>> fetchAllTrips() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockTrips;
  }

  @override
  Future<List<Trip>> searchTrips(String query) async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    if (query.isEmpty) {
      return [];
    }

    final lowerQuery = query.toLowerCase();
    return _mockTrips.where((trip) {
      return trip.from.toLowerCase().contains(lowerQuery) ||
          trip.to.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  @override
  Future<Trip?> getTripById(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    try {
      return _mockTrips.firstWhere((trip) => trip.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Trip> createTrip(Trip trip) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockTrips.add(trip);
    return trip;
  }

  @override
  Future<void> updateTrip(Trip trip) async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    final index = _mockTrips.indexWhere((t) => t.id == trip.id);
    if (index != -1) {
      _mockTrips[index] = trip;
    }
  }

  @override
  Future<void> deleteTrip(int tripId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _mockTrips.removeWhere((trip) => trip.id == tripId);
  }
}
