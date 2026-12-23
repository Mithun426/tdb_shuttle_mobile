import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tdb_shuttle_mobile/api/mock_shuttle_api.dart';
import 'package:tdb_shuttle_mobile/api/shuttle_api_models.dart';

void main() {
  group('MockShuttleApi', () {
    test('defaults to 20% failure rate and 200-1500ms delay', () async {
      final api = MockShuttleApi(random: Random(42));
      expect(api.failureRate, 0.20);
      expect(api.minDelayMs, 200);
      expect(api.maxDelayMs, 1500);

      final stopwatch = Stopwatch()..start();
      try {
        await api.getRoutes();
      } on MockNetworkException {
        // Expected ~20% of the time
      }
      stopwatch.stop();
      expect(stopwatch.elapsedMilliseconds, greaterThanOrEqualTo(180));
    });

    test('throws MockNetworkException when failureRate is 1.0', () async {
      final api = MockShuttleApi(
        failureRate: 1.0,
        minDelayMs: 0,
        maxDelayMs: 0,
      );

      expect(
        () => api.getRoutes(),
        throwsA(isA<MockNetworkException>()),
      );
    });

    test('seeds at least 3 routes including Nilakkal - Pamba and 7 days of trips', () async {
      final fixedNow = DateTime(2026, 12, 23, 11, 0);
      final api = MockShuttleApi(
        failureRate: 0.0,
        minDelayMs: 0,
        maxDelayMs: 0,
        nowProvider: () => fixedNow,
      );

      final routes = await api.getRoutes();
      expect(routes.length, greaterThanOrEqualTo(3));
      expect(routes.any((r) => r.name == 'Nilakkal - Pamba'), isTrue);

      for (var dayOffset = 0; dayOffset < 7; dayOffset++) {
        final date = fixedNow.add(Duration(days: dayOffset));
        final trips = await api.getTrips('route-nilakkal-pamba', date);
        expect(trips, isNotEmpty);
        expect(trips.any((t) => t.isFull), isTrue);
        if (dayOffset == 0) {
          expect(trips.any((t) => t.hasDeparted(fixedNow)), isTrue);
        }
      }
    });

    test('createBooking, getBookings by phone, and cancelBooking release seats', () async {
      final fixedNow = DateTime(2026, 12, 23, 11, 0);
      final api = MockShuttleApi(
        failureRate: 0.0,
        minDelayMs: 0,
        maxDelayMs: 0,
        nowProvider: () => fixedNow,
      );

      final trips = await api.getTrips('route-nilakkal-pamba', fixedNow);
      final upcomingTrip = trips.firstWhere(
        (t) => !t.hasDeparted(fixedNow) && !t.isFull,
      );
      final initialAvailable = upcomingTrip.availableSeats;

      final booking = await api.createBooking(
        CreateBookingRequest(
          tripId: upcomingTrip.id,
          pilgrimName: 'Ayyappan Nair',
          phone: '9876543210',
          numberOfSeats: 2,
        ),
      );

      expect(booking.status, ApiBookingStatus.confirmed);
      expect(booking.numberOfSeats, 2);
      expect(booking.seatNumbers.length, 2);

      final pilgrimBookings = await api.getBookings('9876543210');
      expect(pilgrimBookings.length, 1);
      expect(pilgrimBookings.first.id, booking.id);

      final otherBookings = await api.getBookings('0000000000');
      expect(otherBookings, isEmpty);

      final afterBookTrips =
          await api.getTrips('route-nilakkal-pamba', fixedNow);
      final bookedTrip =
          afterBookTrips.firstWhere((t) => t.id == upcomingTrip.id);
      expect(bookedTrip.availableSeats, initialAvailable - 2);

      final cancelled = await api.cancelBooking(booking.id);
      expect(cancelled.status, ApiBookingStatus.cancelled);

      final afterCancelTrips =
          await api.getTrips('route-nilakkal-pamba', fixedNow);
      final restoredTrip =
          afterCancelTrips.firstWhere((t) => t.id == upcomingTrip.id);
      expect(restoredTrip.availableSeats, initialAvailable);
    });
  });
}
