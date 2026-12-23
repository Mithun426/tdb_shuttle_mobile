import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/models/booking_model.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/models/seat_model.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/models/shuttle_route_model.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/models/trip_model.dart';

/// Contract for shuttle booking remote APIs.
///
/// Both [MockShuttleApiDataSource] (used for local dev/testing) and
/// [RealShuttleApiDataSource] (for production HTTP calls) implement this interface.
abstract interface class ShuttleRemoteDataSource {
  Future<List<ShuttleRouteModel>> getShuttleRoutes();

  Future<List<TripModel>> getTrips({
    required String routeId,
    required DateTime date,
  });

  Future<BookingModel> createBooking({
    required String tripId,
    required String pilgrimName,
    required String phone,
    required int numberOfSeats,
    String? idempotencyKey,
  });

  Future<List<BookingModel>> getBookings(String phone);

  Future<BookingModel> cancelBooking(String bookingId);

  Future<List<SeatModel>> getSeatsForRoute(String routeId);

  Future<BookingModel> bookSeats({
    required String routeId,
    required List<String> seatNumbers,
    required String passengerName,
  });
}
