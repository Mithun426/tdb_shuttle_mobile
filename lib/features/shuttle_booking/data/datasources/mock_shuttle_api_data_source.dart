import 'package:tdb_shuttle_mobile/core/error/exceptions.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/datasources/shuttle_remote_data_source.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/models/booking_model.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/models/seat_model.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/models/shuttle_route_model.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/seat.dart';

/// Stateful in-memory mock API for shuttle routes, seat maps, and bookings.
///
/// Simulates network latency via [networkDelay] and maintains seat/booking state
/// across calls so the full booking & cancellation flow works end-to-end.
class MockShuttleApiDataSource implements ShuttleRemoteDataSource {
  MockShuttleApiDataSource({
    this.networkDelay = const Duration(milliseconds: 350),
  }) {
    _seedData();
  }

  final Duration networkDelay;

  late final List<ShuttleRouteModel> _routes;
  late final Map<String, List<SeatModel>> _seatsByRoute;
  final List<BookingModel> _bookings = [];
  int _bookingCounter = 1000;

  Future<void> _simulateLatency() async {
    if (networkDelay > Duration.zero) {
      await Future<void>.delayed(networkDelay);
    }
  }

  void _seedData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    _routes = [
      ShuttleRouteModel(
        id: 'route-1',
        busNumber: 'SH-101',
        origin: 'Central Station',
        destination: 'Tech Park Gate A',
        departureTime: today.add(const Duration(hours: 8, minutes: 30)),
        arrivalTime: today.add(const Duration(hours: 9, minutes: 15)),
        pricePerSeat: 5.50,
        totalSeats: 20,
        availableSeats: 16,
      ),
      ShuttleRouteModel(
        id: 'route-2',
        busNumber: 'SH-204',
        origin: 'Central Station',
        destination: 'Airport Terminal 2',
        departureTime: today.add(const Duration(hours: 10, minutes: 0)),
        arrivalTime: today.add(const Duration(hours: 10, minutes: 55)),
        pricePerSeat: 12.00,
        totalSeats: 20,
        availableSeats: 14,
      ),
      ShuttleRouteModel(
        id: 'route-3',
        busNumber: 'SH-309',
        origin: 'North Campus',
        destination: 'Downtown Hub',
        departureTime: today.add(const Duration(hours: 13, minutes: 15)),
        arrivalTime: today.add(const Duration(hours: 13, minutes: 50)),
        pricePerSeat: 4.00,
        totalSeats: 20,
        availableSeats: 18,
      ),
    ];

    _seatsByRoute = {
      'route-1': _buildBusSeats(
        routeId: 'route-1',
        rows: 5,
        bookedSeatNumbers: {'1A', '1B', '3C', '4D'},
      ),
      'route-2': _buildBusSeats(
        routeId: 'route-2',
        rows: 5,
        bookedSeatNumbers: {'1A', '2B', '2C', '3A', '4B', '5D'},
      ),
      'route-3': _buildBusSeats(
        routeId: 'route-3',
        rows: 5,
        bookedSeatNumbers: {'2D', '5A'},
      ),
    };
  }

  List<SeatModel> _buildBusSeats({
    required String routeId,
    required int rows,
    required Set<String> bookedSeatNumbers,
  }) {
    const columnLabels = ['A', 'B', 'C', 'D'];
    final seats = <SeatModel>[];

    for (var row = 1; row <= rows; row++) {
      for (var col = 0; col < columnLabels.length; col++) {
        final seatNumber = '$row${columnLabels[col]}';
        final isBooked = bookedSeatNumbers.contains(seatNumber);
        final seatType =
            (col == 0 || col == 3) ? SeatType.window : SeatType.aisle;

        seats.add(
          SeatModel(
            id: '$routeId-$seatNumber',
            seatNumber: seatNumber,
            row: row,
            column: col,
            status: isBooked ? SeatStatus.booked : SeatStatus.available,
            type: seatType,
          ),
        );
      }
    }

    return seats;
  }

  @override
  Future<List<ShuttleRouteModel>> getShuttleRoutes() async {
    await _simulateLatency();
    return List<ShuttleRouteModel>.unmodifiable(_routes);
  }

  @override
  Future<List<SeatModel>> getSeatsForRoute(String routeId) async {
    await _simulateLatency();
    final seats = _seatsByRoute[routeId];
    if (seats == null) {
      throw NotFoundException('Shuttle route "$routeId" not found.');
    }
    return List<SeatModel>.unmodifiable(seats);
  }

  @override
  Future<BookingModel> bookSeats({
    required String routeId,
    required List<String> seatNumbers,
    required String passengerName,
  }) async {
    await _simulateLatency();

    final routeIndex = _routes.indexWhere((r) => r.id == routeId);
    if (routeIndex == -1) {
      throw NotFoundException('Shuttle route "$routeId" not found.');
    }

    final seats = _seatsByRoute[routeId]!;
    final requestedSet = seatNumbers.toSet();

    for (final seatNum in requestedSet) {
      final seatIndex = seats.indexWhere((s) => s.seatNumber == seatNum);
      if (seatIndex == -1) {
        throw NotFoundException('Seat "$seatNum" does not exist on $routeId.');
      }
      if (!seats[seatIndex].isAvailable) {
        throw SeatUnavailableException(
          'Seat "$seatNum" is already booked.',
        );
      }
    }

    for (var i = 0; i < seats.length; i++) {
      if (requestedSet.contains(seats[i].seatNumber)) {
        seats[i] = seats[i].copyWith(status: SeatStatus.booked);
      }
    }

    final route = _routes[routeIndex];
    _routes[routeIndex] = route.copyWith(
      availableSeats: route.availableSeats - requestedSet.length,
    );

    _bookingCounter++;
    final booking = BookingModel(
      id: 'BK-$_bookingCounter',
      routeId: route.id,
      busNumber: route.busNumber,
      origin: route.origin,
      destination: route.destination,
      departureTime: route.departureTime,
      seatNumbers: List<String>.unmodifiable(seatNumbers),
      passengerName: passengerName,
      totalPrice: route.pricePerSeat * seatNumbers.length,
      status: BookingStatus.confirmed,
      createdAt: DateTime.now(),
    );

    _bookings.insert(0, booking);
    return booking;
  }

  @override
  Future<List<BookingModel>> getBookings() async {
    await _simulateLatency();
    return List<BookingModel>.unmodifiable(_bookings);
  }

  @override
  Future<BookingModel> cancelBooking(String bookingId) async {
    await _simulateLatency();

    final bookingIndex = _bookings.indexWhere((b) => b.id == bookingId);
    if (bookingIndex == -1) {
      throw NotFoundException('Booking "$bookingId" not found.');
    }

    final booking = _bookings[bookingIndex];
    if (booking.status == BookingStatus.cancelled) {
      return booking;
    }

    final seats = _seatsByRoute[booking.routeId];
    if (seats != null) {
      final bookedSet = booking.seatNumbers.toSet();
      for (var i = 0; i < seats.length; i++) {
        if (bookedSet.contains(seats[i].seatNumber)) {
          seats[i] = seats[i].copyWith(status: SeatStatus.available);
        }
      }
    }

    final routeIndex = _routes.indexWhere((r) => r.id == booking.routeId);
    if (routeIndex != -1) {
      final route = _routes[routeIndex];
      _routes[routeIndex] = route.copyWith(
        availableSeats: route.availableSeats + booking.seatNumbers.length,
      );
    }

    final updated = booking.copyWith(status: BookingStatus.cancelled);
    _bookings[bookingIndex] = updated;
    return updated;
  }
}
