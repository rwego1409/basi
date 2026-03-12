import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/booking_repository.dart';
import '../domain/models/booking_model.dart';

final bookingRepositoryProvider = Provider((ref) => BookingRepositoryImpl());

final allBookingsProvider = FutureProvider<List<Booking>>((ref) async {
  final repo = ref.watch(bookingRepositoryProvider);
  return repo.fetchAllBookings();
});

final bookingsByStatusProvider = FutureProvider.family<List<Booking>, String>((ref, status) async {
  final repo = ref.watch(bookingRepositoryProvider);
  return repo.filterByStatus(status);
});

final bookingDetailProvider = FutureProvider.family<Booking?, String>((ref, bookingId) async {
  final repo = ref.watch(bookingRepositoryProvider);
  return repo.getBookingById(bookingId);
});

final upcomingBookingsProvider = FutureProvider<List<Booking>>((ref) async {
  final repo = ref.watch(bookingRepositoryProvider);
  return repo.getUpcomingBookings();
});

final bookingControllerProvider = NotifierProvider<BookingController, AsyncValue<List<Booking>>>(() {
  return BookingController();
});

class BookingController extends Notifier<AsyncValue<List<Booking>>> {
  late final BookingRepository repo;

  BookingController() {
    repo = BookingRepositoryImpl();
  }

  @override
  AsyncValue<List<Booking>> build() {
    return const AsyncLoading();
  }

  Future<void> fetchAllBookings() async {
    state = const AsyncLoading();
    try {
      final bookings = await repo.fetchAllBookings();
      state = AsyncData(bookings);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> filterByStatus(String status) async {
    state = const AsyncLoading();
    try {
      final bookings = await repo.filterByStatus(status);
      state = AsyncData(bookings);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> createBooking(Booking booking) async {
    try {
      await repo.createBooking(booking);
      await fetchAllBookings();
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> updateBookingStatus(String bookingId, String newStatus) async {
    try {
      await repo.updateBookingStatus(bookingId, newStatus);
      await fetchAllBookings();
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> cancelBooking(String bookingId) async {
    try {
      await repo.cancelBooking(bookingId);
      await fetchAllBookings();
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
