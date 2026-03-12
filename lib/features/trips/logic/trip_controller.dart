import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/trip_repository.dart';
import '../domain/models/trip_model.dart';

final tripRepositoryProvider = Provider((ref) => TripRepositoryImpl());

final allTripsProvider = FutureProvider<List<Trip>>((ref) async {
  final repo = ref.watch(tripRepositoryProvider);
  return repo.fetchAllTrips();
});

final tripSearchProvider = FutureProvider.family<List<Trip>, String>((ref, query) async {
  final repo = ref.watch(tripRepositoryProvider);
  return repo.searchTrips(query);
});

final tripDetailProvider = FutureProvider.family<Trip?, int>((ref, tripId) async {
  final repo = ref.watch(tripRepositoryProvider);
  return repo.getTripById(tripId);
});

final tripControllerProvider = NotifierProvider<TripController, AsyncValue<List<Trip>>>(() {
  return TripController();
});

class TripController extends Notifier<AsyncValue<List<Trip>>> {
  late final TripRepository repo;

  TripController() {
    repo = TripRepositoryImpl();
  }

  @override
  AsyncValue<List<Trip>> build() {
    return const AsyncLoading();
  }

  Future<void> fetchAllTrips() async {
    state = const AsyncLoading();
    try {
      final trips = await repo.fetchAllTrips();
      state = AsyncData(trips);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> searchTrips(String query) async {
    state = const AsyncLoading();
    try {
      final trips = await repo.searchTrips(query);
      state = AsyncData(trips);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> createTrip(Trip trip) async {
    try {
      await repo.createTrip(trip);
      await fetchAllTrips();
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> updateTrip(Trip trip) async {
    try {
      await repo.updateTrip(trip);
      await fetchAllTrips();
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> deleteTrip(int tripId) async {
    try {
      await repo.deleteTrip(tripId);
      await fetchAllTrips();
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
