import 'package:tdb_shuttle_mobile/core/error/exceptions.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/datasources/shuttle_remote_data_source.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/models/booking_model.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/models/seat_model.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/models/shuttle_route_model.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/models/trip_model.dart';

/// Placeholder for the production HTTP/REST API data source.
///
/// Inject an HTTP client (e.g. `dio` or `http.Client`) and set
/// `AppConfig(useMockApi: false)` in `injection_container.dart` when ready.
class RealShuttleApiDataSource implements ShuttleRemoteDataSource {
  const RealShuttleApiDataSource({required this.baseUrl});

  final String baseUrl;

  @override
  Future<List<ShuttleRouteModel>> getShuttleRoutes() {
    // TODO: GET $baseUrl/routes
    throw const ServerException('RealShuttleApiDataSource is not configured.');
  }

  @override
  Future<List<TripModel>> getTrips({
    required String routeId,
    required DateTime date,
  }) {
    // TODO: GET $baseUrl/routes/$routeId/trips?date=${date.toIso8601String()}
    throw const ServerException('RealShuttleApiDataSource is not configured.');
  }

  @override
  Future<BookingModel> createBooking({
    required String tripId,
    required String pilgrimName,
    required String phone,
    required int numberOfSeats,
    String? idempotencyKey,
  }) {
    // TODO: POST $baseUrl/bookings
    throw const ServerException('RealShuttleApiDataSource is not configured.');
  }

  @override
  Future<List<BookingModel>> getBookings(String phone) {
    // TODO: GET $baseUrl/bookings?phone=$phone
    throw const ServerException('RealShuttleApiDataSource is not configured.');
  }

  @override
  Future<BookingModel> cancelBooking(String bookingId) {
    // TODO: DELETE $baseUrl/bookings/$bookingId
    throw const ServerException('RealShuttleApiDataSource is not configured.');
  }

  @override
  Future<List<SeatModel>> getSeatsForRoute(String routeId) {
    throw const ServerException('RealShuttleApiDataSource is not configured.');
  }

  @override
  Future<BookingModel> bookSeats({
    required String routeId,
    required List<String> seatNumbers,
    required String passengerName,
  }) {
    throw const ServerException('RealShuttleApiDataSource is not configured.');
  }
}
