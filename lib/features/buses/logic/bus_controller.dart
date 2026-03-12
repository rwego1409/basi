import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/bus_repository.dart';
import '../domain/models/bus_model.dart';

final busRepositoryProvider = Provider((ref) => BusRepositoryImpl());

final allBusesProvider = FutureProvider<List<Bus>>((ref) async {
  final repo = ref.watch(busRepositoryProvider);
  return repo.fetchAllBuses();
});

final busesByTripProvider = FutureProvider.family<List<Bus>, String>((ref, tripId) async {
  final repo = ref.watch(busRepositoryProvider);
  return repo.filterByTrip(tripId);
});

final busesByTimeProvider = FutureProvider.family<List<Bus>, String>((ref, departureTime) async {
  final repo = ref.watch(busRepositoryProvider);
  return repo.filterByTime(departureTime);
});

final busDetailProvider = FutureProvider.family<Bus?, int>((ref, busId) async {
  final repo = ref.watch(busRepositoryProvider);
  return repo.getBusById(busId);
});

final busControllerProvider = NotifierProvider<BusController, AsyncValue<List<Bus>>>(() {
  return BusController();
});

class BusController extends Notifier<AsyncValue<List<Bus>>> {
  late final BusRepository repo;

  BusController() {
    repo = BusRepositoryImpl();
  }

  @override
  AsyncValue<List<Bus>> build() {
    return const AsyncLoading();
  }

  Future<void> fetchAllBuses() async {
    state = const AsyncLoading();
    try {
      final buses = await repo.fetchAllBuses();
      state = AsyncData(buses);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> filterByTrip(String tripId) async {
    state = const AsyncLoading();
    try {
      final buses = await repo.filterByTrip(tripId);
      state = AsyncData(buses);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> filterByTime(String departureTime) async {
    state = const AsyncLoading();
    try {
      final buses = await repo.filterByTime(departureTime);
      state = AsyncData(buses);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> createBus(Bus bus) async {
    try {
      await repo.createBus(bus);
      await fetchAllBuses();
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> updateBusAvailability(int busId, int newAvailable) async {
    try {
      await repo.updateBusAvailability(busId, newAvailable);
      await fetchAllBuses();
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> deleteBus(int busId) async {
    try {
      await repo.deleteBus(busId);
      await fetchAllBuses();
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
