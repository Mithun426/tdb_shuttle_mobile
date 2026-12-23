import 'package:tdb_shuttle_mobile/core/utils/result.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/seat.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/shuttle_route.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/trip.dart';

abstract interface class ShuttleBookingRepository {
  Future<Result<List<ShuttleRoute>>> getShuttleRoutes();

  Future<Result<List<Trip>>> getTrips({
    required String routeId,
    required DateTime date,
  });

  Future<Result<Booking>> createBooking({
    required String tripId,
    required String pilgrimName,
    required String phone,
    required int numberOfSeats,
    String? idempotencyKey,
  });

  Future<Result<List<Booking>>> getBookings(String phone);

  Future<Result<Booking>> cancelBooking(String bookingId);

  // Compatibility for the legacy seat-selection flow.
  Future<Result<List<Seat>>> getSeatsForRoute(String routeId);

  Future<Result<Booking>> bookSeats({
    required String routeId,
    required List<String> seatNumbers,
    required String passengerName,
  });
}
