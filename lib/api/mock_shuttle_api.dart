import 'dart:math';

import 'package:tdb_shuttle_mobile/api/shuttle_api_models.dart';

/// In-memory typed mock API that simulates an unreliable network:
/// - Every call returns a [Future] with a random 200–1500 ms delay (configurable).
/// - Calls fail at [failureRate] (default 20%) by throwing [MockNetworkException].
/// - Seeds 3+ routes (e.g. Nilakkal - Pamba) and trips for the next 7 days,
///   including already-departed and full trips.
class MockShuttleApi {
  MockShuttleApi({
    this.failureRate = 0.20,
    this.minDelayMs = 200,
    this.maxDelayMs = 1500,
    this.postCommitFailureRate = 0.0,
    Random? random,
    DateTime Function()? nowProvider,
  }) : assert(failureRate >= 0.0 && failureRate <= 1.0),
       assert(postCommitFailureRate >= 0.0 && postCommitFailureRate <= 1.0),
       assert(minDelayMs >= 0 && maxDelayMs >= minDelayMs),
       _random = random ?? Random(),
       _nowProvider = nowProvider ?? DateTime.now {
    _seedData();
  }

  final double failureRate;
  final int minDelayMs;
  final int maxDelayMs;
  final double postCommitFailureRate;
  final Random _random;
  final DateTime Function() _nowProvider;

  late final List<ApiRoute> _routes;
  late final List<ApiTrip> _trips;
  final List<ApiBooking> _bookings = [];
  final Map<String, ApiBooking> _idempotentBookings = {};
  int _bookingSequence = 1000;

  static const List<String> _allSeatLabels = [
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

  static String _normalizePhone(String phone) =>
      phone.replaceAll(RegExp(r'[\s\-]'), '');

  Future<void> _simulateNetwork() async {
    final span = maxDelayMs - minDelayMs;
    final delayMs = minDelayMs + (span > 0 ? _random.nextInt(span + 1) : 0);
    if (delayMs > 0) {
      await Future<void>.delayed(Duration(milliseconds: delayMs));
    }

    if (failureRate > 0 && _random.nextDouble() < failureRate) {
      throw const MockNetworkException(
        'Simulated network failure. Please try again.',
      );
    }
  }

  void _seedData() {
    final now = _nowProvider();
    final today = DateTime(now.year, now.month, now.day);

    _routes = const [
      ApiRoute(
        id: 'route-nilakkal-pamba',
        name: 'Nilakkal - Pamba',
        origin: 'Nilakkal',
        destination: 'Pamba',
        pricePerSeat: 60.0,
        estimatedDurationMinutes: 45,
      ),
      ApiRoute(
        id: 'route-pamba-nilakkal',
        name: 'Pamba - Nilakkal',
        origin: 'Pamba',
        destination: 'Nilakkal',
        pricePerSeat: 60.0,
        estimatedDurationMinutes: 45,
      ),
      ApiRoute(
        id: 'route-erumeli-pamba',
        name: 'Erumeli - Pamba',
        origin: 'Erumeli',
        destination: 'Pamba',
        pricePerSeat: 120.0,
        estimatedDurationMinutes: 90,
      ),
    ];

    _trips = [];
    const totalSeats = 20;

    // Seed trips for today + next 6 days (7 days total) for each route.
    for (var dayOffset = 0; dayOffset < 7; dayOffset++) {
      final date = today.add(Duration(days: dayOffset));

      for (var routeIndex = 0; routeIndex < _routes.length; routeIndex++) {
        final route = _routes[routeIndex];

        // 1) Early trip: on day 0, guaranteed to have already departed today.
        final twoHoursAgo = now.subtract(const Duration(hours: 2));
        final sameDayDeparted =
            twoHoursAgo.year == now.year &&
            twoHoursAgo.month == now.month &&
            twoHoursAgo.day == now.day;
        final morningDeparture = dayOffset == 0
            ? (sameDayDeparted ? twoHoursAgo : today)
            : date.add(Duration(hours: 6 + routeIndex));

        _trips.add(
          ApiTrip(
            id: '${route.id}-d$dayOffset-t1',
            routeId: route.id,
            busNumber: 'KSRTC-${routeIndex + 1}01',
            departureTime: morningDeparture,
            arrivalTime: morningDeparture.add(
              Duration(minutes: route.estimatedDurationMinutes),
            ),
            totalSeats: totalSeats,
            availableSeats: 14,
            bookedSeatNumbers: const {'1A', '1B', '2C', '3D', '4A', '5B'},
          ),
        );

        // 2) Full trip (0 available seats).
        final middayDeparture = date.add(Duration(hours: 13 + routeIndex));
        _trips.add(
          ApiTrip(
            id: '${route.id}-d$dayOffset-t2',
            routeId: route.id,
            busNumber: 'KSRTC-${routeIndex + 1}02',
            departureTime: middayDeparture,
            arrivalTime: middayDeparture.add(
              Duration(minutes: route.estimatedDurationMinutes),
            ),
            totalSeats: totalSeats,
            availableSeats: 0,
            bookedSeatNumbers: Set<String>.unmodifiable(_allSeatLabels),
          ),
        );

        // 3) Upcoming available evening trip.
        final eveningDeparture = date.add(Duration(hours: 18 + routeIndex));
        _trips.add(
          ApiTrip(
            id: '${route.id}-d$dayOffset-t3',
            routeId: route.id,
            busNumber: 'KSRTC-${routeIndex + 1}03',
            departureTime: eveningDeparture,
            arrivalTime: eveningDeparture.add(
              Duration(minutes: route.estimatedDurationMinutes),
            ),
            totalSeats: totalSeats,
            availableSeats: 10,
            bookedSeatNumbers: const {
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
            },
          ),
        );
      }
    }
  }

  /// Lists all available shuttle routes.
  Future<List<ApiRoute>> getRoutes() async {
    await _simulateNetwork();
    return List<ApiRoute>.unmodifiable(_routes);
  }

  /// Lists trips for [routeId] on [date] (year/month/day match).
  Future<List<ApiTrip>> getTrips(String routeId, DateTime date) async {
    await _simulateNetwork();

    final routeExists = _routes.any((r) => r.id == routeId);
    if (!routeExists) {
      throw MockApiBusinessException('Route "$routeId" not found.');
    }

    final matching = _trips.where((t) {
      return t.routeId == routeId &&
          t.departureTime.year == date.year &&
          t.departureTime.month == date.month &&
          t.departureTime.day == date.day;
    }).toList()..sort((a, b) => a.departureTime.compareTo(b.departureTime));

    return List<ApiTrip>.unmodifiable(matching);
  }

  /// Books seats on a trip for a pilgrim ([CreateBookingRequest]).
  Future<ApiBooking> createBooking(CreateBookingRequest request) async {
    final idempotencyKey = request.idempotencyKey;
    if (idempotencyKey != null &&
        _idempotentBookings.containsKey(idempotencyKey)) {
      return _idempotentBookings[idempotencyKey]!;
    }
    await _simulateNetwork();

    final name = request.pilgrimName.trim();
    final phone = _normalizePhone(request.phone);
    if (name.isEmpty) {
      throw const MockApiBusinessException('Pilgrim name is required.');
    }
    if (phone.isEmpty || phone.length < 7) {
      throw const MockApiBusinessException('A valid phone number is required.');
    }
    if (request.numberOfSeats <= 0) {
      throw const MockApiBusinessException(
        'Number of seats must be at least 1.',
      );
    }

    final tripIndex = _trips.indexWhere((t) => t.id == request.tripId);
    if (tripIndex == -1) {
      throw MockApiBusinessException('Trip "${request.tripId}" not found.');
    }

    final trip = _trips[tripIndex];
    final now = _nowProvider();
    if (trip.hasDeparted(now)) {
      throw const MockApiBusinessException(
        'Cannot book a trip that has already departed.',
      );
    }

    if (trip.isFull) {
      throw const MockApiBusinessException('This trip is completely full.');
    }

    if (trip.availableSeats < request.numberOfSeats) {
      throw MockApiBusinessException(
        'Only ${trip.availableSeats} seat(s) left on this trip.',
      );
    }

    final List<String> assignedSeats;
    if (request.seatNumbers != null && request.seatNumbers!.isNotEmpty) {
      final normalizedSeats = request.seatNumbers!
          .map((s) => s.trim().toUpperCase())
          .toList();
      if (normalizedSeats.length != request.numberOfSeats) {
        throw const MockApiBusinessException(
          'seatNumbers length must match numberOfSeats.',
        );
      }
      if (normalizedSeats.toSet().length != normalizedSeats.length) {
        throw const MockApiBusinessException(
          'Duplicate seat numbers are not allowed.',
        );
      }
      for (final seat in normalizedSeats) {
        if (!_allSeatLabels.contains(seat)) {
          throw MockApiBusinessException('Invalid seat "$seat".');
        }
        if (trip.bookedSeatNumbers.contains(seat)) {
          throw MockApiBusinessException('Seat "$seat" is already booked.');
        }
      }
      assignedSeats = List<String>.unmodifiable(normalizedSeats);
    } else {
      assignedSeats = _allSeatLabels
          .where((s) => !trip.bookedSeatNumbers.contains(s))
          .take(request.numberOfSeats)
          .toList(growable: false);
    }

    final updatedBooked = Set<String>.from(trip.bookedSeatNumbers)
      ..addAll(assignedSeats);
    final updatedAvailable = (trip.availableSeats - assignedSeats.length).clamp(
      0,
      trip.totalSeats,
    );
    _trips[tripIndex] = trip.copyWith(
      availableSeats: updatedAvailable,
      bookedSeatNumbers: Set<String>.unmodifiable(updatedBooked),
    );

    final route = _routes.firstWhere((r) => r.id == trip.routeId);
    _bookingSequence++;
    final booking = ApiBooking(
      id: 'BK-$_bookingSequence',
      tripId: trip.id,
      routeId: route.id,
      routeName: route.name,
      busNumber: trip.busNumber,
      departureTime: trip.departureTime,
      pilgrimName: name,
      phone: phone,
      numberOfSeats: assignedSeats.length,
      seatNumbers: assignedSeats,
      totalPrice: route.pricePerSeat * assignedSeats.length,
      status: ApiBookingStatus.confirmed,
      createdAt: now,
    );

    _bookings.insert(0, booking);
    if (idempotencyKey != null) {
      _idempotentBookings[idempotencyKey] = booking;
    }
    if (postCommitFailureRate > 0 &&
        _random.nextDouble() < postCommitFailureRate) {
      throw const MockNetworkException(
        'Server accepted booking but response was lost. Please retry.',
      );
    }
    return booking;
  }

  /// Returns all bookings for a pilgrim's [phone] number.
  Future<List<ApiBooking>> getBookings(String phone) async {
    await _simulateNetwork();
    final normalized = _normalizePhone(phone);
    if (normalized.isEmpty) {
      return const [];
    }
    final results = _bookings
        .where((b) => _normalizePhone(b.phone) == normalized)
        .toList(growable: false);
    return List<ApiBooking>.unmodifiable(results);
  }

  /// Cancels [bookingId] and releases its seats back to the trip.
  /// Idempotent: cancelling an already-cancelled booking returns it unchanged.
  Future<ApiBooking> cancelBooking(String bookingId) async {
    await _simulateNetwork();

    final bookingIndex = _bookings.indexWhere((b) => b.id == bookingId);
    if (bookingIndex == -1) {
      throw MockApiBusinessException('Booking "$bookingId" not found.');
    }

    final booking = _bookings[bookingIndex];
    if (booking.status == ApiBookingStatus.cancelled) {
      return booking;
    }
    if (booking.departureTime.isBefore(_nowProvider())) {
      throw const MockApiBusinessException(
        'This trip has already departed and cannot be cancelled.',
      );
    }

    final tripIndex = _trips.indexWhere((t) => t.id == booking.tripId);
    if (tripIndex != -1) {
      final trip = _trips[tripIndex];
      final updatedBooked = Set<String>.from(trip.bookedSeatNumbers)
        ..removeAll(booking.seatNumbers);
      final updatedAvailable =
          (trip.availableSeats + booking.seatNumbers.length).clamp(
            0,
            trip.totalSeats,
          );
      _trips[tripIndex] = trip.copyWith(
        availableSeats: updatedAvailable,
        bookedSeatNumbers: Set<String>.unmodifiable(updatedBooked),
      );
    }

    final updatedBooking = booking.copyWith(status: ApiBookingStatus.cancelled);
    _bookings[bookingIndex] = updatedBooking;
    return updatedBooking;
  }
}
