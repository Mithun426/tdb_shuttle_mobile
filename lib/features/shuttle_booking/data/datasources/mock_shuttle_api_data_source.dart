import 'package:tdb_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tdb_shuttle_mobile/api/shuttle_api_models.dart';
import 'package:tdb_shuttle_mobile/core/error/exceptions.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/datasources/shuttle_remote_data_source.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/models/booking_model.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/models/seat_model.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/models/shuttle_route_model.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/models/trip_model.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/seat.dart';

/// Adapts [MockShuttleApi] to the Clean Architecture [ShuttleRemoteDataSource]
/// contract so the app can swap between mock and real APIs seamlessly.
class MockShuttleApiDataSource implements ShuttleRemoteDataSource {
  MockShuttleApiDataSource({MockShuttleApi? api})
    : _api = api ?? MockShuttleApi();

  final MockShuttleApi _api;
  final Map<String, ApiRoute> _routeCache = {};

  @override
  Future<List<ShuttleRouteModel>> getShuttleRoutes() async {
    try {
      final routes = await _api.getRoutes();
      for (final route in routes) {
        _routeCache[route.id] = route;
      }
      return routes
          .map(
            (r) => ShuttleRouteModel(
              id: r.id,
              name: r.name,
              origin: r.origin,
              destination: r.destination,
              pricePerSeat: r.pricePerSeat,
              estimatedDurationMinutes: r.estimatedDurationMinutes,
            ),
          )
          .toList(growable: false);
    } on MockNetworkException catch (e) {
      throw ServerException(e.message);
    } on MockApiBusinessException catch (e) {
      if (e.message.contains('already departed')) {
        throw SeatUnavailableException(e.message);
      }
      throw NotFoundException(e.message);
    }
  }

  @override
  Future<List<TripModel>> getTrips({
    required String routeId,
    required DateTime date,
  }) async {
    try {
      if (!_routeCache.containsKey(routeId)) {
        await getShuttleRoutes();
      }
      final trips = await _api.getTrips(routeId, date);
      final route = _routeCache[routeId];

      return trips
          .map(
            (t) => TripModel(
              id: t.id,
              routeId: t.routeId,
              routeName: route?.name ?? t.routeId,
              busNumber: t.busNumber,
              departureTime: t.departureTime,
              arrivalTime: t.arrivalTime,
              pricePerSeat: route?.pricePerSeat ?? 0,
              totalSeats: t.totalSeats,
              availableSeats: t.availableSeats,
            ),
          )
          .toList(growable: false);
    } on MockNetworkException catch (e) {
      throw ServerException(e.message);
    } on MockApiBusinessException catch (e) {
      if (e.message.contains('already departed')) {
        throw SeatUnavailableException(e.message);
      }
      throw NotFoundException(e.message);
    }
  }

  @override
  Future<BookingModel> createBooking({
    required String tripId,
    required String pilgrimName,
    required String phone,
    required int numberOfSeats,
    String? idempotencyKey,
  }) async {
    try {
      final apiBooking = await _api.createBooking(
        CreateBookingRequest(
          tripId: tripId,
          pilgrimName: pilgrimName,
          phone: phone,
          numberOfSeats: numberOfSeats,
          idempotencyKey: idempotencyKey,
        ),
      );
      return _mapBooking(apiBooking, _routeCache[apiBooking.routeId]);
    } on MockNetworkException catch (e) {
      throw ServerException(e.message);
    } on MockApiBusinessException catch (e) {
      if (e.message.contains('already booked') ||
          e.message.contains('seat(s) left') ||
          e.message.contains('completely full')) {
        throw SeatUnavailableException(e.message);
      }
      throw ServerException(e.message);
    }
  }

  @override
  Future<List<BookingModel>> getBookings(String phone) async {
    try {
      final apiBookings = await _api.getBookings(phone);
      return apiBookings
          .map((b) => _mapBooking(b, _routeCache[b.routeId]))
          .toList(growable: false);
    } on MockNetworkException catch (e) {
      throw ServerException(e.message);
    }
  }

  @override
  Future<BookingModel> cancelBooking(String bookingId) async {
    try {
      final apiBooking = await _api.cancelBooking(bookingId);
      return _mapBooking(apiBooking, _routeCache[apiBooking.routeId]);
    } on MockNetworkException catch (e) {
      throw ServerException(e.message);
    } on MockApiBusinessException catch (e) {
      if (e.message.contains('already departed')) {
        throw SeatUnavailableException(e.message);
      }
      throw NotFoundException(e.message);
    }
  }

  @override
  Future<List<SeatModel>> getSeatsForRoute(String routeId) async {
    try {
      if (!_routeCache.containsKey(routeId)) {
        await getShuttleRoutes();
      }
      final now = DateTime.now();
      final trips = await _api.getTrips(routeId, now);
      final trip = trips
          .where(
            (candidate) =>
                !candidate.hasDeparted(now) && candidate.availableSeats > 0,
          )
          .firstOrNull;
      if (trip == null) {
        throw const NotFoundException('No bookable trip found for this route.');
      }

      const labels = [
        '1A',
        '1B',
        '1C',
        '1D',
        '2A',
        '2B',
        '2C',
        '2D',
        '3A',
        '3B',
        '3C',
        '3D',
        '4A',
        '4B',
        '4C',
        '4D',
        '5A',
        '5B',
        '5C',
        '5D',
      ];
      return [
        for (var index = 0; index < labels.length; index++)
          SeatModel(
            id: '${trip.id}-${labels[index]}',
            seatNumber: labels[index],
            row: index ~/ 4 + 1,
            column: index % 4,
            status: trip.bookedSeatNumbers.contains(labels[index])
                ? SeatStatus.booked
                : SeatStatus.available,
            type: index % 4 == 0 || index % 4 == 3
                ? SeatType.window
                : SeatType.aisle,
          ),
      ];
    } on MockNetworkException catch (e) {
      throw ServerException(e.message);
    } on MockApiBusinessException catch (e) {
      throw NotFoundException(e.message);
    }
  }

  @override
  Future<BookingModel> bookSeats({
    required String routeId,
    required List<String> seatNumbers,
    required String passengerName,
  }) async {
    try {
      if (!_routeCache.containsKey(routeId)) {
        await getShuttleRoutes();
      }
      final now = DateTime.now();
      final trips = await _api.getTrips(routeId, now);
      final trip = trips
          .where(
            (candidate) =>
                !candidate.hasDeparted(now) &&
                candidate.availableSeats >= seatNumbers.length,
          )
          .firstOrNull;
      if (trip == null) {
        throw const SeatUnavailableException(
          'No suitable trip has enough available seats.',
        );
      }
      final booking = await _api.createBooking(
        CreateBookingRequest(
          tripId: trip.id,
          pilgrimName: passengerName,
          phone: '0000000',
          numberOfSeats: seatNumbers.length,
          seatNumbers: seatNumbers,
        ),
      );
      return _mapBooking(booking, _routeCache[booking.routeId]);
    } on MockNetworkException catch (e) {
      throw ServerException(e.message);
    } on MockApiBusinessException catch (e) {
      throw SeatUnavailableException(e.message);
    }
  }

  BookingModel _mapBooking(ApiBooking b, ApiRoute? route) {
    final parts = b.routeName.split(' - ');
    final origin = route?.origin ?? (parts.isNotEmpty ? parts.first : '');
    final destination =
        route?.destination ?? (parts.length > 1 ? parts.last : '');

    return BookingModel(
      id: b.id,
      routeId: b.routeId,
      busNumber: b.busNumber,
      origin: origin,
      destination: destination,
      departureTime: b.departureTime,
      seatNumbers: b.seatNumbers,
      passengerName: b.pilgrimName,
      totalPrice: b.totalPrice,
      status: b.status == ApiBookingStatus.cancelled
          ? BookingStatus.cancelled
          : BookingStatus.confirmed,
      createdAt: b.createdAt,
    );
  }
}
