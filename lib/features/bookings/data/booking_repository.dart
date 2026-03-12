import '../domain/models/booking_model.dart';

abstract class BookingRepository {
  /// Fetch all bookings for a user
  Future<List<Booking>> fetchAllBookings();

  /// Filter bookings by status
  Future<List<Booking>> filterByStatus(String status);

  /// Get booking by ID
  Future<Booking?> getBookingById(String id);

  /// Create new booking
  Future<Booking> createBooking(Booking booking);

  /// Update booking status
  Future<void> updateBookingStatus(String bookingId, String newStatus);

  /// Cancel booking
  Future<void> cancelBooking(String bookingId);

  /// Get upcoming bookings
  Future<List<Booking>> getUpcomingBookings();
}

class BookingRepositoryImpl implements BookingRepository {
  static final List<Booking> _mockBookings = [
    Booking(
      id: 'BK001',
      busName: 'Express Luxury',
      from: 'New York',
      to: 'Boston',
      departDate: 'Dec 15, 2024',
      departTime: '08:00 AM',
      seatNo: 'A-12, A-13',
      totalAmount: 1700,
      status: 'confirmed',
      passengerCount: 2,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    Booking(
      id: 'BK002',
      busName: 'City Cruiser',
      from: 'Boston',
      to: 'Philadelphia',
      departDate: 'Dec 18, 2024',
      departTime: '10:15 AM',
      seatNo: 'B-5',
      totalAmount: 450,
      status: 'pending',
      passengerCount: 1,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Booking(
      id: 'BK003',
      busName: 'Premium Travel',
      from: 'Philadelphia',
      to: 'Washington DC',
      departDate: 'Nov 20, 2024',
      departTime: '02:00 PM',
      seatNo: 'C-18, C-19, C-20',
      totalAmount: 3600,
      status: 'completed',
      passengerCount: 3,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
  ];

  @override
  Future<List<Booking>> fetchAllBookings() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockBookings;
  }

  @override
  Future<List<Booking>> filterByStatus(String status) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockBookings.where((booking) => booking.status == status).toList();
  }

  @override
  Future<Booking?> getBookingById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _mockBookings.firstWhere((booking) => booking.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Booking> createBooking(Booking booking) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockBookings.add(booking);
    return booking;
  }

  @override
  Future<void> updateBookingStatus(String bookingId, String newStatus) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _mockBookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      _mockBookings[index] = _mockBookings[index].copyWith(status: newStatus);
    }
  }

  @override
  Future<void> cancelBooking(String bookingId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _mockBookings.indexWhere((b) => b.id == bookingId);
    if (index != -1) {
      _mockBookings[index] = _mockBookings[index].copyWith(status: 'cancelled');
    }
  }

  @override
  Future<List<Booking>> getUpcomingBookings() async {
    await Future.delayed(const Duration(milliseconds: 300));
    final now = DateTime.now();
    return _mockBookings
        .where((booking) => booking.createdAt.isAfter(now.subtract(const Duration(days: 7))))
        .toList();
  }
}
