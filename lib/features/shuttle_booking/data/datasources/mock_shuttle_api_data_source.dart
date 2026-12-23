import 'package:tdb_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tdb_shuttle_mobile/api/shuttle_api_models.dart';
import 'package:tdb_shuttle_mobile/core/error/exceptions.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/datasources/shuttle_remote_data_source.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/models/booking_model.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/models/seat_model.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/data/models/shuttle_route_model.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/booking.dart';
import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/seat.dart';

/// Adapts [MockShuttleApi] to the Clean Architecture [ShuttleRemoteDataSource]
/// contract so the app can swap between mock and real APIs seamlessly.
class MockShuttleApiDataSource implements ShuttleRemoteDataSource {
  MockShuttleApiDataSource({
    MockShuttleApi? api,
    this.defaultPhone = '9876543210',
  }) : _api = api ?? MockShuttleApi();

  final MockShuttleApi _api;
  final String defaultPhone;
  String? _lastUsedPhone;

  final Map<String, ApiTrip> _tripCache = {};
  final Map<String, ApiRoute> _routeCache = {};

  @override
  Future<List<ShuttleRouteModel>> getShuttleRoutes() async {
    try {
      final routes = await _api.getRoutes();
      final now = DateTime.now();
      final tomorrow = now.add(const Duration(days: 1));
      final results = <ShuttleRouteModel>[];

      for (final route in routes) {
        _routeCache[route.id] = route;
        final tripsToday = await _api.getTrips(route.id, now);
        final upcomingToday = tripsToday
            .where((t) => !t.hasDeparted(now) && !t.isFull)
            .toList();

        ApiTrip? chosenTrip = upcomingToday.firstOrNull;
        if (chosenTrip == null) {
          final tripsTomorrow = await _api.getTrips(route.id, tomorrow);
          chosenTrip = tripsTomorrow.where((t) => !t.isFull).firstOrNull;
        }
        if (chosenTrip == null) {
          continue;
        }

        _tripCache[route.id] = chosenTrip;
        results.add(
          ShuttleRouteModel(
            id: route.id,
            busNumber: chosenTrip.busNumber,
            origin: route.origin,
            destination: route.destination,
            departureTime: chosenTrip.departureTime,
            arrivalTime: chosenTrip.arrivalTime,
            pricePerSeat: route.pricePerSeat,
            totalSeats: chosenTrip.totalSeats,
            availableSeats: chosenTrip.availableSeats,
          ),
        );
      }

      return results;
    } on MockNetworkException catch (e) {
      throw ServerException(e.message);
    } on MockApiBusinessException catch (e) {
      throw NotFoundException(e.message);
    }
  }

  @override
  Future<List<SeatModel>> getSeatsForRoute(String routeId) async {
    try {
      var trip = _tripCache[routeId];
      if (trip == null) {
        await getShuttleRoutes();
        trip = _tripCache[routeId];
      }
      if (trip == null) {
        throw NotFoundException('Shuttle route "$routeId" not found.');
      }

      final trips = await _api.getTrips(routeId, trip.departureTime);
      final latestTrip = trips.where((t) => t.id == trip!.id).firstOrNull;
      if (latestTrip == null) {
        throw NotFoundException('Trip "${trip.id}" not found.');
      }
      _tripCache[routeId] = latestTrip;

      return _buildSeatModels(routeId, latestTrip.bookedSeatNumbers);
    } on MockNetworkException catch (e) {
      throw ServerException(e.message);
    } on MockApiBusinessException catch (e) {
      throw NotFoundException(e.message);
    }
  }

  List<SeatModel> _buildSeatModels(
    String routeId,
    Set<String> bookedSeatNumbers,
  ) {
    const columnLabels = ['A', 'B', 'C', 'D'];
    final seats = <SeatModel>[];

    for (var row = 1; row <= 5; row++) {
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
  Future<BookingModel> bookSeats({
    required String routeId,
    required List<String> seatNumbers,
    required String passengerName,
  }) async {
    try {
      var trip = _tripCache[routeId];
      if (trip == null) {
        await getShuttleRoutes();
        trip = _tripCache[routeId];
      }
      if (trip == null) {
        throw NotFoundException('Shuttle route "$routeId" not found.');
      }

      final phone = _lastUsedPhone ?? defaultPhone;
      _lastUsedPhone = phone;

      final apiBooking = await _api.createBooking(
        CreateBookingRequest(
          tripId: trip.id,
          pilgrimName: passengerName,
          phone: phone,
          numberOfSeats: seatNumbers.length,
          seatNumbers: seatNumbers,
        ),
      );

      final route = _routeCache[routeId];
      return _mapBooking(apiBooking, route);
    } on MockNetworkException catch (e) {
      throw ServerException(e.message);
    } on MockApiBusinessException catch (e) {
      if (e.message.contains('already booked') ||
          e.message.contains('seats left') ||
          e.message.contains('seat(s) left') ||
          e.message.contains('completely full')) {
        throw SeatUnavailableException(e.message);
      }
      throw ServerException(e.message);
    }
  }

  @override
  Future<List<BookingModel>> getBookings() async {
    try {
      final phone = _lastUsedPhone ?? defaultPhone;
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
      throw NotFoundException(e.message);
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
