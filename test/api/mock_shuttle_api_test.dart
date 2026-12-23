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

      expect(() => api.getRoutes(), throwsA(isA<MockNetworkException>()));
    });

    test(
      'seeds at least 3 routes including Nilakkal - Pamba and 7 days of trips',
      () async {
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
      },
    );

    test('departed trip on day 0 stays in the past even at 01:00 AM', () async {
      final earlyMorning = DateTime(2026, 12, 23, 1, 0);
      final api = MockShuttleApi(
        failureRate: 0.0,
        minDelayMs: 0,
        maxDelayMs: 0,
        nowProvider: () => earlyMorning,
      );

      final trips = await api.getTrips('route-nilakkal-pamba', earlyMorning);
      expect(trips.any((t) => t.hasDeparted(earlyMorning)), isTrue);
    });

    test(
      'createBooking, getBookings by phone, and cancelBooking release seats',
      () async {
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
            phone: '98765 43210',
            numberOfSeats: 2,
          ),
        );

        expect(booking.status, ApiBookingStatus.confirmed);
        expect(booking.numberOfSeats, 2);
        expect(booking.seatNumbers.length, 2);

        final pilgrimBookings = await api.getBookings('98765-43210');
        expect(pilgrimBookings.length, 1);
        expect(pilgrimBookings.first.id, booking.id);

        final otherBookings = await api.getBookings('0000000000');
        expect(otherBookings, isEmpty);

        final emptyPhoneBookings = await api.getBookings('   ');
        expect(emptyPhoneBookings, isEmpty);

        final afterBookTrips = await api.getTrips(
          'route-nilakkal-pamba',
          fixedNow,
        );
        final bookedTrip = afterBookTrips.firstWhere(
          (t) => t.id == upcomingTrip.id,
        );
        expect(bookedTrip.availableSeats, initialAvailable - 2);

        final cancelled = await api.cancelBooking(booking.id);
        expect(cancelled.status, ApiBookingStatus.cancelled);

        // Idempotent double-cancel must not double-release seats.
        final cancelledAgain = await api.cancelBooking(booking.id);
        expect(cancelledAgain.status, ApiBookingStatus.cancelled);

        final afterCancelTrips = await api.getTrips(
          'route-nilakkal-pamba',
          fixedNow,
        );
        final restoredTrip = afterCancelTrips.firstWhere(
          (t) => t.id == upcomingTrip.id,
        );
        expect(restoredTrip.availableSeats, initialAvailable);
      },
    );

    test(
      'rejects duplicate seats, departed trips, full trips, and short phones',
      () async {
        final fixedNow = DateTime(2026, 12, 23, 11, 0);
        final api = MockShuttleApi(
          failureRate: 0.0,
          minDelayMs: 0,
          maxDelayMs: 0,
          nowProvider: () => fixedNow,
        );

        final trips = await api.getTrips('route-nilakkal-pamba', fixedNow);
        final departedTrip = trips.firstWhere((t) => t.hasDeparted(fixedNow));
        final fullTrip = trips.firstWhere((t) => t.isFull);
        final upcomingTrip = trips.firstWhere(
          (t) => !t.hasDeparted(fixedNow) && !t.isFull,
        );

        expect(
          () => api.createBooking(
            CreateBookingRequest(
              tripId: upcomingTrip.id,
              pilgrimName: 'Test User',
              phone: '9876543210',
              numberOfSeats: 2,
              seatNumbers: const ['2a', '2A'],
            ),
          ),
          throwsA(isA<MockApiBusinessException>()),
        );

        expect(
          () => api.createBooking(
            CreateBookingRequest(
              tripId: departedTrip.id,
              pilgrimName: 'Test User',
              phone: '9876543210',
              numberOfSeats: 1,
            ),
          ),
          throwsA(isA<MockApiBusinessException>()),
        );

        expect(
          () => api.createBooking(
            CreateBookingRequest(
              tripId: fullTrip.id,
              pilgrimName: 'Test User',
              phone: '9876543210',
              numberOfSeats: 1,
            ),
          ),
          throwsA(isA<MockApiBusinessException>()),
        );

        expect(
          () => api.createBooking(
            CreateBookingRequest(
              tripId: upcomingTrip.id,
              pilgrimName: 'Test User',
              phone: '123',
              numberOfSeats: 1,
            ),
          ),
          throwsA(isA<MockApiBusinessException>()),
        );
      },
    );

    test('cancelBooking rejects a departed booking', () async {
      var now = DateTime(2026, 12, 23, 11, 0);
      final api = MockShuttleApi(
        failureRate: 0.0,
        minDelayMs: 0,
        maxDelayMs: 0,
        nowProvider: () => now,
      );
      final trips = await api.getTrips('route-nilakkal-pamba', now);
      final upcomingTrip = trips.firstWhere(
        (trip) => !trip.hasDeparted(now) && !trip.isFull,
      );
      final booking = await api.createBooking(
        CreateBookingRequest(
          tripId: upcomingTrip.id,
          pilgrimName: 'Test User',
          phone: '9876543210',
          numberOfSeats: 1,
        ),
      );
      now = upcomingTrip.departureTime.add(const Duration(minutes: 1));

      await expectLater(
        api.cancelBooking(booking.id),
        throwsA(isA<MockApiBusinessException>()),
      );
    });

    test('booking 3 seats updates 10 remaining seats to 7', () async {
      final fixedNow = DateTime(2026, 12, 23, 11, 0);
      final api = MockShuttleApi(
        failureRate: 0.0,
        minDelayMs: 0,
        maxDelayMs: 0,
        nowProvider: () => fixedNow,
      );
      final trips = await api.getTrips(
        'route-nilakkal-pamba',
        fixedNow.add(const Duration(days: 1)),
      );
      final trip = trips.singleWhere((t) => t.availableSeats == 10);

      await api.createBooking(
        CreateBookingRequest(
          tripId: trip.id,
          pilgrimName: 'Test User',
          phone: '9876543210',
          numberOfSeats: 3,
        ),
      );

      final updatedTrips = await api.getTrips(
        'route-nilakkal-pamba',
        fixedNow.add(const Duration(days: 1)),
      );
      expect(
        updatedTrips.singleWhere((t) => t.id == trip.id).availableSeats,
        7,
      );
    });

    test(
      'idempotency key reuses a booking when the response is lost',
      () async {
        final fixedNow = DateTime(2026, 12, 23, 11, 0);
        final api = MockShuttleApi(
          failureRate: 0.0,
          postCommitFailureRate: 1.0,
          minDelayMs: 0,
          maxDelayMs: 0,
          nowProvider: () => fixedNow,
        );
        final trips = await api.getTrips(
          'route-nilakkal-pamba',
          fixedNow.add(const Duration(days: 1)),
        );
        final trip = trips.singleWhere((t) => t.availableSeats == 10);
        final request = CreateBookingRequest(
          tripId: trip.id,
          pilgrimName: 'Test User',
          phone: '9876543210',
          numberOfSeats: 3,
          idempotencyKey: 'submit-123',
        );

        await expectLater(
          api.createBooking(request),
          throwsA(isA<MockNetworkException>()),
        );
        final retried = await api.createBooking(request);
        expect(retried.numberOfSeats, 3);

        final updatedTrips = await api.getTrips(
          'route-nilakkal-pamba',
          fixedNow.add(const Duration(days: 1)),
        );
        expect(
          updatedTrips.singleWhere((t) => t.id == trip.id).availableSeats,
          7,
        );
      },
    );
  });
}
