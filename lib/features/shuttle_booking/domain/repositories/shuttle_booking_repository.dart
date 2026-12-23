import 'package:tdb_shuttle_mobile/core/utils/result.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/seat.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/shuttle_route.dart';

abstract interface class ShuttleBookingRepository {
  Future<Result<List<ShuttleRoute>>> getShuttleRoutes();

  Future<Result<List<Seat>>> getSeatsForRoute(String routeId);

  Future<Result<Booking>> bookSeats({
    required String routeId,
    required List<String> seatNumbers,
    required String passengerName,
  });

  Future<Result<List<Booking>>> getBookings();

  Future<Result<Booking>> cancelBooking(String bookingId);
}
